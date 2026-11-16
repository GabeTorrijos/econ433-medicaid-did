# Clear the workspace
rm(list=ls())

# Load packages
library(data.table)    # fread() reads the large IPUMS file quickly
library(dplyr)
library(here)          # builds file paths from project root

# Read only the columns needed from the IPUMS extract
# (fread instead of read.csv because the file is 2.2 GB)
keep_cols <- c("YEAR", "STATEFIP", "GQ", "PERWT", "YNGCH", "SEX", "AGE",
               "MARST", "RACE", "HISPAN", "EDUC", "EMPSTAT",
               "HCOVANY", "HINSCAID", "POVERTY")

acs_raw <- fread(here("data", "raw", "usa_00003.csv"), select=keep_cols)

# Check the size and the years covered
dim(acs_raw)
table(acs_raw$YEAR)

# Inspect codes before filtering
table(acs_raw$GQ)
range(acs_raw$AGE)
table(acs_raw$HCOVANY)
summary(acs_raw$POVERTY)

# Keep private households (GQ 1, 2, 5), ages 19-64, and people at or
# below 138% of the poverty line (POVERTY = 0 means not applicable)
acs <- acs_raw %>%
  filter(GQ %in% c(1, 2, 5),
         AGE >= 19,
         AGE <= 64,
         POVERTY >= 1,
         POVERTY <= 138)

nrow(acs_raw)
nrow(acs)

# Check the IPUMS codes for the youngest-child variable
table(acs$YNGCH)

# Create a dummy that is 1 if the person has no health insurance
# (HCOVANY: 1 = no coverage, 2 = has coverage)
acs$UNINSURED <- as.numeric(acs$HCOVANY==1)

# Create a dummy that is 1 if the person has a child under 19 in
# the household (YNGCH is the age of the youngest own child; 98 and 99
# are not real aes, so they end up counted as no a parent)
acs$PARENT <- as.numeric(acs$YNGCH<19)

# Check that the new variables match the codes they came from
table(acs$HCOVANY, acs$UNINSURED)
table(acs$PARENT)

# Weighted uninsured rate for each year
acs %>%
  group_by(YEAR) %>%
  summarize(uninsured_rate=weighted.mean(UNINSURED, PERWT))

# Load the Medicaid expansion dates (one row per state)
expansion <- read.csv(here("data", "expansion_dates.csv"))

# Keep only the columns needed for the merge
expansion <- expansion %>%
  select(statefip, first_treated_year, early_expander)

# Merge the expansion dates into the ACS data by state
acs <- acs %>%
  inner_join(expansion, by=c("STATEFIP"="statefip"))

nrow(acs)

# Create a dummy that is 1 if the person's state had expanded Medicaid
# by that year (never-adopters have NA in first_treated_year)
acs$TREATED <- as.numeric(!is.na(acs$first_treated_year) & acs$YEAR>=acs$first_treated_year)

# Count the treated states in each year
acs %>%
  group_by(YEAR) %>%
  summarize(treated_states=n_distinct(STATEFIP[TREATED==1]))

# Save the cleaned data for the model scripts
dir.create(here("data", "processed"), showWarnings=FALSE)
saveRDS(acs, here("data", "processed", "acs_clean.rds"))