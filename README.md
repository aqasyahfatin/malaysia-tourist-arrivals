# Predicting & Exploring Foreign Tourist Arrivals to Malaysia Using Machine Learning
### WIE2003 Introduction to Data Science Group Assignment UM

> An end-to-end time-series forecasting, demographic segmentation, and interactive dashboard solution that predicts monthly foreign tourist arrivals to Malaysia (2025–2027) using **XGBoost**, **Random Forest**, and **LightGBM** on official MyIMMs immigration data.

## Key Performance Results & Executive Benchmarks

Accurate tourist volume forecasting is critical for governmental bodies (Tourism Malaysia) and hospitality enterprises to optimize resource allocation, staffing, and international marketing campaigns. This pipeline evaluates supervised machine learning models against historical immigration arrival baselines across overall national demand and the top 10 source markets.

### Headline Model Metrics Summary

| Model Architecture | Task / Target | Key Evaluation Metric | Performance | Key Strategic Insight |
| :--- | :--- | :---: | :---: | :--- |
| **XGBoost Regressor (Selected)** | **Total Monthly Arrivals (24-Mo)** | **R² Score** | **0.7700** | **Outperforms Random Forest** in capturing non-linear post-pandemic recovery trends |
| Random Forest Regressor | Total Monthly Arrivals (24-Mo) | R² Score | 0.7500 | Strong ensemble baseline; slightly higher residual variance |
| **LightGBM Classifier** | **Dominant Gender Classification** | **Macro F1 Score** | **0.9860** | **98.0% Accuracy** detecting demographic shifts (steady rise in female travel) |
| Random Forest (Vietnam) | Single-Country Top Market | R² Score | **0.8960** | Highest single-country predictive stability due to consistent travel growth |

### Top 10 Source Market Forecasts (2025–2027 Horizon)

| Rank | Source Country | ISO Code | Predicted Arrivals (2025–2027) | Strategic Focus Area |
| :---: | :--- | :---: | :---: | :--- |
| **1** | **Singapore** | `SGP` | **58,287,753** | High-frequency cross-border overland entry; targeted weekend promotions |
| **2** | **Indonesia** | `IDN` | **12,891,525** | Medical tourism & regional business travel expansion |
| **3** | **China** | `CHN` | **12,513,021** | Long-haul flight capacity recovery & visa-free travel campaigns |
| **4** | **Thailand** | `THA` | **6,998,700** | Border tourism & cross-border rail connections |
| **5** | **Brunei** | `BRN` | **4,614,459** | East Malaysia (Sarawak/Sabah) regional shopping & leisure trips |
| **6** | **India** | `IND` | **4,531,407** | MICE (Meetings, Incentives, Conferences) & wedding tourism |
| **7** | **Philippines** | `PHL` | **1,865,058** | Regional air travel & leisure connection expansion |
| **8** | **South Korea** | `KOR` | **1,754,208** | Winter escape golf & eco-tourism campaigns |
| **9** | **Australia** | `AUS` | **1,212,171** | High-growth ASEAN emerging tourism segment |
| **10** | **Bangladesh** | `BGD` | **1,072,479** | Labor mobility & visiting friends/relatives (VFR) segment |

## Business Problem & Domain Context

Tourism is a pillar of Malaysia's national economy, but industry planners face severe operational challenges due to:
1. **Inaccurate Peak/Low Forecasting**: Flawed volume predictions lead to hotel overbooking or understaffing during holiday spikes.
2. **Underutilized Demographic Insights**: Failure to track shifting gender and nationality demographics hampers personalized promotional strategies.
3. **Unoptimized Resource Allocation**: Municipalities and state boards lack granular country-level forecasts to direct international marketing budgets effectively.

---

## Datasets & Data Governance

Due to repository file size limits, raw and intermediate processed datasets are excluded (`.gitignore`) and cited below.

