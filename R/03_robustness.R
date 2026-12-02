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