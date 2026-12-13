"""
CyberLife report dashboard (Streamlit).

Reads the reports the pipeline writes into the lake (reports/) with the same .env and storage connection as the notebooks, and shows
them in one page. It never writes anything and does not run the pipeline: it refreshes itself, so a new pipeline run shows up here
without restarting anything.

    streamlit run dashboard/app.py                      (from the project folder)
    docker compose up -d dashboard                      -> http://localhost:8501
"""
from __future__ import annotations

import json
import os
import re
import sys
from pathlib import Path

import pandas as pd
import streamlit as st
import streamlit.components.v1 as components

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import cyberlife_common as cc                       # noqa: E402

st.set_page_config(page_title="CyberLife reports", page_icon="📊", layout="wide")
REFRESH_SECONDS = int(os.environ.get("DASHBOARD_REFRESH_SECONDS", "30"))
SEV_ORDER = ["Critical", "High", "Medium", "Low"]


@st.cache_resource
def _lake():
    return cc.open_lakes()[1]


def _root() -> str:
    return cc.CFG.roots["reports"]


@st.cache_data(ttl=REFRESH_SECONDS, show_spinner=False)
def list_reports() -> list[str]:
    files = _lake().try_list(_root()) or []
    return sorted(f["name"] for f in files)


@st.cache_data(ttl=REFRESH_SECONDS, show_spinner=False)
def read_text(name: str) -> str:
    return _lake().read_bytes(f"{_root()}/{name}").decode("utf-8", errors="replace")


def runs(prefix: str, ext: str) -> list[str]:
    """report file names like <prefix><run_id><ext>, newest first"""
    return sorted((n for n in list_reports() if n.startswith(prefix) and n.endswith(ext)), reverse=True)


def run_id_of(name: str) -> str:
    m = re.search(r"\d{8}T\d{6}Z", name)
    return m.group(0) if m else name


def pretty(run: str) -> str:
    return f"{run[:4]}-{run[4:6]}-{run[6:8]} {run[9:11]}:{run[11:13]}:{run[13:15]} UTC" if re.fullmatch(r"\d{8}T\d{6}Z", run) else run


def embed(name: str, height: int = 900) -> None:
    """Show one of our own HTML reports (written by the pipeline, so trusted) inside the page."""
    html = read_text(name)
    if hasattr(st, "iframe"):
        st.iframe(html, height=height)
    else:                                                    # older Streamlit
        components.html(html, height=height, scrolling=True)


# ----------------------------------------------------------------------------------------------------------------------
st.sidebar.title("CyberLife")
st.sidebar.caption(f"lake: {cc.CFG.storage_mode if cc.CFG else '?'} · refreshes every {REFRESH_SECONDS}s")
if st.sidebar.button("Refresh now"):
    st.cache_data.clear()
    st.rerun()


