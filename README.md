# Predicting & Exploring Foreign Tourist Arrivals to Malaysia Using Machine Learning
### WIE2003 Introduction to Data Science Group Assignment UM

> An OSEMN data-science project that explores monthly foreign tourist arrivals to Malaysia and forecasts them with XGBoost, Random Forest and LightGBM. Results are shown in an interactive Shiny dashboard.

## Motivation
Tourism planners need to anticipate how many visitors will arrive, and from where, to plan staffing, capacity and marketing. This project asks:
1. How have arrivals changed since 2020, and which countries send the most visitors?
2. What could total arrivals look like over the next 24 months?
3. How might arrivals from the top 10 source countries develop in 2025–2027?
4. Which gender is predicted to dominate arrivals?

## Data
- **Source:** *Monthly Foreign Tourist Arrivals by Nationality & Sex*, Immigration Department of Malaysia, via [data.gov.my](https://data.gov.my).
- **Coverage:** Jan 2020 – Oct 2024. After cleaning: **12,934 rows** (58 months × 223 countries).
- **Used for modelling:** Jan 2022 – Oct 2024 (**34 monthly points**).
- The raw file is not redistributed in this repo. Download it as described in [`data/raw/README.md`](data/raw/README.md).

## Pipeline (OSEMN)

| Step | File | Language | Output |
|---|---|---|---|
| **O**btain + **S**crub | `scripts/01_obtain_scrub.R` | R | `data/processed/cleaned_arrivals.csv` |
| **E**xplore | `scripts/02_explore.R` | R | `figures/*.png` |
| **M**odel + i**N**terpret | `notebooks/03_model_forecast.ipynb` | Python | `data/predictions/*.csv` |
| Dashboard | `dashboard/app.R` | R / Shiny | interactive app |
| README tables | `scripts/04_readme_tables.py` | Python | Markdown table printed to the terminal |

Data flows one way: `data/raw` → `data/processed` → `data/predictions` → dashboard.

- **Scrub:** builds an ordered `month_year`, removes `ALL` (totals) and `XXX` (stateless) rows, and checks missing, duplicate and negative values.
- **Explore:** summary statistics, standard deviation, correlations (male, female and total arrivals are highly correlated, r ≈ 0.99), arrival trend, box plot, top-10 countries, stacked bar by year, top-50 countries per year.
- **Model:** three groups of models, listed below.
- **Dashboard:** total forecast, country forecasts, model accuracy, feature importance and gender trends.

## Models and results

| Task | Model | Forecast period | Metric | Result |
|---|---|---|---|---|
| Total monthly arrivals | XGBoost Regressor | Nov 2024 – Oct 2026 (24 months) | R² (test set) | 0.77 |
| Total monthly arrivals | Random Forest Regressor | Nov 2024 – Oct 2026 (24 months) | R² (test set) | 0.75 |
| Arrivals per top-10 country | Random Forest (one model per country) | Jan 2025 – Dec 2027 (36 months) | R² per country | see table below |
| Dominant gender (Male / Female) | LightGBM Classifier | Jan 2025 – Dec 2027 | Accuracy / F1 | 0.98 / 0.99 |

XGBoost and Random Forest perform similarly. XGBoost is slightly higher, but the test set is only about 7 months, so this difference should not be over-interpreted.

### Top 10 source countries: predicted arrivals, Jan 2025 – Dec 2027

> Generate this table with `python scripts/04_readme_tables.py` and paste it here.

| Rank | Country | Code | Predicted arrivals (Jan 2025 - Dec 2027) | R² (Random Forest) |
| :---: | :--- | :---: | ---: | :---: |
| 1 | Singapore | `SGP` | 63,066,573 | 0.76 |
| 2 | Indonesia | `IDN` | 13,660,377 | 0.88 |
| 3 | China | `CHN` | 11,852,409 | 0.88 |
| 4 | Thailand | `THA` | 6,796,998 | 0.58 |
| 5 | India | `IND` | 5,121,129 | 0.77 |
| 6 | Brunei | `BRN` | 4,937,508 | 0.77 |
| 7 | Philippines | `PHL` | 1,999,998 | 0.76 |
| 8 | South Korea | `KOR` | 1,782,933 | 0.80 |
| 9 | Australia | `AUS` | 1,456,002 | 0.87 |
| 10 | Bangladesh | `BGD` | 1,127,256 | 0.76 |

## How to run (from the repo root)
```bash
# 1. Download the dataset and save it as data/raw/arrivals.csv  (see data/raw/README.md)

# 2. R: install packages once, then run the first two steps
Rscript -e 'install.packages(c("ggplot2","dplyr","scales","shiny","shinydashboard","plotly","lubridate","tidyr","readr","DT"))'
Rscript scripts/01_obtain_scrub.R
Rscript scripts/02_explore.R

# 3. Python: models and forecasts
pip install -r requirements.txt
jupyter notebook notebooks/03_model_forecast.ipynb      # Restart & Run All

# 4. Dashboard
Rscript -e 'shiny::runApp("dashboard")'
```

## Limitations
- Only **34 monthly data points** are used for modelling, and the total-arrivals models use a random (not time-ordered) train/test split.
- Country models are scored on the last 20 % of data that they were also trained on, so their R² is optimistic.
- Tree-based models cannot extrapolate beyond the range of the training data, so forecasts tend to flatten. The shaded "fan bands" use the spread of the forecast, not a true prediction interval.
- The gender classifier predicts a label that is defined by comparing its own two inputs (male vs female arrivals), so its high accuracy is expected and shows little. The gender forecast (linear trend of total arrivals × historical male ratio) therefore predicts the same gender every month.
- The dashboard's country list is limited to the top 10 countries by arrivals in 2022–2024.

## Repo structure
```
├── data/raw/            raw CSV (download yourself)
├── data/processed/      cleaned_arrivals.csv
├── data/predictions/    model outputs used by the dashboard
├── scripts/             R scripts (Obtain, Scrub, Explore) + README table helper
├── notebooks/           Python notebook (Model, iNterpret)
├── dashboard/           Shiny app
├── figures/             plots from the Explore step
└── docs/                presentation slides and report
```
