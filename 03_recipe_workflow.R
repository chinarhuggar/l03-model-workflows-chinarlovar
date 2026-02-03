# L03 Model workflows & recipes ----
# WHAT DOES SCRIPT DO?
# This script will create recipe and workflow 
# and save them to disk


## load packages ---- 
library(tidyverse)
library(tidymodels)

# handle conflicts

conflicted::conflicts_prefer(
  purrr::discard,
  stringr::fixed
)
tidymodels_prefer()

# load training data 

load("data/kc_train.rda")
load("results/ols_spec.rda")
load("results/lasso_spec.rda")
load("results/ridge_spec.rda")
load("results/rf_spec.rda")

# creating a recipe -----

kc_rec <- recipe(
  price_log10 ~ waterfront + sqft_living + yr_built + bedrooms, 
  data = kc_train
  ) |> 
  step_dummy(all_nominal_predictors()) # specify which column to do dummy encoding (nominal means categorical) 

# use prep and bake to verify if there is an error in recipe 

kc_rec |> 
  prep() |> 
  bake(new_data = NULL) 

# create a workflow for RF ------

rf_wkflow <- workflow() |> 
  add_model(rf_spec) |> 
  add_recipe(kc_rec)

rf_wkflow


# create a workflow lasso ------

lasso_wkflow <- workflow() |> 
  add_model(lasso_spec) |> # remember: need to make lasso_spec
  add_recipe(kc_rec) # recipe only depends on data not model

lasso_wkflow 

# train the rf workflow --------- 
# fit(workflow, data) 

set.seed(5677)

rf_fit <- fit(rf_wkflow, kc_train)
rf_fit


## Ex 4 - make predictions and compare RMSE ------

#loading testing data here ensures you're not using it by accident earlier than you want

load("data/kc_test.rda") 

#predict(fitted_workflow, data) 

rf_pred <- predict(rf_fit, kc_test)

# rmse(truth, pred) 

kc_test |> 
  select(price_log10) |> # selecting the price_log10 to keep things clean
  bind_cols(rf_pred) |> 
  rmse(price_log10, .pred)

# save relevant results ---- 
save(kc_rec, file = "results/recipe/kc_rec.rda")
save(rf_wkflow, file = "results/workflow/rf_wkflow_1.rda")  
save(rf_fit, file = "results/fitted_models/rf_fit_1.rda")

###################################### 

# task 1: Define a recipe that uses `waterfront`, `sqft_living`, `yr_built`, and `bedrooms` 
# to predict the target/outcome variable. 
# Add a `step_dummy()` to handle your factor variable(s).

kc_rec <- recipe(
  price_log10 ~ waterfront + sqft_living + yr_built + bedrooms, 
  data = kc_train
) |> 
  step_dummy(all_nominal_predictors())  

kc_rec
  
# 2: Create a workflow that combines the model specifications and the recipe. 
# There should be 4 workflows, one for each model type. 

# OLS: 
  
ols_wkflow <- workflow() |> 
  add_model(ols_spec) |> 
  add_recipe(kc_rec)

print(ols_wkflow)


# Lasso: 

lasso_wkflow <- workflow() |> 
  add_model(lasso_spec) |> 
  add_recipe(kc_rec)

print(lasso_wkflow)

# Ridge: 

ridge_wkflow <- workflow() |> 
  add_model(ridge_spec) |> 
  add_recipe(kc_rec)

print(ridge_wkflow)


# Random Forest: 
  
set.seed(5677) 

rf_wkflow <- workflow() |> 
  add_model(rf_spec) |> 
  add_recipe(kc_rec)

print(rf_wkflow)


# *Hint: Code should be set up and run in an R script. Include the necessary 
# __display__ code to demonstrate you have completed what was asked.*
  
# task 3: Train each workflow by fitting the workflow object to the training data. 
# Compare each of the fitted models (except the random forest model) using 
# `broom::tidy()`. Output is not enough, you should write a few sentences.

# Loading: 

#  training data 
load("data/kc_train.rda")

#  model specifications
load("results/ols_spec.rda")
load("results/lasso_spec.rda")
load("results/ridge_spec.rda")
load("results/rf_spec.rda")



# OLS:
  

ols_fit <- fit(ols_wkflow, kc_train)

print(ols_fit)


# Lasso: 
  

lasso_fit <- fit(lasso_wkflow, kc_train)

print(lasso_fit)

# Ridge: 
  

ridge_fit <- fit(ridge_wkflow, kc_train)

print(ridge_fit)


# Random Forest: 
  

set.seed(5677)

rf_fit <- fit(rf_wkflow, kc_train)

print(rf_fit)


# Comparison using broom::tidy(): 


# OLS 

ols_tidy <- broom::tidy(ols_fit)
print(ols_tidy)

# Lasso Coefficients

lasso_tidy <- broom::tidy(lasso_fit)
print(lasso_tidy)

# Ridge Coefficients

ridge_tidy <- broom::tidy(ridge_fit)
print(ridge_tidy)



# *Hint: Likely loading saved results here. Suggest hiding the reading in of results.*
  

#### Task 4

# Evaluate which of the 4 workflows is best by using `predict()` and calculating the RMSE.

load("data/kc_test.rda")

calc_rmse <- function(fitted_model, test_data, model_name) {
  predictions <- predict(fitted_model, test_data)
  rmse_result <- test_data |> 
    select(price_log10) |> 
    bind_cols(predictions) |> 
    rmse(price_log10, .pred)
  rmse_result$model <- model_name
  return(rmse_result)
}

ols_rmse <- calc_rmse(ols_fit, kc_test, "OLS")
lasso_rmse <- calc_rmse(lasso_fit, kc_test, "Lasso")
ridge_rmse <- calc_rmse(ridge_fit, kc_test, "Ridge")
rf_rmse <- calc_rmse(rf_fit, kc_test, "Random Forest")

all_rmse <- bind_rows(ols_rmse, lasso_rmse, ridge_rmse, rf_rmse) |> 
  select(model, .metric, .estimate) |> 
  arrange(.estimate)

print(all_rmse)

