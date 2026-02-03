# L03 Model workflows & recipes ----
# WHAT DOES SCRIPT DO?
# This script completes the Graduate Challenge:
# Set up a workflow set using the workflowsets package that covers
# all the work necessary for Exercise 2

# NOTE: This script uses random processes (random forest fitting)
# Set seed before any random operations

## load packages ---- 
library(tidyverse)
library(tidymodels)
library(workflowsets)

# handle conflicts
conflicted::conflicts_prefer(
  purrr::discard,
  stringr::fixed
)
tidymodels_prefer()

# load training and testing data 
load("data/kc_train.rda")
load("data/kc_test.rda")


# Step 1: Define all model specifications ----

ols_spec <- linear_reg() |> 
  set_engine("lm") |> 
  set_mode("regression")

lasso_spec <- linear_reg(penalty = 0.01, mixture = 1) |> 
  set_engine("glmnet") |> 
  set_mode("regression")

ridge_spec <- linear_reg(penalty = 0.01, mixture = 0) |> 
  set_engine("glmnet") |> 
  set_mode("regression")

rf_spec <- rand_forest(trees = 500, min_n = 5) |> 
  set_engine("ranger") |> 
  set_mode("regression")

# Step 2: Define the recipe ----
# (Same as Exercise 3 Task 1)

kc_rec <- recipe(
  price_log10 ~ waterfront + sqft_living + yr_built + bedrooms, 
  data = kc_train
) |> 
  step_dummy(all_nominal_predictors())

# Step 3: Create a list of model specifications ----
# The list names will become identifiers in the workflow set

model_list <- list(
  ols = ols_spec,
  lasso = lasso_spec,
  ridge = ridge_spec,
  rf = rf_spec
)

# Step 4: Create the workflow set ----
# workflow_set() creates all combinations of recipes and models

kc_wkflow_set <- workflow_set(
  preproc = list(base_recipe = kc_rec),  # Can have multiple recipes
  models = model_list,
  cross = TRUE  # Create all combinations
)

# wflow set overview

print(kc_wkflow_set)



# Step 5: Fit all workflows in the set ----
# we can fit each workflow individually using workflow_map()
# For simple fitting without resampling, we extract and fit each workflow

# set seed for reproducibility (random forest)
set.seed(5677)

# extract and fit each workflow
fitted_workflows <- list()

for (i in seq_len(nrow(kc_wkflow_set))) {
  wflow_id <- kc_wkflow_set$wflow_id[i]
  cat("Fitting:", wflow_id, "\n")
  
  # Extract the workflow
  wflow <- kc_wkflow_set |> 
    extract_workflow(wflow_id)
  
  # Fit to training data
  fitted_workflows[[wflow_id]] <- fit(wflow, kc_train)
}

#fitted wflow summary 

for (name in names(fitted_workflows)) {
  cat("\n", name, ":\n")
  print(fitted_workflows[[name]])
}

# Step 6: Evaluate all workflows using RMSE ----

# RMS comparison

# calculate RMSE for each fitted workflow
rmse_results <- tibble(
  workflow = character(),
  rmse = numeric()
)

for (name in names(fitted_workflows)) {
  pred <- predict(fitted_workflows[[name]], kc_test)
  
  rmse_val <- kc_test |> 
    select(price_log10) |> 
    bind_cols(pred) |> 
    rmse(price_log10, .pred) |> 
    pull(.estimate)
  
  rmse_results <- rmse_results |> 
    add_row(workflow = name, rmse = rmse_val)
}

# sort by RMSE (best first)
rmse_results <- rmse_results |> 
  arrange(rmse)

print(rmse_results)

# save results
save(kc_wkflow_set, file = "results/workflow/kc_wkflow_set.rda")
save(kc_wkflow_set_results, file = "results/workflow/kc_wkflow_set_results.rda")
save(fitted_workflows, file = "results/fitted_models/wkflow_set_fitted.rda")
save(rmse_results, file = "results/wkflow_set_rmse.rda")

