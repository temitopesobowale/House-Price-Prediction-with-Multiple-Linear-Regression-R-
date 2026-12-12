[README.md](https://github.com/user-attachments/files/36258297/README.md)[Upload# House Price Prediction with Multiple Linear Regression (R)

Which property characteristics drive house sale prices, and how well can a linear model predict them? This project analyses 1,460 house sales from Ames, Iowa, and builds a multiple linear regression model in R from the point of view of a junior data scientist at a real-estate company.

## Key Results

- The final model explains **82% of the variation** in sale prices (adjusted R² = 0.824).
- On unseen test data it predicts prices to within **$20,316 on average** (MAE), with an RMSE of $29,758.
- **Overall quality** and **living area** are the strongest drivers. Each extra quality point adds about $13,600, and each extra square foot adds about $56.
- **Location matters**. Houses in NoRidge sell for about $78,000 more than otherwise identical houses in the reference neighbourhood.
- Adding categorical variables (neighbourhood, house style, kitchen quality) significantly improves on a numbers-only model (ANOVA p < 2.2e-16).

![SalePrice vs living area](outputs/figures/02_saleprice_vs_grlivarea.png)

## Dataset

- **Source:** [Ames Housing / House Prices (Hugging Face)](https://huggingface.co/datasets/t22000t/house-prices-tabular), originally from the Kaggle *House Prices: Advanced Regression Techniques* competition
- **Size:** 1,460 houses × 81 variables
- **Target:** `SalePrice` (US dollars)
- **Predictors used:**
  - Numerical: `GrLivArea`, `OverallQual`, `GarageCars`, `TotalBsmtSF`, `YearBuilt`
  - Categorical: `Neighborhood`, `HouseStyle`, `KitchenQual`

## Methods

1. **Data exploration:** dimensions, structure, and missing-value analysis
2. **Exploratory data analysis:** summary statistics, histogram, scatter plot and boxplots
3. **Data cleaning:** variable selection, missing-value check, conversion of categorical variables to factors
4. **Modelling:** multiple linear regression with `lm()`
5. **Diagnostics:** linearity, homoscedasticity, normality (Q-Q and Shapiro–Wilk), independence, and influential points (Cook's distance)
6. **Model comparison:** numerical-only model vs. full model, using R², adjusted R², AIC, BIC and ANOVA
7. **Evaluation:** 80/20 train/test split, with RMSE and MAE calculated on the test set

## Model Comparison

| Model | R² | Adj. R² | AIC | Residual SE |
|---|---|---|---|---|
| Model 1: numerical only | 0.768 | 0.767 | 34,969 | $38,330 |
| **Model 2: numerical + categorical** | **0.828** | **0.824** | **34,597** | **$33,370** |

## Project Structure

```
house-price-regression/
├── data/
│   ├── train.csv                  # raw dataset
│   └── cleaned_houseprice.csv     # selected and cleaned variables
├── outputs/
│   ├── figures/                   # all plots (EDA, diagnostics, predictions)
│   └── console_output.txt         # full R output from running the script
├── house_price_analysis.R         # complete analysis script
├── ANSWERS.md                     # written answers and interpretation
├── .gitignore
└── README.md
```

## How to Run

1. Clone the repository:
   ```bash
   git clone https://github.com/<your-username>/house-price-regression.git
   cd house-price-regression
   ```
2. Install the required package in R:
   ```r
   install.packages("tidyverse")
   ```
3. Run the script from the project folder:
   ```bash
   Rscript house_price_analysis.R
   ```
   In RStudio, set the working directory to the project folder first (*Session → Set Working Directory → To Project Directory*), then source the script.

## Limitations and Next Steps

- Prediction errors grow for more expensive houses (heteroscedasticity), and the residuals have heavy tails.
- A few unusual sales, such as two very large houses that sold cheaply, strongly influence the model.
- Some neighbourhoods have very few houses (Blueste has 2), so their estimates are unreliable.
- **Next steps:** model `log(SalePrice)`, investigate or remove outliers, and try regularised models (ridge/lasso) or tree-based methods.

## Author

**Temitope Sobowale**
[LinkedIn](https://www.linkedin.com/in/temitope-sobowale-493083241/) · [Email](temitopesobowale02@gmail.com)
ing README.md…]()

