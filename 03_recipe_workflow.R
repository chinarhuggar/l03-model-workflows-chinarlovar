# L03 Model workflows & recipes ----
# WHAT DOES SCRIPT DO?
# This script will create recipe and workflow 
# and save them to disk


## load packages ---- 
library(tidyverse)
library(tidymodels)

# handle conflicts

tidymodels_conflicts() 

# load training data 

load("data/kc_train.rda")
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


#create a workflow lasso ------

lasso_wkflow <- workflow() |> 
  add_model(lasso_spec) |> # remember: need to make lasso_spec
  add_recipe(kc_rec) # recipe only depends on data not model

lasso_wkflow 

# train the rf workflow --------- 
# fit(workflow, data) 

set.seed(5677)

rf_fit <- fit(rf_wkflow, kc_train)
rf_fit

0.5579671 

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
