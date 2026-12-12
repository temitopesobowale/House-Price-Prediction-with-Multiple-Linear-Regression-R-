# House Price Analysis: Answers and Interpretation

All numbers come from `house_price_analysis.R` run on `data/train.csv`. The full console output is in `outputs/console_output.txt`.

---

## Part A: Understanding the data

**1. How many rows and columns are in the dataset?**
1,460 rows and 81 columns.

**2. What does each row represent?**
Each row is one house sold in Ames, Iowa, between 2006 and 2010. The columns describe that house (size, quality, location, garage, basement, year built and so on) and the price it sold for.

**3. Which variable is the selling price?**
`SalePrice`, in US dollars.

**4. Five numerical variables:**
`GrLivArea` (above-ground living area, sq ft), `OverallQual` (overall quality rating, 1–10), `GarageCars` (garage size in cars), `TotalBsmtSF` (basement area, sq ft), `YearBuilt`.

**5. Three categorical variables:**
`Neighborhood`, `HouseStyle`, `KitchenQual`.

**6. Are there missing values? Which columns have the most?**
Yes. 19 columns have missing values. The columns with the most are:

| Column | Missing | Out of 1,460 |
|---|---|---|
| PoolQC | 1,453 | 99.5% |
| MiscFeature | 1,406 | 96.3% |
| Alley | 1,369 | 93.8% |
| Fence | 1,179 | 80.8% |
| FireplaceQu | 690 | 47.3% |
| LotFrontage | 259 | 17.7% |

Most of these blanks mean the house simply doesn't have that feature, not that the data is lost. For example, `PoolQC` is blank because almost no houses have a pool, and `Alley` is blank because most houses have no alley access. `LotFrontage` is the exception: it is genuinely unrecorded for some houses. **None of the 9 variables used in the model have any missing values.**

---

## Part B: Exploratory data analysis

| Measure | Value |
|---|---|
| a. Average sale price | $180,921 |
| a. Median sale price | $163,000 |
| b. Most expensive house | $755,000 (Id 692, NoRidge, 4,316 sq ft, quality 10) |
| c. Average living area | 1,515 sq ft |

The average is higher than the median because a few very expensive houses pull the average up, so prices are **right-skewed** (see `01_saleprice_histogram.png`).

**1. Does house size appear related to selling price?**
Yes, strongly. Bigger houses tend to sell for more (correlation = 0.71). The relationship is close to a straight line for most houses, but there are two very large houses (over 4,500 sq ft) that sold unusually cheaply. These pull the red trend line down at the far right (`02_saleprice_vs_grlivarea.png`).

**2. Does overall quality appear related to selling price?**
Yes, even more strongly (correlation = 0.79). Each step up in quality rating raises the typical price, and the jump gets bigger at the top end: quality 9–10 houses sell for far more than quality 7–8 (`03_saleprice_vs_overallqual.png`).

**3. Do different neighbourhoods have different price distributions?**
Yes, very much so. Median prices range from $315,000 in NridgHt down to $88,000 in MeadowV. Expensive areas (NridgHt, NoRidge, StoneBr) also have a wider spread of prices, while cheaper areas are more tightly grouped (`04_saleprice_by_neighborhood.png`).

---

## Part C: Multiple linear regression

**Steps taken:**
1. Selected the 8 predictors plus `SalePrice`.
2. Checked for missing values: there were none in these 9 columns.
3. Ran `na.omit()` anyway as a safety step, so all 1,460 houses were kept. The cleaned data is saved as `data/cleaned_houseprice.csv`.
4. Converted `Neighborhood`, `HouseStyle` and `KitchenQual` to factors.
5–6. Fitted the full model with `lm()` and displayed `summary()`.

**Model fit:** R² = 0.828, Adjusted R² = 0.824, residual standard error = $33,370. The model explains about 82% of the variation in sale prices.

**7. Key coefficients (holding everything else constant):**

| Predictor | Coefficient | Meaning |
|---|---|---|
| GrLivArea | +$56.26 | Each extra sq ft of living area adds about $56 |
| OverallQual | +$13,591 | Each extra quality point adds about $13,600 |
| GarageCars | +$11,068 | Each extra car space adds about $11,100 |
| TotalBsmtSF | +$10.69 | Each extra sq ft of basement adds about $11 |
| YearBuilt | +$177 | Each year newer adds about $177 |
| KitchenQual Gd | −$44,170 | A "Good" kitchen sells for about $44k less than an "Excellent" one |
| KitchenQual TA | −$51,095 | A "Typical" kitchen: about $51k less than "Excellent" |
| KitchenQual Fa | −$53,513 | A "Fair" kitchen: about $54k less than "Excellent" |
| Neighborhood NoRidge | +$77,668 | About $78k more than the reference area (Blmngtn) |

