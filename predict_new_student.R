# 1. Load data and convert categorical variables to factors
df <- read.csv("concentration.csv")
df$environment <- factor(df$environment)
df$caffeine <- factor(df$caffeine)

# 2. Fit the Generalized Linear Model (Gaussian family by default)
model <- glm(concentration ~ sleep.hours + caffeine + environment,
             data = df,
             family = gaussian())

# 3. Define the new student's profile
# (6.3 hours sleep, caffeine = 1, nature sounds room = 4)
new_student <- data.frame(
  sleep.hours = 6.3,
  caffeine = factor(1, levels = levels(df$caffeine)),
  environment = factor(4, levels = levels(df$environment))
)

# 4. Predict point estimate and calculate the 95% prediction interval
pred <- predict(model, newdata = new_student, se.fit = TRUE)

sigma_sq <- summary(model)$dispersion          # Residual variance
se_pred  <- sqrt(pred$se.fit^2 + sigma_sq)     # Prediction standard error
t_crit   <- qt(0.975, df = df.residual(model)) # 95% two-tailed t-critical value

result <- data.frame(
  predicted_score = pred$fit,
  lower_95_PI     = pred$fit - t_crit * se_pred,
  upper_95_PI     = pred$fit + t_crit * se_pred
)

print(result)

