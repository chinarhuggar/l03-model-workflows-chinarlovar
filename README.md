## Overview

The goal of this lab is to introduce the process of setting up a model workflow and adding a recipe.

This lab accompanies [7. A model workflow](https://www.tmwr.org/workflows.html) and [8. Feature Engineering with recipes](https://www.tmwr.org/recipes.html) from [Tidy Modeling with R](https://www.tmwr.org/).

## Files

### R Scripts

| Script | Description |
|--------|-------------|
| `01_data_split.R` | Loads and prepares the KC housing data, performs log10 transformation on the outcome variable, re-types categorical variables as factors (waterfront, view, grade, condition), and splits the data into 80/20 training/testing sets using stratified sampling. Saves the split data to `data/kc_train.rda` and `data/kc_test.rda`. |
| `02_model.R` | Defines four model specifications: OLS linear regression, Lasso regression (penalty=0.01, mixture=1), Ridge regression (penalty=0.01, mixture=0), and Random Forest (trees=500, min_n=5). Saves model specs to `results/`. |
| `03_recipe_workflow.R` | Creates the recipe using waterfront, sqft_living, yr_built, and bedrooms with step_dummy() for factor variables. Builds 4 workflows (one per model type), fits each workflow to training data, compares coefficients using broom::tidy(), and calculates RMSE for all models. Saves recipes, workflows, fitted models, and RMSE results. |
| `04_ex4.R` | Completes Exercise 4: visualizes relationships for sqft_lot and lat to determine transformations, defines a new recipe with step_log(), step_poly(), and step_date(), fits a new OLS workflow, calculates RMSE, and computes the proportion of predictions within 25% of actual prices. Saves plots, new recipe, workflow, and prediction summaries. |
| `05_grad.R` | Completes the Graduate Challenge: sets up a workflow set using the workflowsets package combining all 4 model specifications with the base recipe, fits all workflows, and compares RMSE results. Saves workflow set and fitted workflows to `results/`. |

### Data

| File | Description |
|------|-------------|
| `data/kc_house_data.csv` | Raw King County house sales data containing 21,613 observations |
| `data/kc_house_data_codebook.txt` | Codebook describing variables in the dataset |
| `data/kc_train.rda` | Training dataset (80% of data, stratified by price_log10) |
| `data/kc_test.rda` | Testing dataset (20% of data, stratified by price_log10) |

### Results

| Folder/File | Description |
|-------------|-------------|
| `results/recipe/` | Contains saved recipe objects (`kc_rec.rda`, `kc_rec_new.rda`) |
| `results/workflow/` | Contains saved workflow objects for all models and the workflow set |
| `results/fitted_models/` | Contains fitted model objects (OLS, Lasso, Ridge, RF, and new OLS with expanded recipe) |
| `results/plots/` | Contains visualization plots for Exercise 4 (sqft_lot and lat relationships) |
| `results/all_rmse.rda` | RMSE comparison results for all 4 original workflows |
| `results/wkflow_set_rmse.rda` | RMSE results from the workflow set (Graduate Challenge) |
| `results/within_25_summary.rda` | Summary of predictions within 25% of actual prices |
| `results/predictions_df.rda` | Full predictions dataset with error calculations |

## Note

Scripts should be run in order:

1. Run `01_data_split.R` first to prepare data and create train/test split
2. Run `02_model.R` to define and save all model specifications
3. Run `03_recipe_workflow.R` to create recipes, workflows, fit models, and calculate RMSE
4. Run `04_ex4.R` to complete Exercise 4 with new recipe and transformations
5. Run `05_grad.R` to complete the Graduate Challenge using workflowsets

**Important:** This lab uses random processes (data splitting, random forest fitting). Seeds are set before random operations to ensure reproducibility.