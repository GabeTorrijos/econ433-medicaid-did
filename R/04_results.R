# Clear the workspace
rm(list=ls())

# Load packages
library(dplyr)
library(ggplot2)
library(here)

# Load the results saved by 02_did_model.R and 03_robustness.R
results_02 <- readRDS(here("data", "processed", "results_02.rds"))
results_03 <- readRDS(here("data", "processed", "results_03.rds"))
results_05 <- readRDS(here("data", "processed", "results_05.rds"))

# Stack them into one table, in the order we want to show them
results <- rbind(results_02, results_03, results_05)
spec_order <- c("Baseline", "With controls", "Ages 26-64", "Drop early expanders",
                "Fractional-year timing", "Never-adopter controls", "2014 expanders only",
                "State linear trends", "Parents", "No kids",
                "Placebo (above 400% of poverty)", "Triple difference")
results$spec <- factor(results$spec, levels=spec_order)
results <- results %>%
  arrange(spec)

# Check that all eleven rows matched the order list (no NA labels)
nrow(results)
results$spec

# Convert to percentage points and build 95% confidence intervals
results$estimate_pp <- 100*results$estimate
results$se_pp <- 100*results$se
results$lower <- results$estimate_pp - 1.96*results$se_pp
results$upper <- results$estimate_pp + 1.96*results$se_pp

# Build a clean version of the table for sharing
results_table <- data.frame(Specification=results$spec,
                            Estimate=round(results$estimate_pp, 1),
                            SE=round(results$se_pp, 1),
                            CI_lower=round(results$lower, 1),
                            CI_upper=round(results$upper, 1),
                            N=results$n)
results_table

# Save the table to the output folder (GitHub shows both files as tables)
dir.create(here("output"), showWarnings=FALSE)
write.csv(results_table, here("output", "results_table.csv"), row.names=FALSE)
writeLines(c("# Main results",
             "",
             "Effect of Medicaid expansion on the probability of being uninsured, in percentage points.",
             "Standard errors are clustered by state; CI is a 95% confidence interval.",
             "The triple difference compares adults at or below 138% of poverty with adults above 400%, so its N includes both groups.",
             "",
             knitr::kable(results_table, format="markdown", format.args=list(big.mark=","))),
           here("output", "results_table.md"))

# Create a coefficient plot: one dot and 95% confidence interval per specification
coef_plot <- ggplot(data=results) +
  geom_hline(yintercept=0) +
  geom_pointrange(aes(x=spec, y=estimate_pp, ymin=lower, ymax=upper)) +
  coord_flip() +
  scale_x_discrete(limits=rev(levels(results$spec))) +
  labs(x=NULL, y="Change in uninsured rate (percentage points)",
       title="Effect of Medicaid expansion on the uninsured rate")

# Show the plot
coef_plot

# Save the plot to the output folder
ggsave(here("output", "coef_plot.png"), plot=coef_plot, width=9, height=5, dpi=300)

# For Dr. Kung: States expanded in different years. Is our two-way fixed effects model enough, 
# or would you like us to use a newer estimator? 