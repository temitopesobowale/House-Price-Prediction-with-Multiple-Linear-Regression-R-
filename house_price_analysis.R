# =============================================================
# House Price Analysis: Multiple Linear Regression (Ames Housing)
# =============================================================
# Run from the project root folder. Figures are saved to outputs/figures/
# and the cleaned dataset to data/cleaned_houseprice.csv.

library(tidyverse)

dir.create("outputs/figures", recursive = TRUE, showWarnings = FALSE)

# -------------------------------------------------------------
# PART A: Understand the data
# -------------------------------------------------------------
houseprice <- read_csv("data/train.csv")

head(houseprice, n = 6)
dim(houseprice)                 # Q1: rows and columns
colnames(houseprice)
str(houseprice)
summary(houseprice)

# Q6: missing values, sorted from most to fewest
missing <- colSums(is.na(houseprice))
missing_sorted <- sort(missing[missing > 0], decreasing = TRUE)
missing_sorted

# Q4 / Q5: chosen variables
numvar <- c("GrLivArea", "OverallQual", "GarageCars", "TotalBsmtSF", "YearBuilt")
catvar <- c("Neighborhood", "HouseStyle", "KitchenQual")
selectedvar <- c(numvar, catvar, "SalePrice")

# -------------------------------------------------------------
# PART B: Exploratory data analysis
# -------------------------------------------------------------
mean(houseprice$SalePrice)      # a. average price
median(houseprice$SalePrice)    # a. median price
max(houseprice$SalePrice)       # b. most expensive house
houseprice %>% filter(SalePrice == max(SalePrice)) %>%
  select(Id, SalePrice, GrLivArea, OverallQual, Neighborhood)
mean(houseprice$GrLivArea)      # c. average living area (sq ft)

# Distribution of sale price
p_hist <- ggplot(houseprice, aes(x = SalePrice)) +
  geom_histogram(bins = 40, fill = "steelblue", colour = "white") +
  scale_x_continuous(labels = scales::comma) +
  labs(title = "Distribution of SalePrice", x = "Sale price ($)", y = "Number of houses") +
  theme_minimal()
ggsave("outputs/figures/01_saleprice_histogram.png", p_hist, width = 7, height = 4.5, dpi = 150)

# d. SalePrice vs GrLivArea (SalePrice on the y-axis as the response)
p_area <- ggplot(houseprice, aes(x = GrLivArea, y = SalePrice)) +
  geom_point(alpha = 0.5) +
  geom_smooth(method = "lm", se = FALSE) +
  geom_smooth(method = "loess", colour = "red", se = FALSE) +
  scale_y_continuous(labels = scales::comma) +
  labs(title = "SalePrice vs above-ground living area",
       subtitle = "Blue = straight-line fit, red = smooth trend",
       x = "GrLivArea (sq ft)", y = "Sale price ($)") +
  theme_minimal()
ggsave("outputs/figures/02_saleprice_vs_grlivarea.png", p_area, width = 7, height = 4.5, dpi = 150)

# e. SalePrice vs OverallQual (quality is 1-10, so a boxplot per level is clearer)
p_qual <- ggplot(houseprice, aes(x = factor(OverallQual), y = SalePrice)) +
  geom_boxplot(fill = "lightblue") +
  scale_y_continuous(labels = scales::comma) +
  labs(title = "SalePrice by overall quality rating",
       x = "OverallQual (1 = very poor, 10 = very excellent)", y = "Sale price ($)") +
  theme_minimal()
ggsave("outputs/figures/03_saleprice_vs_overallqual.png", p_qual, width = 7, height = 4.5, dpi = 150)

# f. SalePrice by Neighborhood (ordered by median price)
p_nbhd <- ggplot(houseprice, aes(x = SalePrice, y = reorder(Neighborhood, SalePrice, FUN = median))) +
  geom_boxplot(fill = "lightgreen") +
  scale_x_continuous(labels = scales::comma) +
  labs(title = "SalePrice by neighbourhood (ordered by median)",
       x = "Sale price ($)", y = "Neighborhood") +
  theme_minimal()
ggsave("outputs/figures/04_saleprice_by_neighborhood.png", p_nbhd, width = 7, height = 7, dpi = 150)

# Numbers behind the EDA answers
cor(houseprice$SalePrice, houseprice$GrLivArea)
cor(houseprice$SalePrice, houseprice$OverallQual)
houseprice %>% group_by(Neighborhood) %>%
  summarise(n = n(), median_price = median(SalePrice)) %>%
  arrange(desc(median_price)) %>% print(n = Inf)

# -------------------------------------------------------------
# PART C: Multiple linear regression
# -------------------------------------------------------------
# 1. Select the variables
finaldata <- houseprice[selectedvar]

# 2. Check for missing values
colSums(is.na(finaldata))

# 3. Handle missing observations (none in these columns, but na.omit keeps it safe)
finaldata <- na.omit(finaldata)
dim(finaldata)

# 4. Convert categorical variables to factors
finaldata <- finaldata %>% mutate(across(all_of(catvar), as.factor))
str(finaldata)

# Save the cleaned dataset
write_csv(finaldata, "data/cleaned_houseprice.csv")

