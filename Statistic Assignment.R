# =================== Package Installation ===================
# (Uncomment and run if packages are not yet installed)
# install.packages("forecast")
# install.packages("tseries")
# install.packages("ggplot2")
# install.packages("rugarch")
# install.packages("zoo")
# install.packages("scales")
# install.packages("dplyr")
# install.packages("lubridate")

# ========= Load Required Libraries =========
library(forecast)
library(tseries)
library(ggplot2)
library(rugarch)
library(zoo)
library(scales)
library(dplyr)
library(lubridate)

# Load the dataset
google <- read.csv("output.csv")

# View the first few rows of the data to understand the structure
head(google)

# ============== EDA ==============
# Plot the close price over time
ggplot(google, aes(x = 1:nrow(google), y = Close)) +
  geom_line(color = "darkgreen", linewidth = 1) +
  labs(title = "Google Close Price Over Time", x = "Time (Index)", y = "Close Price") +
  theme_minimal()

# ============== Seasonal Decomposition (to check for seasonality) ==============

# Convert 'Close' prices to a time series object
google_ts <- ts(google$Close, frequency = 252)  # 252 trading days per year

# Decompose the time series
decomposed <- stl(google_ts, s.window = "periodic")

# Plot the decomposition
plot(decomposed)

# View seasonal component separately
seasonality_component <- decomposed$time.series[, "seasonal"]
plot(seasonality_component, type = 'l', main = "Seasonality Component", ylab = "Seasonality", xlab = "Time")

# ============== Stationarity Check ==============
# Apply differencing (raw close price)
google$diff_close <- c(NA, diff(google$Close))
# Compute rolling mean
google$roll_mean <- zoo::rollmean(google$diff_close, k = 10, fill = NA, align = "right")

# Prepare data for plotting
diff_data_normal <- na.omit(data.frame(
  Index = 2:nrow(google),
  DiffClose = google$diff_close[2:nrow(google)],
  RollMean = google$roll_mean[2:nrow(google)]
))

# Plot
ggplot(diff_data_normal, aes(x = Index)) +
  geom_line(aes(y = DiffClose), color = "red", size = 1, alpha = 0.7) +
  geom_line(aes(y = RollMean), color = "blue", size = 1) +
  labs(title = "Differenced Close Price Over Time",
       x = "Time (Index)",
       y = "Differenced Close Price") +
  theme_minimal()

# ============== ADF Tests ==============
# ADF Test on original 'Close' price
cat("\n=== ADF Test on Original Data ===\n")
adf_test <- adf.test(google$Close)
print(adf_test)

# ADF Test after normal differencing
cat("\n=== ADF Test AFTER FIRST DIFFERENCING ===\n")
adf_test_diff <- adf.test(na.omit(google$diff_close))
print(adf_test_diff)

# ============ ACF and PACF Plots ============
# ACF Plot
acf(na.omit(google$diff_close), main = 'ACF of Differenced Close Price')

# PACF Plot
pacf(na.omit(google$diff_close), main = 'PACF of Differenced Close Price')

# ===================== SARIMA MODEL =====================
# --- Train-Test Split ---
train_size <- floor(0.8 * nrow(google))
train_data <- google$diff_close[2:train_size]  # Skip first NA
test_data <- google$diff_close[(train_size + 1):nrow(google)]

# Set seasonal parameters (adjust based on your data frequency)
train_data <- ts(train_data, frequency = 7) # Weekly seasonality 

# Fit SARIMA model with auto-detection
sarima_model <- auto.arima(train_data, 
                           seasonal = TRUE,
                           stepwise = FALSE,
                           approximation = FALSE,
                           trace = TRUE)

# Display model summary
cat("\nSARIMA Model Summary:\n")
print(sarima_model)

# Extract components for readability
arma <- sarima_model$arma
cat("\nSARIMA Model Equation: ARIMA(", 
    arma[1], ",", arma[6], ",", arma[2], ")(", 
    arma[3], ",", arma[7], ",", arma[4], ")[", arma[5], "]\n", sep = "")


# ======= MODEL DIAGNOSTICS ========
# --- Residual ACF & PACF Plots ---
par(mfrow = c(2, 1), mar = c(4, 4, 2, 1))

# ACF plot
acf(sarima_model$residuals, 
    main = "SARIMA Residuals ACF", 
    lag.max = 30,
    ylim = c(-0.04, 0.04),
    col = "black", lwd = 1.5)

