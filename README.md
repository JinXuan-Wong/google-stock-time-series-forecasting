# Google Stock Price Time Series Forecasting

A statistics and time series analysis project that models and forecasts Google stock prices from 2020 to 2025 using R. The project compares SARIMA and GARCH models for price forecasting and volatility analysis, supported by data preprocessing, diagnostics, and forecast evaluation.

## Project Overview

This project analyzes the daily stock prices of Alphabet Inc. (GOOGL) over the 2020–2025 period. The main goal is to identify suitable time series models for forecasting future stock prices and understanding volatility behavior.

The workflow includes:
- Data preprocessing
- Exploratory data analysis
- Stationarity testing
- Time series model identification
- SARIMA modeling
- GARCH modeling
- Residual diagnostics
- Model comparison
- Forecast generation

## Objectives

- Analyze historical trends and patterns in Google stock prices from 2020 to 2025
- Prepare and clean stock price data for modeling
- Test stationarity and transform the series where necessary
- Fit and compare SARIMA and GARCH models
- Forecast future closing prices
- Evaluate forecasting performance using error metrics

## Dataset

The dataset contains Google stock price data from 2020 to 2025.

### Key variables
- Date
- Open
- High
- Low
- Close
- Adj Close
- Volume

The `Close` price is used as the target variable for modeling and forecasting.

## Data Preprocessing

Preprocessing was first carried out on the raw stock dataset before time series modeling.

### Steps performed
- Converted `Date` to datetime format
- Verified numeric columns and data types
- Checked for missing values
- Checked for duplicates
- Detected outliers using the IQR method
- Removed outliers from the `Volume` column
- Exported the cleaned dataset for modeling

### Result
- Original dataset size: 1,258 rows
- Cleaned dataset size: 1,188 rows

## Exploratory Data Analysis

The time plot of Google closing prices shows:
- a strong long-term upward trend
- early volatility during 2020–2022
- later stabilization and continued growth

Seasonal decomposition indicates:
- a clear upward trend
- weak seasonal behavior
- remaining irregular fluctuations

## Stationarity Checking

Stationarity was tested using the Augmented Dickey-Fuller (ADF) test.

### ADF results
- Original data: non-stationary
- First differenced series: stationary

This supports the use of differencing before model fitting.

## Models Used

### 1. SARIMA
SARIMA was used to model short-term temporal dependencies in the differenced closing price series.

Final model:
- ARIMA(1,0,1) with no seasonal terms retained in the final fit

Why SARIMA:
- handles non-stationarity through differencing
- captures autocorrelation structure
- suitable for short-term forecasting

### 2. GARCH
GARCH(1,1) was fitted to model time-varying volatility in stock returns.

Why GARCH:
- captures volatility clustering
- suitable for financial return series
- complements SARIMA by modeling conditional variance

## Model Diagnostics

Residual diagnostics were performed for both models.

### SARIMA diagnostics
- residuals fluctuate randomly around zero
- no significant residual autocorrelation
- Ljung-Box test indicates white-noise-like residuals

### GARCH diagnostics
- residuals are centered near zero
- no significant autocorrelation in residuals
- suitable for volatility modeling

## Model Evaluation

The models were compared using:
- RMSE
- MAE
- MAPE

### Results

| Model  | RMSE | MAE | MAPE |
|-------|------|------|------|
| SARIMA | 28.35 | 140.00 | 14.31 |
| GARCH  | 269.29 | 260.35 | 57.22 |

### Conclusion
SARIMA outperformed GARCH for stock price forecasting and was selected as the recommended forecasting model.

## Forecasting

Using the selected SARIMA model, forecasts were generated for:
- next 30 days
- next 60 days

The forecasts show:
- an initial short-term downward movement
- gradual stabilization over time
- limited long-run variation in projected prices

## Project Files

Suggested main files in this repository:

```text
.
├── googl_data_2020_2025.csv
├── google_cleaned_data.csv
├── output.csv
├── Statistic Assignment.R
├── Statistics Data Preprocessing.ipynb
├── Time Series Analysis and Forecasting of Google Stock Price.pdf
├── README.md
└── .gitignore
```
## Tools and Libraries

### R
- forecast
- tseries
- ggplot2
- rugarch
- zoo
- scales
- dplyr
- lubridate

### Python
- pandas
- numpy
- matplotlib
- Jupyter Notebook (for preprocessing)

---

## How to Run

### Step 1: Preprocess the Data

Open and run: Statistics Data Preprocessing.ipynb
This step:
- Cleans and prepares the dataset  
- Handles missing values and outliers  
- Exports the processed dataset as `output.csv`  

---

### Step 2: Run the R Analysis

Open and run: Statistic Assignment.R

This script:
- Performs exploratory data analysis (EDA)  
- Checks stationarity  
- Fits SARIMA and GARCH models  
- Runs diagnostic tests  
- Compares model performance  
- Generates forecasts  

---

## Key Learning Outcomes

- Applied statistical time series analysis to financial data  
- Performed preprocessing and stationarity transformation  
- Compared forecasting and volatility models  
- Interpreted diagnostics and model assumptions  
- Produced practical forecasts with evaluation metrics  

---

## Limitations

- Financial markets are affected by external shocks and macroeconomic events  
- Univariate models do not include exogenous variables  
- Residuals are not perfectly normal (common in financial series)  
- Forecasts may not capture sudden structural breaks  

---

## Future Improvements

- Extend to SARIMAX with external variables  
- Explore EGARCH or other volatility models  
- Compare with machine learning or deep learning approaches  
- Include additional features such as:
  - Trading volume  
  - Market indices  
  - Macroeconomic indicators  

---

## Academic Context

This project was developed for the **BMMS2074 Statistics for Data Science** course.