@st.fragment(run_every=f"{REFRESH_SECONDS}s")
def page() -> None:
    try:
        _lake()
    except Exception as e:
        st.error(f"Cannot open the lake: {e}")
        return
    profile_runs = runs("ingest_profile_", ".json")
    if not profile_runs and not list_reports():
        st.info(f"No reports in the lake yet ({_root()}). Run the pipeline (notebook 00b writes the first report).")
        return

    st.title("Pipeline reports")
    tabs = st.tabs(["Overview", "Ingest profile", "Quality gates", "Business insights", "Warehouse ERD", "All report files"])

    # ---------------------------------------------------------------- overview
    with tabs[0]:
        if profile_runs:
            doc = json.loads(read_text(profile_runs[0]))
            sev = doc.get("severity_counts", {})
            c = st.columns(7)
            c[0].metric("Latest batch", doc["batch_id"])
            c[1].metric("As-of date", doc["as_of_date"])
            c[2].metric("Findings", len(doc["findings"]))
            for i, sv in enumerate(SEV_ORDER):
                c[3 + i].metric(sv, sev.get(sv, 0))
            st.caption(f"ingest profile of run {pretty(doc['run_id'])}")
        skipped = runs("skipped_batches_", ".json")
        if skipped:
            sk = json.loads(read_text(skipped[0]))
            if sk.get("skipped_batches"):
                st.warning(f"{len(sk['skipped_batches'])} landing batch(es) were never ingested (run {pretty(sk['run_id'])}).")
                st.code("\n".join(sk["commands"]), language="bash")
            else:
                st.success("Every batch in landing has been ingested.")
        rows = []
        for layer in ("processed", "curated", "warehouse"):
            g = runs(f"dq_{layer}_", ".json")
            if g:
                d = json.loads(read_text(g[0]))
                rows.append({"gate": {"processed": "G1", "curated": "G2", "warehouse": "G3"}[layer], "layer": layer, "result": "PASSED" if d["passed"] else "FAILED",
                             "checks": d["summary"]["checks_total"], "warnings": d["summary"]["warnings"], "run": pretty(d["run_id"])})
        if rows:
            st.subheader("Latest quality gates")
            st.dataframe(pd.DataFrame(rows), hide_index=True, width="stretch")

    # ---------------------------------------------------------------- ingest profile
    with tabs[1]:
        if not profile_runs:
            st.info("No ingest profile yet.")
        else:
            pick = st.selectbox("Run", profile_runs, format_func=lambda n: pretty(run_id_of(n)), key="profile_run")
            doc = json.loads(read_text(pick))
            df = pd.DataFrame(doc["findings"])
            st.caption(f"batch {doc['batch_id']} · as-of {doc['as_of_date']} · {len(df)} findings")
            if len(df):
                a, b = st.columns(2)
                sev = a.multiselect("Severity", SEV_ORDER, default=SEV_ORDER)
                tbl = b.multiselect("Table", sorted(df["table"].unique()), default=sorted(df["table"].unique()))
                f = df[df["severity"].isin(sev) & df["table"].isin(tbl)]
                st.dataframe(f[["severity", "table", "column", "rule", "affected_rows", "pct_of_table", "description", "action"]], hide_index=True, width="stretch")
                st.bar_chart(f.groupby("rule")["affected_rows"].sum().sort_values(ascending=False))
            html = pick.replace(".json", ".html")
            if html in list_reports():
                with st.expander("Original HTML report"):
                    embed(html)

    # ---------------------------------------------------------------- gates
    with tabs[2]:
        layer = st.radio("Gate", ["processed", "curated", "warehouse"], horizontal=True, format_func=lambda x: {"processed": "G1 processed", "curated": "G2 curated", "warehouse": "G3 warehouse"}[x])
        g = runs(f"dq_{layer}_", ".json")
        if not g:
            st.info(f"No report for the {layer} gate yet.")
        else:
            pick = st.selectbox("Run", g, format_func=lambda n: pretty(run_id_of(n)), key=f"gate_{layer}")
            d = json.loads(read_text(pick))
            (st.success if d["passed"] else st.error)(f"{'PASSED' if d['passed'] else 'FAILED'} · {d['summary']}")
            for line in d.get("blocking_failures", []):
                st.write("• " + line)
            checks = pd.DataFrame(d["checks"])
            show_status = st.multiselect("Status", sorted(checks["status"].unique()), default=[s for s in ("FAIL", "WARN") if s in set(checks["status"])] or sorted(checks["status"].unique()), key=f"st_{layer}")
            st.dataframe(checks[checks["status"].isin(show_status)], hide_index=True, width="stretch")

    # ---------------------------------------------------------------- html reports
    for tab, name, label in ((tabs[3], "report.html", "business insights report"), (tabs[4], "warehouse_erd.html", "warehouse ER diagram")):
        with tab:
            if name in list_reports():
                embed(name, 1000)
            else:
                st.info(f"No {label} yet - notebook 07 writes reports/{name} (needs the Synapse warehouse).")

    with tabs[5]:
        st.dataframe(pd.DataFrame({"file": list_reports()}), hide_index=True, width="stretch")


page()