# PACF plot
pacf(sarima_model$residuals, 
     main = "SARIMA Residuals PACF",
     lag.max = 30,
     ylim = c(-0.04, 0.04),
     col = "black", lwd = 1.5)

par(mfrow = c(1, 1))


# --- Diagnostic Checks ---
par(mar = c(4, 4, 2, 2)) 
tsdisplay(residuals(sarima_model), main = 'Residuals of SARIMA Model')
checkresiduals(sarima_model)

cat("\n=== RESIDUAL ANALYSIS ===\n")
cat("Mean of residuals:", mean(sarima_model$residuals, na.rm = TRUE), "\n")
cat("Standard Deviation:", sd(sarima_model$residuals, na.rm = TRUE), "\n")

# --- Statistical Tests ---
# Shapiro-Wilk Test for normality
shapiro_test <- shapiro.test(sarima_model$residuals)
cat("\nShapiro-Wilk Test:\nW =", shapiro_test$statistic, "p-value =", shapiro_test$p.value, "\n")

# Ljung-Box Test for autocorrelation
lb_test <- Box.test(sarima_model$residuals, lag = 20, type = "Ljung-Box")
print(lb_test)

# ============= FORECASTING & EVALUATION ============
# --- Generate Forecast ---
sarima_forecast <- forecast(sarima_model, h = length(test_data))
forecast_diff <- sarima_forecast$mean

# Convert forecast to original scale
last_train_price <- google$Close[train_size]
sarima_forecast_original <- cumsum(c(last_train_price, forecast_diff))[-1]

# --- Accuracy Metrics ---
actual_values <- google$Close[(train_size + 1):nrow(google)]
test_rmse <- sqrt(mean((sarima_forecast_original - actual_values)^2))
test_mape <- mean(abs((sarima_forecast_original - actual_values) / actual_values)) * 100
test_mae <- mean(abs(test_data - sarima_forecast_original))

cat("\n================ Forecast Accuracy =================\n")
cat("Test RMSE:", test_rmse, "\n")
cat("Test MAPE:", test_mape, "%\n")
cat("Test MAE:", test_mae, "%\n")

# ========== VISUALIZATION ==========
# --- Plot Forecast vs Actual ---
google$Date <- as.Date(google$Date)
google$Date <- as.Date(google$Date, format = "%d/%m/%Y")

# Check the results
summary(google$Date)
head(google$Date)

plot(google$Date, google$Close, type = "l", 
     main = "SARIMA Forecast vs Actual",
     xlab = "Date", ylab = "Price", col = "black")

lines(google$Date[(train_size + 1):nrow(google)], 
      sarima_forecast_original, col = "red", lwd = 2)

abline(v = google$Date[train_size], col = "blue", lty = 2)

legend("topleft", 
       legend = c("Actual", "SARIMA Forecast", "Train/Test Split"),
       col = c("black", "red", "blue"), 
       lty = c(1, 1, 2), lwd = c(1, 2, 1))



# ===================== GARCH MODEL FITTING =====================
# --- Compute Log Returns (for GARCH modeling) ---
google$log_return <- c(NA, diff(log(google$Close)))
returns <- na.omit(google$log_return)

# Create GARCH(1,1) Model specification
garch_spec <- ugarchspec(
  variance.model = list(model = "sGARCH", garchOrder = c(1, 1)),
  mean.model = list(armaOrder = c(0, 0), include.mean = TRUE),
  distribution.model = "norm"  # Use "std" if fat tails are suspected
)

# --- Fit GARCH(1,1) model ---
garch_fit <- ugarchfit(spec = garch_spec, data = returns)

cat("\n================= GARCH Model Summary =================\n")
print(garch_fit)
summary(garch_fit)
# ============ MODEL DIAGNOSTICS ============
# --- Residual Diagnostic Plots ---
# Plot residuals
par(mfrow = c(3, 1), mar = c(4, 4, 2, 1))
tsdisplay(residuals(garch_fit), main = 'Residuals of GARCH Model')

# Extract standardized residuals from the GARCH model
residuals_garch <- residuals(garch_fit, standardize = TRUE)
residuals_garch <- na.omit(residuals_garch) 
length(residuals_garch)

# Plot the ACF of the standardized residuals
acf(residuals_garch, main = "ACF of GARCH Model Residuals")

# ACF of squared residuals
acf(residuals_garch^2, main = "ACF of Squared GARCH Model Residuals")

