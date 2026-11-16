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