# Clear the workspace
rm(list=ls())

# Load packages
library(dplyr)
library(lfe)
library(stargazer)
library(here)

# Mechanism check: if the expansion lowered the uninsured rate by getting
# people onto Medicaid, then Medicaid coverage should rise

# Load the cleaned data from 01_clean.R
df <- readRDS(here("data", "processed", "acs_clean.rds"))

# Inspect the codes before building the new variable
table(df$HINSCAID)

# Create a dummy that is 1 if the person has Medicaid or other
# government assistance coverage (HINSCAID: 1 = no, 2 = yes)
df$MEDICAID <- as.numeric(df$HINSCAID==2)

# Check that the new variable matches the codes it came from
table(df$HINSCAID, df$MEDICAID)

# Weighted Medicaid coverage rate by year, for states that expanded in 2014
# versus states still untreated in 2019
df %>%
  filter(first_treated_year %in% 2014 | is.na(first_treated_year) | first_treated_year>2019) %>%
  mutate(EXPANDED_2014=first_treated_year %in% 2014) %>%
  group_by(YEAR, EXPANDED_2014) %>%
  summarize(medicaid_rate=weighted.mean(MEDICAID, PERWT)) %>%
  print(n=Inf)

# Same two models as in 02_did_model.R, with Medicaid as the outcome
m1 <- felm(MEDICAID ~ TREATED | STATEFIP + YEAR | 0 | STATEFIP, data=df, weights=df$PERWT)

m2 <- felm(MEDICAID ~ TREATED + AGE + I(AGE^2) | STATEFIP + YEAR + SEX + RACE + HISPAN + EDUC + MARST | 0 | STATEFIP, data=df, weights=df$PERWT)

stargazer(m1, m2, type="text", keep="TREATED",
          column.labels=c("Baseline", "With controls"))
