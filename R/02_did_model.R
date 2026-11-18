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
