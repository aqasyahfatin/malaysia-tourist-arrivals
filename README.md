# Predicting & Exploring Foreign Tourist Arrivals to Malaysia using Machine Learning

First-year group project (Data Science), built with the **OSEMN** framework.
Data: *Monthly Foreign Tourist Arrivals by Nationality & Sex* (data.gov.my, Immigration Department of Malaysia), Jan 2020 – Oct 2024.

## OSEMN pipeline

| Step | File | Language | Output |
|---|---|---|---|
| **O**btain + **S**crub | `scripts/01_obtain_scrub.R` | R | `data/processed/cleaned_arrivals.csv` |
| **E**xplore | `scripts/02_explore.R` | R | `figures/*.png` |
| **M**odel + i**N**terpret | `notebooks/03_model_forecast.ipynb` | Python | `data/predictions/*.csv` |
| Dashboard (iNterpret) | `dashboard/app.R` | R / Shiny | interactive app |

Data flows one way: `data/raw` → `data/processed` → `data/predictions` → dashboard.

## What each part does
- **Scrub:** dates → ordered `month_year`, drops `ALL` (totals) and `XXX` (stateless) rows, checks missing / duplicate / negative values → 12,934 rows × 5 columns (58 months × 223 countries).
- **Explore:** summary stats, standard deviation, correlations (male/female/total ≈ 0.99), arrivals trend, box plot, top-10 countries, stacked bar by year, top-50 countries per year.
- **Model (2022–2024 data):**
  - Total arrivals, 24-month forecast: XGBoost (R² 0.77) and Random Forest (R² 0.75), tuned with RandomizedSearchCV.
  - Top-10 countries (SGP, IDN, THA, CHN, BRN, IND, PHL, BGD, KOR, VNM): one Random Forest each, forecast 2025–2027.
  - Dominant gender: LightGBM classifier (accuracy 0.98).
- **Dashboard:** forecasts, country views, model accuracy, feature importance, gender trends.

## How to run (from the repo root)
```bash
# 1. Put the downloaded CSV at data/raw/arrivals.csv  (see data/raw/README.md)

# 2. R: install packages once
Rscript -e 'install.packages(c("ggplot2","dplyr","scales","shiny","shinydashboard","plotly","lubridate","tidyr","readr","DT"))'
Rscript scripts/01_obtain_scrub.R
Rscript scripts/02_explore.R

# 3. Python: model + forecasts
pip install -r requirements.txt
jupyter notebook notebooks/03_model_forecast.ipynb      # Restart & Run All

# 4. Dashboard
Rscript -e 'shiny::runApp("dashboard")'
```

## Known limitations (be upfront about these in the report/viewers)
- Only 36 monthly points (2022–2024) are used for modelling, and the train/test split of the total-arrivals models is random, not time-ordered.
- Country models are scored on the last 20 % of data they were also trained on, so their R² is optimistic.
- Tree models cannot extrapolate beyond the training range, so forecasts tend to flatten; the "fan bands" use the spread of the forecast, not a true prediction interval.
- Dominant-gender forecast = (linear trend of total arrivals) × (historical male ratio), so it predicts the same gender every month.

## Team
Add member names / GitHub handles and who built which part.
