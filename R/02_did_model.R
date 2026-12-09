# Clear the workspace
rm(list=ls())

# Load packages
library(dplyr)
library(lfe)
library(stargazer)
library(here)
library(ggplot2)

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
r2 <- felm(UNINSURED ~ TREATED + AGE + I(AGE^2) | STATEFIP + YEAR + SEX + RACE + HISPAN + EDUC + MARST | 0 | STATEFIP, data=df, weights=df$PERWT)

stargazer(r1, r2, type="text", keep="TREATED")

# Create groups for the plot: states that expanded in 2014 versus
# states that were still untreated in 2019 (never adopted or expanded later)

df$EXPANDED_2014 <- df$first_treated_year %in% 2014
df$UNTREATED_2019 <- is.na(df$first_treated_year) | df$first_treated_year>2019

# Create a DiD analysis plot showing the weighted and uninsured rate over time
# for the two groups
plot_df <- df %>%
  filter(EXPANDED_2014 | UNTREATED_2019) %>%
  group_by(EXPANDED_2014, YEAR) %>%
  summarize(mean_uninsured=weighted.mean(UNINSURED, PERWT))

trend_plot <- ggplot(data=plot_df) +
  geom_line(aes(x=YEAR, y=mean_uninsured, color=EXPANDED_2014)) +
  geom_vline(xintercept=2013.5, linetype="dashed") +
  scale_x_continuous(breaks=2008:2019) +
  scale_y_continuous(labels=scales::percent) +
  scale_color_discrete(name=NULL, labels=c("Untreated through 2019", "Expanded in 2014")) +
  labs(x="Year", y="Uninsured rate (weighted)",
       title="Uninsured rate among low-income adults, 2008-2019")

# Show the plot
trend_plot

# Save the plot to the output folder so it can be committed to GitHub
dir.create(here("output"), showWarnings=FALSE)
ggsave(here("output", "trend_plot.png"), plot=trend_plot, width=8, height=5, dpi=300)

# Event study sample: 2014 expansion states versus states untreated through 2019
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

# Run the event study regression: the gap between expansion and comparison
# states in each year, relative to 2013
es <- felm(UNINSURED ~ EXP_2008 + EXP_2009 + EXP_2010 + EXP_2011 + EXP_2012 +
             EXP_2014 + EXP_2015 + EXP_2016 + EXP_2017 + EXP_2018 + EXP_2019 |
             STATEFIP + YEAR | 0 | STATEFIP, data=es_df, weights=es_df$PERWT)

stargazer(es, type="text")

# Pull the coefficients and standard errors out of the event study model
# (multiplied by 100 so the plot is in percentage points)
es_coef <- summary(es)$coefficients
es_plot_df <- data.frame(YEAR=c(2008:2012,2014:2019),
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
  labs(x="Year", y="Change in uninsured rate vs. 2013 (percentage points)",
       title="Event study: effect of 2014 Medicaid expansion")

es_plot

# Save the plot to the output folder
ggsave(here("output", "event_study.png"), plot=es_plot, width=8, height=5, dpi=300)

# Parents vs. adults without children (secondary hypothesis)

#Check the size and uninsured rate of each group
df %>% 
  group_by(PARENT) %>% 
  summarize(n=n(), mean_uninsured=weighted.mean(UNINSURED, PERWT))

# Split the sample
df_parent <- df %>% filter(PARENT==1)
df_nokids <- df %>% filter(PARENT==0) 

# Baseline DiD model on each group
pa1 <- felm(UNINSURED ~ TREATED | STATEFIP + YEAR | 0 | STATEFIP, data=df_parent, weights=df_parent$PERWT)
pa2 <- felm(UNINSURED ~ TREATED | STATEFIP + YEAR | 0 | STATEFIP, data=df_nokids, weights=df_nokids$PERWT)

stargazer(r1, pa1, pa2, type="text", keep="TREATED",
          column.labels=c("All", "Parents", "No kids"))

# Formal test of the parents vs. no-kids gap
# Give each group its own state and year fixed effects, so this matches
# the two separate regressions above
df$STATE_PARENT <- df$STATEFIP*10 + df$PARENT
df$YEAR_PARENT <- df$YEAR*10 + df$PARENT

# 1 only for parents in a state that has expanded Medicaid
df$TREATED_PARENT <- df$TREATED*df$PARENT

pa3 <- felm(UNINSURED ~ TREATED + TREATED_PARENT | STATE_PARENT + YEAR_PARENT | 0 | STATEFIP, data=df, weights=df$PERWT)

stargazer(pa3, type="text")

# Collect the main results into a small table for 06_results.R
# (pulls the estimate, clustered standard error, and sample size from a model)
get_row <- function(model, label, term="TREATED") {
  ct <- summary(model)$coefficients
  data.frame(spec=label, estimate=ct[term, 1], se=ct[term, 2], n=model$N)
}

results_02 <- rbind(get_row(r1, "Baseline"),
                    get_row(r2, "With controls"),
                    get_row(pa1, "Parents"),
                    get_row(pa2, "No kids"))
results_02

dir.create(here("data", "processed"), showWarnings=FALSE)
saveRDS(results_02, here("data", "processed", "results_02.rds"))