cat("\n=== RESIDUAL ANALYSIS ===\n")
cat("Mean of residuals:", mean(residuals_garch, na.rm = TRUE), "\n")
cat("Standard Deviation:", sd(residuals_garch, na.rm = TRUE), "\n")

# --- Statistical Tests ---
# Shapiro-Wilk Test for normality
shapiro_test <- shapiro.test(residuals_garch)
cat("\nShapiro-Wilk Test:\nW =", shapiro_test$statistic, "p-value =", shapiro_test$p.value, "\n")

# Ljung-Box test on residuals
box_test <- Box.test(residuals(garch_fit), lag = 10, type = 'Ljung-Box')
print(box_test)

# ============== Forecast ==================
# --- Forecast Log Returns for Test Period ---
garch_forecast <- ugarchforecast(garch_fit, n.ahead = length(test_data))  # Forecasting for test data length

# Extract forecasted log returns
garch_forecast_log_return <- as.numeric(fitted(garch_forecast))

# Convert forecasted log returns to original scale using cumsum and exp to unlog
last_train_price <- google$Close[train_size]
garch_forecast_prices <- cumsum(c(last_train_price, exp(garch_forecast_log_return)))[-1]

# --- Plot Forecasted Prices vs Actual Prices ---
google$Date <- as.Date(google$Date, format = "%d/%m/%Y")

plot(google$Date, google$Close, type = "l", 
     main = "GARCH Forecast vs Actual",
     xlab = "Date", ylab = "Price", col = "black")

lines(google$Date[(train_size + 1):nrow(google)], 
      garch_forecast_prices, col = "red", lwd = 2)

abline(v = google$Date[train_size], col = "blue", lty = 2)

legend("topleft", 
       legend = c("Actual", "GARCH Forecast", "Train/Test Split"),
       col = c("black", "red", "blue"), 
       lty = c(1, 1, 2), lwd = c(1, 2, 1))

# ===== FORECAST ERROR METRICS =====
# Forecast errors
garch_forecast_error <- test_data - garch_forecast_prices  # Forecast errors

# --- Accuracy Metrics ---
garch_rmse <- sqrt(mean(garch_forecast_error^2))
garch_mae <- mean(abs(garch_forecast_error))
garch_mape <- mean(abs((garch_forecast_prices - actual_values) / actual_values)) * 100

cat("\n================ GARCH Forecast Accuracy ================\n")
cat("RMSE:", garch_rmse, "\n")
cat("MAE :", garch_mae, "\n")
cat("MAPE:", garch_mape, "%\n")


# ====================== MODEL COMPARISON ======================
cat("\n=================== MODEL COMPARISON ===================\n")
comparison_df <- data.frame(
  Model = c("SARIMA", "GARCH"),
  RMSE = c(test_rmse, garch_rmse),
  MAE  = c(test_mae, garch_mae),  
  MAPE = c(test_mape, garch_mape)
)

print(comparison_df)

# Recommend the better model based on RMSE
best_model <- ifelse(test_rmse < garch_rmse, "SARIMA", "GARCH")
cat("\nRecommended Forecasting Model Based on Lower RMSE:", best_model, "\n")

# ====================== FORECAST NEXT 30 / 60 DAYS *BestModel: SARIMA ======================
# Forecast next 30 and 60 days with SARIMA
sarima_forecast_30 <- forecast(sarima_model, h = 30)
sarima_forecast_60 <- forecast(sarima_model, h = 60)

# Convert differenced forecast back to original scale
last_price <- tail(google$Close, 1)
sarima_30_original <- cumsum(c(last_price, sarima_forecast_30$mean))[-1]
sarima_60_original <- cumsum(c(last_price, sarima_forecast_60$mean))[-1]

# Create dates for plotting
future_dates_30 <- seq(from = max(google$Date) + 1, by = "days", length.out = 30)
future_dates_60 <- seq(from = max(google$Date) + 1, by = "days", length.out = 60)

# Plot SARIMA next 30 days
plot(future_dates_30, sarima_30_original, type = "l", col = "blue", lwd = 2,
     main = "SARIMA Forecast for Next 30 Days", xlab = "Date", ylab = "Price")

# Plot SARIMA next 60 days
plot(future_dates_60, sarima_60_original, type = "l", col = "blue", lwd = 2,
     main = "SARIMA Forecast for Next 60 Days", xlab = "Date", ylab = "Price")

