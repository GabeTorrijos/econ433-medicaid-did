# ECON 433: Medicaid Expansion and the Uninsured Rate

**Research question:** How does the ACA Medicaid expansion affect the uninsured rate among low-income adults?

**Short answer:** In our data, states that expanded Medicaid saw the uninsured rate among low-income adults fall by about 5 to 7 percentage points more than states that did not. Medicaid coverage rose by about 12 points over the same period. These are estimates from observational data, not proof of cause. See the limitations below.

**Approach:** A difference-in-differences design with state and year fixed effects. We use IPUMS USA American Community Survey data for 2008-2019 and look at adults aged 19-64 living at or below 138% of the federal poverty line. Standard errors are clustered by state.

Group project for ECON 433 (Public Economics) at California State University, Northridge.

## Results

Our main estimates are in [`output/results_table.md`](output/results_table.md), covering 12 specifications. Each is the estimated change in the probability of being uninsured, in percentage points, with 95% confidence intervals.

![Coefficient plot](output/coef_plot.png)

*Each dot is one specification and each bar is a 95% confidence interval. The main estimates cluster around -5 to -7 points. The placebo group (people above 400% of poverty, who should not be affected) is much smaller but not exactly zero.*

![Uninsured rate over time](output/trend_plot.png)

*The uninsured rate among low-income adults, for states that expanded in 2014 and states that had not expanded by 2019. The dashed line marks the start of expansion.*

![Event study: uninsured rate](output/event_study.png)

*The gap between the two groups in each year, relative to 2013. It stays close to zero before 2014 and falls afterward.*

![Event study: Medicaid coverage](output/event_study_medicaid.png)

*The same design with Medicaid coverage as the outcome. Coverage rises after 2014. There is a small, borderline difference in 2008.*

## Repository layout

```
R/                      analysis scripts, run in numbered order
data/expansion_dates.csv  expansion date for each state (our coding; see SOURCES.md)
data/raw/               IPUMS extract (not tracked, see below)
data/processed/         files the scripts create (not tracked)
output/                 tables and figures
SOURCES.md              sources behind each fact and choice
```

| Script | What it does |
|---|---|
| `01_clean.R` | Reads the IPUMS extract, applies the sample rules, builds the outcome and treatment variables, saves the cleaned data |
| `02_did_model.R` | Baseline and controlled models, trend plot, event study, parents vs. adults without children |
| `03_robustness.R` | Alternative samples and timing rules, comparison-group checks, state-specific trends, placebo test |
| `04_triple_diff.R` | Triple difference comparing low-income and high-income adults within the same states |
| `05_medicaid.R` | Medicaid coverage as the outcome, with its own event study |
| `06_results.R` | Combines the saved estimates into one table and the coefficient plot |

## How to run it

**1. Get the data.** The IPUMS terms do not allow redistributing the data, so it is not in this repo. Create a free account at [IPUMS USA](https://usa.ipums.org/) and build an extract with:

- **Samples:** ACS 1-year, 2008 through 2019 (not 2020, which has no standard release)
- **Variables:** `YEAR`, `STATEFIP`, `GQ`, `PERWT`, `YNGCH`, `SEX`, `AGE`, `MARST`, `RACE`, `HISPAN`, `EDUC`, `EMPSTAT`, `HCOVANY`, `HINSCAID`, `POVERTY`
- **Select cases:** `AGE` 19 to 64 (optional, but it keeps the file smaller)
- **Format:** CSV

Save the download as `data/raw/usa_00003.csv`. The scripts expect that exact name, so rename your file if IPUMS numbers it differently.

**2. Install the R packages:**

```r
install.packages(c("data.table", "dplyr", "here", "lfe", "stargazer", "ggplot2", "knitr"))
```

**3. Open `econ433-medicaid-did.Rproj` in RStudio.** The scripts find their files relative to the project folder, so open the project rather than a single script.

**4. Run the scripts in order, 01 through 06.** Script 06 reads results saved by 02, 03 and 04, so it has to go last. Scripts 03 and 04 re-read the full extract, so they are slower.

## Limitations

- **Not proof of cause.** The design assumes expansion and comparison states would have moved together without the expansion. The event studies show little difference before 2014, which supports this, but it cannot be proven.
- **The placebo is not exactly zero.** People above 400% of poverty, who should be unaffected, show a small drop (about 0.9 points). A triple difference that nets this out gives about 5.8 points. We cannot tell whether the gap reflects confounding or real spillover.
- **State-specific trends shrink the estimate.** Adding each state's own linear trend gives about 5.1 points, which is why we report a range of roughly 5 to 7 points.
- **Staggered adoption.** States expanded in different years. Goodman-Bacon (2021) shows that two-way fixed effects estimates can be biased when treatment effects change over time, and our event studies suggest the effect built up over about two years. A comparison using only 2014 expanders gives a similar answer, but we did not use newer staggered-adoption estimators.
- **Medicaid rose more than uninsurance fell** (about 12 vs. 7 points). Some people may have switched from other coverage, but our extract has no private-coverage variable, so we cannot test this. The Medicaid variable also includes other government-assistance plans.
- **Other state events.** Disasters and one-time policy changes are not individually addressed. State trends only handle gradual drift.
- **Measurement.** ACS income only approximates Medicaid's eligibility rules, income covers the past 12 months while insurance status is current, and the parent variable only sees children living in the household.

More detail and sources for each choice are in [`SOURCES.md`](SOURCES.md).

## Data and credit

Survey data are from the U.S. Census Bureau's American Community Survey, accessed through IPUMS USA. The data are not redistributed here. State expansion dates were compiled from KFF's [state-by-state tracker](https://www.kff.org/affordable-care-act/state-indicator/state-activity-around-expanding-medicaid-under-the-affordable-care-act/); see `SOURCES.md` for details.

**IPUMS citation:**

> Steven Ruggles, Sarah Flood, Matthew Sobek, Daniel Backman, Grace Cooper, Julia A. Rivera Drew, Stephanie Richards, Renae Rodgers, Jonathan Schroeder, and Kari C.W. Williams. IPUMS USA: Version 16.0 [dataset]. Minneapolis, MN: IPUMS, 2025. https://doi.org/10.18128/D010.V16.0

## References

Goodman-Bacon, Andrew. 2021. "Difference-in-Differences with Variation in Treatment Timing." *Journal of Econometrics* 225(2): 254-277. https://doi.org/10.1016/j.jeconom.2021.03.014