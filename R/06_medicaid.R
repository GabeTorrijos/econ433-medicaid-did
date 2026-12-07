# Clear the workspace
rm(list=ls())

# Load packages
library(dplyr)
library(lfe)
library(stargazer)
library(here)
library(ggplot2)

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

# Event study: 2014 expansion states versus states untreated through 2019
df$EXPANDED_2014 <- df$first_treated_year %in% 2014
df$UNTREATED_2019 <- is.na(df$first_treated_year) | df$first_treated_year>2019

es_df <- df %>%
  filter(EXPANDED_2014 | UNTREATED_2019)

# Create one dummy per year that is 1 for people in 2014 expansion states
# in that year (2013 is left out as the reference year)
for (y in c(2008:2012, 2014:2019)) {
  es_df[[paste0("EXP_", y)]] <- as.numeric(es_df$EXPANDED_2014 & es_df$YEAR==y)
}

# Check the sample and the new dummies
length(unique(es_df$STATEFIP))
table(es_df$YEAR, es_df$EXP_2014)

# Event study regression: the gap in Medicaid coverage between the two
# groups in each year, relative to 2013
es <- felm(MEDICAID ~ EXP_2008 + EXP_2009 + EXP_2010 + EXP_2011 + EXP_2012 +
             EXP_2014 + EXP_2015 + EXP_2016 + EXP_2017 + EXP_2018 + EXP_2019 |
             STATEFIP + YEAR | 0 | STATEFIP, data=es_df, weights=es_df$PERWT)

stargazer(es, type="text")

# Pull out the coefficient and standard errors (times 100 for percentage points)
es_coef <- summary(es)$coefficients
es_plot_df <- data.frame(YEAR=c(2008:2012, 2014:2019),
                         estimate=100*es_coef[, 1],
                         se=100*es_coef[, 2])

# Add the reference year (2013) at zero and build 95% confidence intervals
es_plot_df <- rbind(es_plot_df, data.frame(YEAR=2013, estimate=0, se=0))
es_plot_df$lower <- es_plot_df$estimate - 1.96*es_plot_df$se
es_plot_df$upper <- es_plot_df$estimate + 1.96*es_plot_df$se

# Create the event study plot
es_plot <- ggplot(data=es_plot_df) +
  geom_hline(yintercept=0) +
  geom_vline(xintercept=2013.5, linetype="dashed") +
  geom_pointrange(aes(x=YEAR, y=estimate, ymin=lower, ymax=upper)) + 
  scale_x_continuous(breaks=2008:2019) + 
  labs(x="Year", y="Change in Medicaid coverage vs. 2013 (percentage points)",
       title="Event study: Medicaid coverage, 2014 expansion")

es_plot

# Save the plot to the output folder
dir.create(here("output"), showWarnings=FALSE)
ggsave(here("output", "event_study_medicaid.png"), plot=es_plot, width=8, height=5, dpi=300)
