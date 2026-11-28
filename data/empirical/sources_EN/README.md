# CAMPS-Japan historical data sources

This companion documents the two historical experiments in the JPM submission, 1994–2003 and 2009–2018. It accompanies the model, analysis scripts and simulation exports in the public code repository given on the title page, where this directory is `data/empirical/sources_EN/`.

## Reproducing the demographic inputs

Open **Demographic_Inputs_EN.xlsx**. Start with **Opening 1994** and **Opening 2009**. The last column compares every reconstructed integer age-bin count with the v4.4 model. Totals of 513 and 617 include 75 and 137 retirees. The two groups of unemployment rates serve different stages of setup. The formula sheets preserve this distinction.

**Entry 1994** reconstructs net additions from insured totals and age shares before rounding. **Entry 2009** maps the 2008 education distribution of new-graduate hires to model entry ages. The model applies the published rounded weights, which sum to 1.001. The period and population measured by each source are part of the definition of each proxy.

**End age checks** gives the FY2003 and FY2018 distribution, with ages 85+ pooled for comparison. **Validation** checks the 65+/under-65 ratio against all available annual observations. At year-end the gross-up uses the all-age unemployment proxy. In the first window, pensioners aged 60–64 belong in the denominator.

## Finding a source

`source_index.csv` describes 23 source folders. Each numbered English folder has a short guide. `original_file_inventory.csv` identifies the working files by their original titles, sizes and SHA-256 checksums. The suffixes 11a and 11b distinguish the national-unemployment reference series from the covered-population series. The folder for 2024 identifies forward-looking material separately from the historical simulations.

This companion contains English documentation, demographic calculations and selected tabular inputs. Original Japanese publication titles are preserved for retrieval. Third-party source PDFs, vendor spreadsheets and commercial reference series are represented by citations or inventory records. The full historical input workbooks, analysis scripts and simulation exports are in the code repository. Source links reflect the references recorded in the working files.
