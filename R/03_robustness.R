# Clear the workspace
rm(list=ls())

# Load packages
library(dplyr)
library(lfe)
library(stargazer)
library(here)
library(data.table)

# Load the cleaned data from 01_clean.R
df <- readRDS(here("data", "processed", "acs_clean.rds"))

# Create the robustness samples
# Ages 26-64 (everyone is past the dependent coverage age of 26)
df_26 <- df %>%
  filter(AGE >= 26)

# Drop the six early expander states (CA, CT, DC, MN, NJ, WA)
df_noearly <- df %>%
  filter(early_expander == 0)

# Check the samples
range(df_26$AGE)
length(unique(df_noearly$STATEFIP))

# Run the baseline DiD regression on each sample
b1 <- felm(UNINSURED ~ TREATED | STATEFIP + YEAR | 0 | STATEFIP, data=df, weights=df$PERWT)

b2 <- felm(UNINSURED ~ TREATED | STATEFIP + YEAR | 0 | STATEFIP, data=df_26, weights=df_26$PERWT)

b3 <- felm(UNINSURED ~ TREATED | STATEFIP + YEAR | 0 | STATEFIP, data=df_noearly, weights=df_noearly$PERWT)

stargazer(b1, b2, b3, type="text", keep="TREATED",
          column.labels=c("Baseline", "Ages 26-64", "Drop early expanders"))

# Load the expansion dates and work out the year and day for each state
expansion <- read.csv(here("data", "expansion_dates.csv"))
expansion$IMPL_DATE <- as.Date(expansion$implementation_date, format="%Y-%m-%d")
expansion$IMPL_YEAR <- as.numeric(format(expansion$IMPL_DATE, "%Y"))
expansion$IMPL_DOY <- as.numeric(format(expansion$IMPL_DATE, "%j"))

expansion <- expansion %>%
  select(statefip, IMPL_YEAR, IMPL_DOY)

# Merge the implementation timing into the ACS data by state
df <- df %>%
  inner_join(expansion, by=c("STATEFIP"="statefip"))

nrow(df)

# Create the fraction of each year the expansion was in effect
# (1 in years after the expansion year, the partial share in the expansion
# year, and 0 before; never-adopters end up as NA and are set to 0)
df$TREATED_FRAC <- (df$YEAR>df$IMPL_YEAR) + (df$YEAR==df$IMPL_YEAR) * (366 - df$IMPL_DOY)/365
df$TREATED_FRAC[is.na(df$TREATED_FRAC)] <- 0

# Check the states with a partial first year
df %>%
  filter(TREATED_FRAC>0 & TREATED_FRAC<1) %>%
  distinct(STATEFIP, YEAR, TREATED_FRAC)

# Run the baseline DiD regression with the fractional-year treatment
b4 <- felm(UNINSURED ~ TREATED_FRAC | STATEFIP + YEAR | 0 | STATEFIP, data=df, weights=df$PERWT)

stargazer(b1, b4, type="text", keep="TREATED",
          column.labels=c("Baseline rule", "Fractional-year rule"))

# Comparison group checks
# Never-adopters only: drop the 7 states that expanded after 2019
df_never <- df %>%
  filter(is.na(first_treated_year) | first_treated_year<=2019)

# 2014 group only: also drop the states that expanded from 2015 to 2019
df_clean <- df %>%
  filter(first_treated_year %in% 2014 | is.na(first_treated_year) | first_treated_year>2019)

# Check the number of states in each sample
length(unique(df_never$STATEFIP))
length(unique(df_clean$STATEFIP))

# Same baseline DiD regression on each sample
c1 <- felm(UNINSURED ~ TREATED | STATEFIP + YEAR | 0 | STATEFIP, data=df_never, weights=df_never$PERWT)

c2 <- felm(UNINSURED ~ TREATED | STATEFIP + YEAR | 0 | STATEFIP, data=df_clean, weights=df_clean$PERWT)

stargazer(b1, c1, c2, type="text", keep="TREATED",
          column.labels=c("Baseline", "Never-adopters", "2014 only"))

# State-specific linear trends: let each state have its own straight-line
# trend in the uninsured rate
df$STATE_F <- factor(df$STATEFIP)
df$TREND <- df$YEAR - 2008

t1 <- felm(UNINSURED ~ TREATED | STATE_F + YEAR + TREND:STATE_F | 0 | STATEFIP, data=df, weights=df$PERWT)

stargazer(b1, t1, type="text", keep="TREATED",
          column.labels=c("Baseline", "State trends"))

# Placebo check: people above 400% of the poverty line, who earn too much
# to qualify for expanded Medicaid
# Free up memory from the earlier samples
rm(df, df_26, df_noearly, df_never, df_clean)

# Read the raw IPUMS extract again, keeping only the columns needed
acs_all <- fread(here("data", "raw", "usa_00003.csv"),
                 select=c("YEAR", "STATEFIP", "GQ", "PERWT", "AGE", "HCOVANY", "POVERTY"))

# Keep private households, ages 19-64, and people above 400% of poverty
placebo <- acs_all %>%
  filter(GQ %in% c(1, 2, 5),
         AGE>=19,
         AGE<=64,
         POVERTY>400)

rm(acs_all)

# Create a dummy that is 1 if the person has no health insurance
placebo$UNINSURED <- as.numeric(placebo$HCOVANY==1)

# Load the first treated year for each state and merge it in
expansion_dates <- read.csv(here("data", "expansion_dates.csv"))
expansion_dates <- expansion_dates %>%
  select(statefip, first_treated_year)

placebo <- placebo %>%
  inner_join(expansion_dates, by=c("STATEFIP"="statefip"))

# Create a dummy that is 1 if the person's state had expanded Medicaid
# by that year (same rule as in 01_clean.R)
placebo$TREATED <- as.numeric(!is.na(placebo$first_treated_year) & placebo$YEAR>=placebo$first_treated_year)

# Check the placebo sample
nrow(placebo)
range(placebo$POVERTY)
weighted.mean(placebo$UNINSURED, placebo$PERWT)

# Run the same DiD regression on the placebo sample
p1 <- felm(UNINSURED ~ TREATED | STATEFIP + YEAR | 0 | STATEFIP, data=placebo, weights=placebo$PERWT)

stargazer(b1, p1, type="text", keep="TREATED",
          column.labels=c("Main sample(138% or less)", "Placebo (above 400%"))

# Collect the robustness results into a small table for 04_results.R
# (pulls the estimate, clustered standard error, and sample size from a model)
get_row <- function(model, label, term="TREATED") {
  ct <- summary(model)$coefficients
  data.frame(spec=label, estimate=ct[term, 1], se=ct[term, 2], n=model$N)
}

results_03 <- rbind(get_row(b2, "Ages 26-64"),
                    get_row(b3, "Drop early expanders"),
                    get_row(b4, "Fractional-year timing", term="TREATED_FRAC"),
                    get_row(c1, "Never-adopter controls"),
                    get_row(c2, "2014 expanders only"),
                    get_row(t1, "State linear trends"),
                    get_row(p1, "Placebo (above 400% of poverty)"))
results_03

saveRDS(results_03, here("data", "processed", "results_03.rds"))