The intercept (−$348,739) has no real-world meaning: it would be the price of a house with zero size, quality 0, built in year 0. It just positions the line.

---

## Part D: Model assessment

See `05_diagnostics_full_model.png` and `06_cooks_distance.png`.

**1. Diagnostic plots:** all four were generated with `plot(model2)`.

**2. Linearity (Residuals vs Fitted):** The red line is mostly flat around zero, so a straight-line model is broadly reasonable. It curves slightly at the top end, which suggests the model under-predicts the most expensive houses.

**3. Homoscedasticity (Scale-Location):** This assumption is **not met**. The red line rises from left to right, which means the errors get larger as prices get higher. The model is much more accurate for cheap and mid-priced houses than for expensive ones (this is called heteroscedasticity).

**4. Normality of residuals (Q-Q plot):** The points follow the line in the middle but bend away sharply at both ends ("heavy tails"). The Shapiro–Wilk test confirms this (W = 0.83, p < 2.2e-16). So the residuals are **not normally distributed**, mainly because of a handful of extreme houses.

**5. Independence:** Each row is a separate house sale, so the observations are largely independent. Two things may weaken this: houses in the same neighbourhood share local factors (schools, amenities), and sales happened over 2006–2010, a period that includes the housing crash, so sales close in time may be affected by the same market conditions.

**6. Influential observations:** 81 houses have a Cook's distance above the 4/n rule of thumb (4/1460 ≈ 0.003). The most influential are:

| House (Id) | Cook's D | Price | Living area | Quality | Neighbourhood |
|---|---|---|---|---|---|
| 1299 | 0.97 | $160,000 | 5,642 sq ft | 10 | Edwards |
| 524 | 0.14 | $184,750 | 4,676 sq ft | 10 | Edwards |
| 692 | 0.07 | $755,000 | 4,316 sq ft | 10 | NoRidge |
| 186 | 0.07 | $475,000 | 3,608 sq ft | 10 | OldTown |
| 1183 | 0.06 | $745,000 | 4,476 sq ft | 10 | NoRidge |

House 1299 stands out: it has Cook's D close to 1, meaning it alone noticeably changes the fitted model. Houses 1299 and 524 are huge, top-quality houses that sold very cheaply, likely unusual sales such as partial sales of unfinished homes. The two Blueste houses also show high leverage (0.5) because that neighbourhood has only 2 houses, so its coefficient rests on very little data.

**7. Problems found:**
- Errors get bigger for more expensive houses (heteroscedasticity).
- Residuals are not normal (heavy tails).
- A few unusual houses (especially 1299 and 524) have a strong pull on the model.
- Some categories are very small (Blueste has 2 houses, NPkVill 9), making their coefficients unreliable.

**Possible fixes:** model `log(SalePrice)` instead of `SalePrice` (this usually fixes both skew and growing errors), remove or investigate houses 1299 and 524, and merge very small neighbourhoods.

---

## Part E: Model comparison

- **Model 1:** numerical predictors only (GrLivArea, OverallQual, GarageCars, TotalBsmtSF, YearBuilt).
- **Model 2:** numerical and categorical predictors (the full model).

Both use the same 1,460 houses, so they are nested and can be compared with ANOVA.

| Measure | Model 1 (numerical) | Model 2 (numerical + categorical) |
|---|---|---|
| R² | 0.768 | **0.828** |
| Adjusted R² | 0.767 | **0.824** |
| AIC | 34,969 | **34,597** |
| BIC | 35,006 | **34,814** |
| Residual std. error | $38,330 | **$33,370** |

**Coefficients compared:**

| Predictor | Model 1 | Model 2 |
|---|---|---|
| GrLivArea | 50.83 | 56.26 |
| OverallQual | 20,391 | 13,591 |
| GarageCars | 14,510 | 11,068 |
| TotalBsmtSF | 29.98 | 10.69 |
| YearBuilt | 301.43 | 177.25 |

Most numerical coefficients shrink in Model 2. This is because in Model 1 they were partly "standing in" for location and kitchen quality. For example, newer, higher-quality houses tend to be in expensive neighbourhoods, so once neighbourhood is in the model, part of the credit moves to it.

**ANOVA:** F = 14.68 on 34 extra parameters, p < 2.2e-16. Adding the categorical variables significantly improves the model.

**1. Which model explains more variation?** Model 2 (R² 0.828 vs 0.768).

**2. Which has the better adjusted R²?** Model 2 (0.824 vs 0.767). Adjusted R² penalises extra predictors, so this shows the improvement is real and not just from adding more variables.

**3. Did adding categorical variables improve the model?** Yes. Higher adjusted R², lower AIC and BIC, lower typical error, and a highly significant ANOVA test.

