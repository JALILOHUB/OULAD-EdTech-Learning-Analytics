# AN9–AN13 Roadmap Renumbering Impact Map

**Status:** The current AN9–AN13 sequence is adopted on this feature branch. Historical query identifiers and completed-stage references remain unchanged; only current roadmap statements have been aligned.  
**Branch:** `feat/an9-controlled-semantic-cleaning`

## 1. Proposed future sequence

| Identifier | Proposed scope | Status |
|---|---|---|
| AN9 | Controlled semantic cleaning and educational analysis | Current planning workstream |
| AN10 | Metric contracts and curated reporting outputs | Planned after AN9 |
| AN11 | Power BI | Planned after AN10 |
| AN12 | Final analytical report | Planned after AN11 |
| AN13 | Separate Data Science / Machine Learning phase | Deferred until analytical phase completion |

The repository's historical roadmap used AN9 for Power BI and AN10 for predictive readiness. Those historical labels remain valid in their original context and must not be changed by a global text replacement.


## 1.1 Explicit legacy-to-proposed identifier crosswalk

| Legacy identifier and meaning | Proposed identifier and meaning | Treatment |
|---|---|---|
| Old AN9 — Power BI | New AN11 — Power BI | Update only current roadmap statements; preserve historical labels |
| Old AN10 — Predictive readiness | New AN13 — Separate Data Science / Machine Learning phase | Preserve historical AN7/AN10 handover references; update only approved future roadmap prose |
| Old AN11 — Final consolidated analytical report | New AN12 — Final analytical report | Preserve the title and historical wording in reports already written under the old sequence |
| No legacy AN9 equivalent — cleaning | New AN9 — Controlled semantic cleaning and educational analysis | New stage |
| No legacy AN10 equivalent — metric contracts | New AN10 — Metric contracts and curated reporting outputs | New stage inserted before Power BI |

**Identifier collision warning:** AN11 changes meaning. In particular, reports/final_report.md contains an old “AN11 — this consolidated report” reference. It must not be silently interpreted as the new AN11 Power BI stage. Historical references remain valid in their original context.

## 2. Classification rules

Every occurrence of AN9/AN10 must be assigned one of these classes before any update:

1. **Historical identifier:** a label used by a completed or retained historical analysis. Preserve it.
2. **Current roadmap statement:** describes what comes next from the current project state. Update only after the new sequence is approved.
3. **Future-stage reference:** describes a planned dependency or deliverable. Update only when the corresponding roadmap decision is approved.
4. **Evidence/query identifier:** embedded in SQL, notebook outputs, filenames, or evidence paths. Preserve it to protect lineage.
5. **Ambiguous reference:** insufficient context; leave unchanged until reviewed.

## 3. Initial impact inventory

The following paths were identified in the prior repository review as relevant to AN9/AN10 references. This is a review inventory, not a verified count of every occurrence in the current main tree. AN9.00 and a targeted repository search must confirm the current contents before any document is edited.

| Repository path | Initial classification target | Handling |
|---|---|---|
| `README.md` | Current roadmap/status | Review for controlled update |
| `sql/04_analytics/README.md` | Historical query inventory and future status | Preserve query identifiers; review roadmap prose only |
| `sql/05_part3/README.md` | AN8 closeout and next-workstream references | Preserve P3 evidence; review only future-stage prose |
| `sql/05_part3/P3.08_educational_indicator_baseline.sql` | Historical query/evidence | Preserve |
| `notebooks/README.md` | Notebook sequence and roadmap | Review future-stage prose only |
| `notebooks/05_python_advanced_analytics.ipynb` | Historical notebook reference | Preserve |
| `notebooks/07_an5_engagement_sensitivity.ipynb` | Historical notebook reference | Preserve |
| `notebooks/09_an7_outcome_associations.ipynb` | Historical notebook reference | Preserve |
| `notebooks/10_an8_validated_metrics_and_marts.ipynb` | Historical AN8 evidence | Preserve |
| `notebooks/11_an8_part3_semantic_analysis.ipynb` | Historical AN8 evidence and handover | Preserve |
| `reports/AN8_initial_results_and_scope_extension.md` | Historical evidence and future references | Classify each occurrence |
| `reports/final_report.md` | Final deliverable / roadmap | Review future-stage prose only |
| `reports/AN8_part2_analytical_findings_report.md` | Historical AN8 evidence | Preserve |
| `reports/AN7_final_report.md` | Historical AN7 evidence | Preserve |
| `docs/analysis_progress_ledger.md` | Historical log and current next work order | Preserve history; append current approved state |
| `docs/AN7_outcome_associations_plan.md` | Historical plan | Preserve |
| `docs/AN8_phase1_execution_handover.md` | Historical handover | Preserve |
| `docs/architecture.md` | Current architecture and roadmap | Review future-stage prose |
| `docs/analysis_log.md` | Historical decisions and current decisions | Preserve history; append approved decision |
| `docs/business_questions.md` | Current roadmap | Review future-stage prose |
| `docs/AN6_recorded_vle_activity_patterns_plan.md` | Historical AN6 plan | Preserve |
| `docs/AN8_implementation_specification.md` | Historical AN8 specification | Preserve historical numbering |
| `docs/AN8_part3_deep_cleaning_analysis_plan.md` | Historical AN8/Part 3 plan and downstream references | Preserve evidence; review future references |


## 3.1 Main-branch count seed

The following counts were supplied in the review as a baseline from main at commit 620a105. They are retained as a starting-point inventory, not as a substitute for the token-level scan. The counts represent the supplied AN9/AN10 reference totals per file; the scan output must be used to establish exact occurrences, context, and classification.

| Repository path | Supplied AN9/AN10 count |
|---|---:|
| docs/analysis_progress_ledger.md | 30 |
| docs/AN8_part3_deep_cleaning_analysis_plan.md | 12 |
| docs/analysis_log.md | 10 |
| docs/architecture.md | 7 |
| docs/business_questions.md | 5 |
| docs/AN8_implementation_specification.md | 5 |
| reports/AN8_initial_results_and_scope_extension.md | 4 |
| README.md | 2 |
| notebooks/README.md | 2 |
| reports/final_report.md | 2 |
| sql/05_part3/README.md | 2 |
| sql/04_analytics/README.md | 2 |

The review identified 23 files containing historical AN11 references. Their individual paths and line-level contexts are to be established by the scanner; the legacy AN11 crosswalk above is particularly important for reports/final_report.md.

## 4. AN9.00 verification requirements

The read-only continuity inventory and subsequent repository review must:
- run scripts/an9_reference_scan.py against the reviewed ref and retain its CSV output outside Git;
- compare exact AN9/AN10/AN11/AN12/AN13 occurrence counts with this supplied baseline, explaining differences caused by branch additions or counting method;

- verify the current existence and exact paths of the 23 listed files;
- search for all current occurrences of AN9, AN10, AN11, AN12, and AN13 in Markdown, SQL comments, notebook Markdown/code source, and reports;
- capture a short surrounding context for each occurrence;
- classify each occurrence using Section 2;
- distinguish a true roadmap statement from a historical identifier or evidence reference;
- identify additional paths not included in the initial list;
- report missing paths rather than silently substituting another file.

The initial list is not asserted to be a complete or current file count. The exact occurrence inventory is an AN9.00 repository task, not a database SQL task.

## 5. Change-control decision

Current roadmap statements in the feature branch have been aligned to the adopted AN9–AN13 sequence. Historical analysis IDs, SQL IDs, evidence paths, retained outputs, and completed-stage descriptions remain unchanged. This map governs any remaining contextual review and prevents global renumbering.