* **Primary Data Source**: Official *Monthly Arrivals by Nationality and Sex* dataset published by the **Immigration Department of Malaysia (MyIMMs)** via [data.gov.my](https://data.gov.my).
* **Temporal Scope**: January 2020 – October 2024 (Model training window: 2022–2024 post-opening data; Forecasting horizon: 2025–2027).
* **Granularity**: Country-level monthly arrival counts segmented by male and female travelers.

---

## Technical Pipeline & OSEMN Architecture

The project follows the **OSEMN** (Obtain, Scrub, Explore, Model, iNterpret) data science framework combining **R** and **Python**:

[MyIMMs Raw Data] ➔ [R Scrubbing: 01_obtain_scrub.R] ➔ [R EDA: 02_explore.R] ➔ [Python ML Engine: 03_model_forecast.ipynb] ➔ [Interactive R Shiny Dashboard]
1. **Scrubbing & Normalization**: Resolved missing ISO country codes, removed duplicate records, and structured monthly timestamps.
2. **Feature Engineering**:
   * **Cyclical Time Encoding**: Transformed `month` into sine and cosine vectors (`sin_month`, `cos_month`) to preserve calendar periodicity.
   * **Trend Signals**: Added sequential `month_index`, `year`, and `quarter` features.
3. **Modeling Engine**:
   * **Time-Series Regression**: Hyperparameter-tuned **XGBoost** and **Random Forest** models using `RandomizedSearchCV` for total arrival demand.
   * **Country-Specific Models**: Individual Random Forest regressors fitted for each of the top 10 source markets.
   * **Demographic Classifier**: **LightGBM Classifier** predicting dominant gender ratios per country-month pair.

---

## Failure Analysis

To demonstrate engineering transparency and model interpretability, we highlight key failure modes and limitations:

* **Tree Model Extrapolation Ceiling**: Decision tree ensembles (Random Forest, XGBoost) cannot predict values outside the bounds of their historical training data. Consequently, long-term 36-month forecasts tend to flatten into cyclical historical peaks rather than projecting unconstrained exponential growth.
* **Volatility Noise in High-Volume Short-Haul Markets**: Highly volatile cross-border markets (e.g., Singapore and Thailand) exhibited higher residual variance and lower $R^2$ scores compared to steady, long-haul growth markets like Vietnam ($R^2 = 0.896$).
* **Omission of Macro/Exogenous Variables**: The pipeline relies purely on autoregressive and temporal features. External shocks—such as exchange rate fluctuations, jet fuel price hikes, political shifts, or global pandemic restrictions—are not explicitly modeled.

## Project Structure & Quick Start

### Repository Directory Structure
├── scripts/ │   ├── 01_obtain_scrub.R         # R data cleaning & structural alignment │   └── 02_explore.R              # R EDA summary & plot generation ├── notebooks/ │   └── 03_model_forecast.ipynb   # Python XGBoost, Random Forest & LightGBM pipeline ├── dashboard/ │   └── app.R                     # Interactive R Shiny dashboard UI & server ├── figures/                      # High-resolution exported visuals ├── requirements.txt              # Python library dependencies └── README.md                     # Project documentation
### Reproducibility Steps
```bash
# 1. Clone repository
git clone <your-repository-url>
cd malaysia-tourist-arrivals-ml

# 2. Setup Python environment
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt

# 3. Execute model training & forecast export
jupyter nbconvert --to notebook --execute notebooks/03_model_forecast.ipynb

# 4. Launch R Shiny Dashboard (via R console)
Rscript -e "shiny::runApp('dashboard/app.R')"
Interactive R Shiny DashboardThe project includes a production-ready R Shiny Dashboard allowing non-technical stakeholders (Tourism boards, hotel operators) to:Filter 36-month forecasted arrival volumes by specific target countries.Inspect model evaluation metrics ($R^2$, RMSE, MAE) dynamically.Analyze gender distribution trends and download predicted CSV data tables.
