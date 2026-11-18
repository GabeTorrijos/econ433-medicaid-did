# Clear the workspace
rm(list=ls())

# Load packages
library(dplyr)
library(lfe)
library(stargazer)
library(here)

# Load the cleaned data from 01_clean.R
df <- readRDS(here("data", "processed", "acs_clean.rds"))

# Check that everything survived the save and reload
dim(df)
names(df)
table(df$YEAR, df$TREATED)

# Run the baseline DiD regression: state and year fixed effects,
# weighted by PERWT, standard errors clustered by state
r1 <- felm(UNINSURED ~ TREATED | STATEFIP + YEAR | 0| STATEFIP, data=df, weights=df$PERWT)

stargazer(r1, type="text")

# Add individual controls (categorical controls go in as fixed effects,
# which gives the same TREATED estimate as dummies but uses less memory)
r2 <- felm(UNINSURED ~ TREATED + AGE + I(AGE^2) | STATEFIP + YEAR + SEX + RACE + HISPAN + EDUC +MARST | 0 | STATEFIP, data=df, weights=df$PERWT)

stargazer(r1, r2, type="text", keep="TREATED")
