# FWA Provider Anomaly Detection (Bayesian Hierarchical)

This repo/notebook demonstrates a **provider-level anomaly detection** workflow for **Fraud, Waste, and Abuse (FWA)** using **real, public** data:

- Medicare **Physician & Other Practitioners PUF (Part B)** — provider × HCPCS volumes/payments  
- Medicare **Part D Prescribers PUF** — provider × drug prescribing  
- **HHS-OIG LEIE** — exclusions list for weak/partial labels  
- **ZIP → HRR crosswalk** — to model regional random effects (HRR)

The notebook builds **peer-normalized features** (by *specialty × HRR*) and fits a **Bayesian hierarchical model** (PyMC) to rank providers by anomaly propensity, then compares against a **non-hierarchical baseline** (Isolation Forest).

> **Target outcome:** reduce **false positives ≈ 18%** while maintaining **~80% precision** among top-flagged NPIs (compared at a matched precision operating point).

---

## Quick Start (Colab)

1. Open the notebook: `FWA_Bayesian_Anomaly_RealData_YYYYMMDD_HHMM.ipynb` (provided alongside this README).  
2. Run all cells. The notebook will `pip install` dependencies and `wget` the public CSVs/ZIPs.  
3. Review printed **precision@K** tables, matched-precision **FP counts**, and CSV exports in `out/`.

If running locally with Conda:

```bash
conda env create -f environment_fwa_bayesian.yml
conda activate fwa-bayes
python -m pip install -U pip
# then open the notebook in Jupyter/VS Code
```

---

## Repo Layout

```
.
├── FWA_Bayesian_Anomaly_RealData_*.ipynb     # Colab-ready notebook
├── README_FWA_Bayesian_Anomaly.md            # This file
├── environment_fwa_bayesian.yml              # Conda environment (optional)
├── data/                                     # Downloaded inputs (auto-created)
│   ├── partb_puf.csv
│   ├── partd_puf.csv
│   ├── leie.csv
│   └── zip_hrr.csv
└── out/                                      # Model outputs (auto-created)
    ├── top_iso.csv
    └── top_bayes.csv
```

---

## What the Notebook Does

1. **Download & normalize data** (NPI keys, specialty, ZIP→HRR)  
2. **Feature engineering**: peer-normalized z-scores for volume/cost/intensity & derived ratios  
3. **Baselines**: Isolation Forest (unsupervised)  
4. **Bayesian hierarchical model** (PyMC): random intercepts for **specialty** and **HRR**  
5. **Scoring & ranking**: posterior mean anomaly score  
6. **Evaluation**: precision@K, matched-precision FP comparison, CSV exports for SME review

---

## Evaluation & Operating Point

- **Weak labels**: LEIE NPIs (positives) matched to PUF NPIs; all others are unlabeled/assumed negative for ranking evaluation.  
- **Precision target**: Choose an operating point (e.g., 0.80) and compare **false positives** between rankers at the smallest *K* achieving that precision.  
- **Temporal backtesting** (optional): train on year *t*, test on *t+1* when multiple vintages are available.

---

## Tuning Tips

- Add **richer mix features**: HCPCS-level shares, place-of-service mix; Part D **brand share by drug class** (opioids, antipsychotics, etc.).  
- Consider **random slopes** for select mix features in the hierarchical layer.  
- If LEIE has limited NPIs, add **careful fuzzy name matching** to expand positives (still noisy).  
- If precision is very high but FP reduction ~0%, increase *K* or modestly relax precision to see separation.

---

## Ethics & Compliance

- **FWA ranking ≠ guilt**. Use this output only as **triage** for human review.  
- Document thresholds, monitor for **bias**, and maintain an **appeals/exoneration** path.  
- Respect all data licenses. Do not attempt re-identification.  
- For production, add **audit logging**, **model cards**, and regular **performance monitoring**.

---

## Known Limitations

- LEIE ≠ comprehensive ground truth; labels are **noisy** and **incomplete**.  
- PUFs are **aggregated** and may omit granular risk adjustment available in RIF/VRDC.  
- Results depend on year, specialty mix, and feature coverage.

---

## Troubleshooting

- **Download fails**: update the URLs in Section 1 of the notebook to the latest dataset vintages.  
- **Precision too high, no FP gain**: expand *K*, add features, or introduce random slopes.  
- **PyMC sampling slow**: try `pm.sample(draws=800, tune=800, chains=2, target_accept=0.9)` or switch to ADVI for a quick pass.

---

## Reproducibility

- Record package versions (`pip freeze` or `conda env export`).  
- Save the notebook as an HTML/PDF alongside `out/top_*` CSVs.  
- Consider pinning package versions in `environment_fwa_bayesian.yml` for long-lived runs.

---

## Attribution

- CMS: Part B/Part D Public Use Files (PUFs)  
- HHS-OIG: LEIE exclusions database  
- Dartmouth Atlas: ZIP→HRR crosswalk

*Generated: 2025-10-14 18:54 *