# 5-6. Fit the full model and show its summary
model2 <- lm(SalePrice ~ GrLivArea + OverallQual + GarageCars + TotalBsmtSF + YearBuilt +
               Neighborhood + HouseStyle + KitchenQual, data = finaldata)
summary(model2)

# 7. Coefficients
coef(model2)

# -------------------------------------------------------------
# PART D: Model assessment (diagnostics)
# -------------------------------------------------------------
png("outputs/figures/05_diagnostics_full_model.png", width = 1400, height = 1100, res = 150)
par(mfrow = c(2, 2)); plot(model2); par(mfrow = c(1, 1))
dev.off()

# Influential observations: Cook's distance (rule of thumb: > 4/n)
cooks <- cooks.distance(model2)
threshold <- 4 / nrow(finaldata)
sum(cooks > threshold)
top_influential <- sort(cooks, decreasing = TRUE)[1:5]
top_influential
finaldata[as.numeric(names(top_influential)), c("SalePrice", "GrLivArea", "OverallQual", "Neighborhood")]

png("outputs/figures/06_cooks_distance.png", width = 1400, height = 800, res = 150)
plot(cooks, type = "h", main = "Cook's distance (full model)", ylab = "Cook's distance")
abline(h = threshold, col = "red", lty = 2)
dev.off()

# Normality check on residuals
shapiro.test(resid(model2))

# -------------------------------------------------------------
# PART E: Model comparison
# -------------------------------------------------------------
# Model 1: numerical predictors only (same rows as model2, so the models are nested)
model1 <- lm(SalePrice ~ GrLivArea + OverallQual + GarageCars + TotalBsmtSF + YearBuilt,
             data = finaldata)
summary(model1)

comparison <- tibble(
  model  = c("Model 1 (numerical only)", "Model 2 (numerical + categorical)"),
  r2     = c(summary(model1)$r.squared, summary(model2)$r.squared),
  adj_r2 = c(summary(model1)$adj.r.squared, summary(model2)$adj.r.squared),
  aic    = c(AIC(model1), AIC(model2)),
  bic    = c(BIC(model1), BIC(model2))
)
comparison

coef(model1)
anova(model1, model2)   # does adding the categorical variables help significantly?

png("outputs/figures/07_diagnostics_numeric_model.png", width = 1400, height = 1100, res = 150)
par(mfrow = c(2, 2)); plot(model1); par(mfrow = c(1, 1))
dev.off()

# -------------------------------------------------------------
# PART F: Statistical significance
# -------------------------------------------------------------
summary(model2)
coefs <- summary(model2)$coefficients
significant   <- rownames(coefs)[coefs[, "Pr(>|t|)"] <  0.05]
insignificant <- rownames(coefs)[coefs[, "Pr(>|t|)"] >= 0.05]
significant
insignificant
levels(finaldata$Neighborhood)[1]   # reference neighbourhood
levels(finaldata$KitchenQual)[1]    # reference kitchen quality
levels(finaldata$HouseStyle)[1]     # reference house style

# -------------------------------------------------------------
# PART G: Prediction and evaluation (80/20 split)
# -------------------------------------------------------------
set.seed(123)
train_index <- sample(seq_len(nrow(finaldata)), size = floor(0.8 * nrow(finaldata)))
train <- finaldata[train_index, ]
test  <- finaldata[-train_index, ]

# Same preprocessing for both sets: same columns, same NA handling, same factor levels.
# A category that appears only in the test set cannot be predicted, so those rows are dropped.
for (v in catvar) {
  unseen <- !(test[[v]] %in% unique(train[[v]]))
  if (any(unseen)) {
    message(sum(unseen), " test row(s) dropped: unseen level in ", v)
    test <- test[!unseen, ]
  }
}
nrow(train); nrow(test)

model_train <- lm(SalePrice ~ GrLivArea + OverallQual + GarageCars + TotalBsmtSF + YearBuilt +
                    Neighborhood + HouseStyle + KitchenQual, data = train)

# 1. Predict
test$predicted <- predict(model_train, newdata = test)

# 2. Compare actual vs predicted
head(test %>% select(SalePrice, predicted), 10)

p_pred <- ggplot(test, aes(x = SalePrice, y = predicted)) +
  geom_point(alpha = 0.6) +
  geom_abline(slope = 1, intercept = 0, colour = "red", linetype = "dashed") +
  scale_x_continuous(labels = scales::comma) +
  scale_y_continuous(labels = scales::comma) +
  labs(title = "Actual vs predicted sale price (test set)",
       subtitle = "Points on the red line are perfect predictions",
       x = "Actual price ($)", y = "Predicted price ($)") +
  theme_minimal()
ggsave("outputs/figures/08_actual_vs_predicted.png", p_pred, width = 7, height = 5, dpi = 150)

# 3-4. RMSE and MAE
errors <- test$SalePrice - test$predicted
rmse <- sqrt(mean(errors^2))
mae  <- mean(abs(errors))
rmse
mae
mean(test$SalePrice)
rmse / mean(test$SalePrice)        # RMSE as a share of the average price
cor(test$SalePrice, test$predicted)^2   # test-set R-squared