**4. Recommendation:** Model 2. It fits better on every measure, and it makes business sense: location and kitchen quality matter to buyers. Its weaknesses (non-normal residuals, growing errors, influential outliers) also affect Model 1, so they are not a reason to prefer the simpler model.

---

## Part F: Statistical significance (`summary(model2)`)

Reference levels (the baseline other categories are compared to): Neighborhood = **Blmngtn**, KitchenQual = **Ex** (Excellent), HouseStyle = **1.5Fin**.

**1. Predictors with p < 0.05:**
- All five numerical predictors: GrLivArea, OverallQual, GarageCars, TotalBsmtSF, YearBuilt.
- Neighbourhoods: ClearCr, CollgCr, Crawfor, Gilbert, NoRidge, NridgHt, Somerst, StoneBr, Timber, Veenker.
- House styles: 1Story, SFoyer.
- All three kitchen quality levels: Fa, Gd, TA.

**2. Statistically insignificant (p ≥ 0.05):**
- Neighbourhoods: Blueste, BrDale, BrkSide, Edwards, IDOTRR, MeadowV, Mitchel, NAmes, NPkVill, NWAmes, OldTown, SWISU, Sawyer, SawyerW.
- House styles: 1.5Unf, 2.5Fin, 2.5Unf, 2Story, SLvl.

This means those categories are not clearly different in price from the reference category once size, quality and the other variables are accounted for. It does **not** mean the variable as a whole is useless. The ANOVA in Part E shows the categorical variables together matter a lot.

**3. Interpret GrLivArea (56.26):** Holding everything else constant, each extra square foot of above-ground living area is associated with about $56 more in sale price. So 100 extra sq ft adds roughly $5,600.

**4. Interpret OverallQual (13,591):** Holding everything else constant, each one-point increase in the quality rating (for example from 6 to 7) is associated with about $13,600 more in sale price.

**5. What the Neighborhood coefficients mean:** Each one compares that neighbourhood with **Blmngtn**, for houses that are otherwise identical (same size, quality, garage, etc.). For example:
- NoRidge = +$77,668: a house in NoRidge sells for about $78k more than an identical house in Blmngtn.
- StoneBr = +$66,390 and NridgHt = +$58,106: also clear location premiums.
- BrDale = −$2,320 (p = 0.85): not meaningfully different from Blmngtn.

**6. Does a significant p-value mean the predictor causes prices to rise?**
No. A significant p-value only tells us there is a reliable **association** in this data. This is observational data, not an experiment, so other factors could be behind it. For example, high-quality houses may be in better neighbourhoods with better schools, and the school could be what drives the price. Correlation is not causation.

---

## Part G: Prediction and evaluation

**Split:** `set.seed(123)`, random 80/20 split: **1,168 training houses** and **292 test houses**. The model was trained on the training set only, using the same cleaning steps and factor levels for both sets. The code checks that every category in the test set also appears in the training set (none had to be dropped).

**1–2. Predictions vs actual (first 10 test houses):**

| Actual | Predicted | Error |
|---|---|---|
| $223,500 | $205,926 | $17,574 |
| $279,500 | $222,139 | $57,361 |
| $157,000 | $148,090 | $8,910 |
| $139,400 | $134,156 | $5,244 |
| $230,000 | $243,678 | −$13,678 |
| $134,800 | $128,189 | $6,611 |
| $68,500 | $73,442 | −$4,942 |
| $144,000 | $135,910 | $8,090 |
| $239,686 | $224,446 | $15,240 |
| $127,000 | $117,944 | $9,056 |

The scatter of all 292 test houses is in `08_actual_vs_predicted.png`.

**3. RMSE:** $29,758
**4. MAE:** $20,316

**5. Does the model perform reasonably well?**
Yes, for a straightforward linear model. On houses it had never seen:
- It is off by about **$20,300 on average** (MAE), which is about 11% of the average test price ($181,275).
- RMSE ($29,758, about 16% of the average price) is higher than MAE because a few big misses get extra weight when errors are squared. These are mostly the expensive houses.
- Test-set R² is about 0.86, similar to the training fit, so the model is **not overfitting**.

It is most reliable for ordinary, mid-priced houses and less reliable for luxury houses, where errors are bigger (as the diagnostic plots showed). Using `log(SalePrice)` and handling the outliers would be the natural next improvements.

---

## Conclusion

Size, overall quality, garage capacity, basement size, age, location and kitchen quality together explain about 82% of the variation in Ames house prices. Overall quality and living area are the strongest single drivers, and location adds large premiums in neighbourhoods such as NoRidge, StoneBr and NridgHt. The full model (Model 2) clearly beats the numerical-only model and predicts unseen houses to within about $20k on average. Its main weaknesses are larger errors for expensive houses, non-normal residuals and a few influential outliers. A log-transformed price model is the recommended next step.
