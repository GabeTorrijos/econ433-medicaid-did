# Sources

Running list of sources for the ECON 433 Medicaid expansion DiD project.
For each source: what it supports, and whether we checked it directly.
Add new sources at the bottom of the right section. Include the date you accessed it.

Last updated: 2026-11-16

## Policy background

| Source | What it supports | Notes |
|---|---|---|
| [CRS: The ACA Medicaid Expansion](https://www.everycrsreport.com/reports/R43564.html) | 133% FPL threshold plus a 5% income disregard; *NFIB v. Sebelius* made expansion optional; federal minimum for children 6-18 rose to 133% FPL separately from the expansion | Congressional Research Service report. Accessed 2026-11-16 |
| [KFF Health News: why eligibility is described as 138%](https://kffhealthnews.org/news/khn-changes-how-it-describes-medicaid-eligibility-level-under-health-law/) | Why 138% (not 133%) is the effective cutoff | Accessed 2026-11-16 |
| [KFF: Understanding how states access the ACA enhanced match rates](https://files.kff.org/attachment/understanding-how-states-access-the-aca-enhanced-medicaid-match-rates-issue-brief) | Federal match for newly eligible adults: 100% (2014-2016), 95% (2017), 94% (2018), 93% (2019), 90% (2020+) | Accessed 2026-11-16 |
| [MACPAC: State and federal spending under the ACA](https://www.macpac.gov/subtopic/state-and-federal-spending-under-the-aca) | Second source for the match-rate schedule | Accessed 2026-11-16 |
| [KFF: Section 1115 waivers and childless adults](https://www.kff.org/7888d20) | Childless adults were excluded from Medicaid under federal rules before the ACA | Accessed 2026-11-16 |
| [KFF: Section 1115 waivers and childless adults (second page)](https://kff.org/63fbec2) | Some states (24 with waivers as of 2013) already covered childless adults, so control states are not all "pure" | Accessed 2026-11-16 |

## Treatment timing (which states, and when)

| Source | What it supports | Notes |
|---|---|---|
| [KFF: Status of State Action on the Medicaid Expansion Decision](https://www.kff.org/affordable-care-act/state-indicator/state-activity-around-expanding-medicaid-under-the-affordable-care-act/) | Implementation date for every state; basis for `data/expansion_dates.csv` | Table showed 41 adopters (incl. DC) and 10 non-adopters. Accessed 2026-11-16. Re-check before submitting, since the table can change |
| [PMC: Early Medicaid expansions under the ACA](https://pmc.ncbi.nlm.nih.gov/articles/PMC4015416) | Six early expanders before 2014: CA, CT, DC, MN, NJ, WA | Other sources list only four or five of these as early adopters, so the exact group depends on the definition. Accessed 2026-11-16 |

## Data and variables

| Source | What it supports | Notes |
|---|---|---|
| [IPUMS USA: health insurance variables in the ACS](https://usa.ipums.org/usa/acs_healthins.shtml) | `HCOVANY` coding: 1 = no coverage, 2 = covered | Accessed 2026-11-16 |
| [IPUMS USA: YNGCH](https://usa.ipums.org/usa-action/variables/YNGCH) | Age of youngest own child in household; 99 = no own child present; includes step and adopted children | Accessed 2026-11-16 |
| [IPUMS USA: POVERTY](https://usa.ipums.org/usa-action/variables/POVERTY) | Family income as a percent of the poverty threshold; 000 = N/A, 501 = 501% or more | Calculated by IPUMS, can differ from the Census Bureau's own poverty variable (`CBPOVERTY`). Accessed 2026-11-16 |
| [Census Bureau: changes for 2020 ACS 1-year estimates](https://www.census.gov/programs-surveys/acs/technical-documentation/user-notes/2021-02.html) | Why 2020 is excluded: standard 2020 1-year estimates were not released | Accessed 2026-11-16 |
| IPUMS USA citation | **To do:** copy the required citation from the IPUMS site after downloading the extract | IPUMS asks users to cite the data |

## Confounders and limitations

| Source | What it supports | Notes |
|---|---|---|
| [PMC: ACA dependent coverage provision](https://pmc.ncbi.nlm.nih.gov/articles/PMC3796102) | Dependent coverage to age 26 took effect September 23, 2010, nationwide; motivates the 26-64 robustness check | Accessed 2026-11-16 |
| [CMS fact sheet: young adults and the ACA](https://www.cms.gov/CCIIO/Resources/Files/adult_child_fact_sheet) | Second source for the dependent coverage rule | Accessed 2026-11-16 |
| [APPAM: ACA Medicaid enrollment among previously eligible adults](https://appam.confex.com/appam/2016/webprogram/Paper17730.html) | Welcome-mat effects may occur in non-expansion states too | Conference abstract, not a full paper. Accessed 2026-11-16 |
| [American Action Forum: the woodwork effect](https://www.americanactionforum.org/insight/the-woodwork-effect-costing-non-expansion-states-up-to-700-million-in-2014/) | Reported rise in Medicaid enrollment in non-expansion states in 2014 | Policy-group source (2014), so use cautiously. Accessed 2026-11-16 |

## Existing research (for the background section)

| Source | What it supports | Notes |
|---|---|---|
| [KFF: Effects of Medicaid expansion, literature review of 404 studies](https://www.kff.org/affordable-care-act/report/the-effects-of-medicaid-expansion-under-the-aca-updated-findings-from-a-literature-review) | Expansion states saw larger drops in uninsured rates than non-expansion states; findings on private coverage are mixed | Review covers studies through January 2020. Accessed 2026-11-16 |
| [Georgetown CCF: Frean, Gruber & Sommers on the welcome-mat effect](https://ccf.georgetown.edu/2016/05/18/understanding-acas-coverage-gains-welcome-mat-effect-state-marketplaces-keys-successful-expansion/) | Medicaid take-up rose among both the newly eligible and the already eligible | Blog summary of a paper. **To do:** find and cite the original journal article |

## Still to look up (not yet verified)

- [ ] Original journal article behind the Frean, Gruber & Sommers summary
- [ ] DiD methodology references, including the issues with staggered adoption in two-way fixed effects models
- [ ] Two or three primary studies of Medicaid expansion and uninsured rates, to cite in the background section
- [ ] Federal poverty guidelines used for Medicaid eligibility vs. Census poverty thresholds
