# Infectious Disease Surveillance & Outbreak Trend Analysis

This repository contains a specialized R analysis pipeline designed to automate the surveillance of infectious disease trends at the district level. The script processes longitudinal health data to provide actionable insights for public health monitoring and early warning systems.

## Key Functionalities

* **Automated Data Processing**: Efficiently handles weekly case counts and prepares datasets for time-series analysis.
* **Trend Smoothing**: Applies a 4-week rolling average to raw case data, filtering out transient noise to reveal underlying epidemiological trends.
* **Outbreak Signal Detection**: Implements a standard threshold-based algorithm (Mean + 2 Standard Deviations) to automatically flag weeks that deviate from historical norms, serving as an early outbreak alert.
* **Trend Decomposition**: Utilizes STL decomposition to isolate seasonal patterns, long-term trends, and remainder components, aiding in the understanding of disease seasonality.

## Professional Context

This pipeline reflects my work as a Clinical Lead and Research Informatics Officer, where I bridge the gap between clinical data management and community health outcomes. By maintaining robust, reproducible code, I aim to enhance the reliability of disease surveillance and inform timely public health interventions.

## Getting Started

To run this analysis, ensure you have R installed along with the following packages:
```r
install.packages(c("tidyverse", "lubridate", "zoo", "forecast", "ggplot2"))
