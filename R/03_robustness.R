# Clear the workspace
rm(list=ls())

# Load packages
library(dplyr)
library(lfe)
library(stargazer)
library(here)

# Load the cleaned data from 01_clean.R
df <- readRDS(here("data", "processed", "acs_clean.rds"))

# Create the robustness samples
# Ages 26-64 (everyone is past the dependent coverage age of 26)
df_26 <- df %>%
  filter(AGE >= 26)

# Drop the six early exander states (CA, CT, DC, MN, NJ, WA)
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