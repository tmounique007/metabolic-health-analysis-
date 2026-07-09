# =============================================================================
# Infectious Disease Surveillance & Outbreak Trend Analysis
# Author: Olaoluwa Oluwatosin Arowojolu
# Description: Longitudinal analysis of case counts across districts,
#              trend decomposition, and basic outbreak signal detection
# =============================================================================

# --- 1. Load Required Libraries ----------------------------------------------

library(tidyverse)   # data manipulation and visualisation
library(lubridate)   # date handling
library(zoo)         # rolling averages
library(forecast)    # trend decomposition
library(ggplot2)     # plotting


# --- 2. Simulate Surveillance Dataset ----------------------------------------
# In practice, this section is replaced by loading from CSV/database export
# e.g. data <- read.csv("surveillance_data.csv")

set.seed(42)

dates <- seq(as.Date("2021-01-01"), as.Date("2023-12-31"), by = "week")
districts <- c("Sango Ota", "Abeokuta North", "Ifo", "Obafemi Owode")

surveillance_data <- expand.grid(date = dates, district = districts) %>%
  mutate(
    district = as.character(district),
    # Simulate weekly case counts with seasonal signal + noise
    cases = rpois(n(), lambda = 15 + 10 * sin(2 * pi * as.numeric(format(date, "%j")) / 365)),
    # Simulate a localised outbreak in Sango Ota mid-2022
    cases = ifelse(district == "Sango Ota" &
                     date >= as.Date("2022-06-01") &
                     date <= as.Date("2022-09-30"),
                   cases + rpois(n(), lambda = 45),
                   cases),
    year = year(date),
    week = isoweek(date)
  )


# --- 3. Summarise Case Burden by District and Year ---------------------------

annual_summary <- surveillance_data %>%
  group_by(district, year) %>%
  summarise(
    total_cases   = sum(cases),
    mean_weekly   = round(mean(cases), 1),
    peak_cases    = max(cases),
    .groups = "drop"
  )

print(annual_summary)


# --- 4. Calculate 4-Week Rolling Average (Smoothing) -------------------------

surveillance_data <- surveillance_data %>%
  arrange(district, date) %>%
  group_by(district) %>%
  mutate(rolling_avg = rollmean(cases, k = 4, fill = NA, align = "right")) %>%
  ungroup()


# --- 5. Outbreak Signal Detection (Threshold-Based) --------------------------
# Flag weeks where case count exceeds mean + 2 SD (standard epidemiological rule)

threshold_data <- surveillance_data %>%
  group_by(district) %>%
  mutate(
    mean_cases = mean(cases, na.rm = TRUE),
    sd_cases   = sd(cases, na.rm = TRUE),
    threshold  = mean_cases + 2 * sd_cases,
    alert      = cases > threshold
  ) %>%
  ungroup()

outbreak_alerts <- threshold_data %>%
  filter(alert == TRUE) %>%
  select(date, district, cases, threshold) %>%
  arrange(district, date)

cat("\n--- Outbreak Alerts Detected ---\n")
print(outbreak_alerts)


# --- 6. Trend Decomposition for Sango Ota ------------------------------------
# Decompose into trend, seasonal, and remainder components

sango_ts <- surveillance_data %>%
  filter(district == "Sango Ota") %>%
  arrange(date) %>%
  pull(cases) %>%
  ts(frequency = 52)  # weekly data, 52 weeks per year

decomp <- stl(sango_ts, s.window = "periodic")
plot(decomp, main = "STL Decomposition — Sango Ota Weekly Cases")


# --- 7. Visualisation: Case Trends by District -------------------------------

ggplot(surveillance_data, aes(x = date, y = cases, colour = district)) +
  geom_line(alpha = 0.3, linewidth = 0.4) +
  geom_line(aes(y = rolling_avg), linewidth = 0.9) +
  geom_hline(data = threshold_data %>% distinct(district, threshold),
             aes(yintercept = threshold, colour = district),
             linetype = "dashed", linewidth = 0.5) +
  facet_wrap(~ district, ncol = 2, scales = "free_y") +
  labs(
    title    = "Weekly Infectious Disease Case Counts by District (2021–2023)",
    subtitle = "Solid line = 4-week rolling average | Dashed line = outbreak threshold (mean + 2 SD)",
    x        = "Date",
    y        = "Weekly Case Count",
    colour   = "District"
  ) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom")


# --- 8. Export Flagged Alerts to CSV -----------------------------------------

write.csv(outbreak_alerts, "outbreak_alerts_output.csv", row.names = FALSE)
cat("\nOutbreak alerts saved to: outbreak_alerts_output.csv\n")
