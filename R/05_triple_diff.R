# Clear the workspace
rm(list=ls())

# Load the packages
library(data.table)
library(dplyr)
library(lfe)
library(stargazer)
library(here)

# Triple difference: low-income adults (eligible for expanded Medicaid)
# versus high-income adults (not eligible), within the same states

# Read the raw IPUMS extract, keeping only the columns needed
acs_all <- fread(here("data", "raw", "usa_00003.csv"),
                 select=c("YEAR", "STATEFIP", "GQ", "PERWT", "AGE", "HCOVANY", "POVERTY"))

# Keep private households, ages 19-64, and the two income groups:
# at or below 138% of poverty, and above 400%

ddd <- acs_all %>%
  filter(GQ %in% c(1, 2, 5),
         AGE>=19,
         AGE<=64,
         (POVERTY>=1 & POVERTY<=138) | POVERTY>400)

rm(acs_all)

# Create a dummy that is 1 if the person has no health insurance
ddd$UNINSURED <- as.numeric(ddd$HCOVANY==1)

# Create a dummy that is 1 for the low-income (eligible) group
ddd$LOW <- as.numeric(ddd$POVERTY<=138)

# Load the first treated year for each state and merge it in
expansion_dates <- read.csv(here("data", "expansion_dates.csv"))

expansion_dates <- expansion_dates %>%
  select(statefip, first_treated_year)

ddd <- ddd %>%
  inner_join(expansion_dates, by=c("STATEFIP"="statefip"))

# Create a dummy that is 1 if the person's state had expanded Medicaid
# by that year (same rule as in 01_clean.R)
ddd$TREATED <- as.numeric(!is.na(ddd$first_treated_year) & ddd$YEAR>=ddd$first_treated_year)

# Check the sample
nrow(ddd)
table(ddd$LOW)
ddd %>%
  group_by(LOW) %>%
             summarize(mean_uninsured=weighted.mean(UNINSURED, PERWT))

# Create the triple-difference variable: 1 only for low-income people
# in a state that has expanded Medicaid
ddd$TREATED_LOW <- ddd$TREATED*ddd$LOW

# Create group IDs for the three sets of fixed effects
ddd$STATE_YEAR <- ddd$STATEFIP*10000 + ddd$YEAR
ddd$STATE_LOW <- ddd$STATEFIP*10 + ddd$LOW
ddd$YEAR_LOW <- ddd$YEAR*10 + ddd$LOW

# Run the triple-difference regression
d1 <- felm(UNINSURED ~ TREATED_LOW | STATE_YEAR + STATE_LOW + YEAR_LOW | 0 | STATEFIP,
           data=ddd, weights=ddd$PERWT)

stargazer(d1, type="text", keep="TREATED_LOW")

# Collect the triple-difference result for 04_results.R
# (pulls the estimate, clustered standard error, and sample size from a model)
get_row <- function(model, label, term="TREATED") {
  ct <- summary(model)$coefficients
  data.frame(spec=label, estimate=ct[term, 1], se=ct[term, 2], n=model$N)
}

results_05 <- get_row(d1, "Triple difference", term="TREATED_LOW")
results_05

saveRDS(results_05, here("data", "processed", "results_05.rds"))