# L03 Model workflows & recipes ----
# WHAT DOES SCRIPT DO?
# This script will create a model specs
# and save them to disk 

set.seed(5677)

## load packages ---- 
library(tidyverse)
library(tidymodels)

# handle conflicts

conflicted::conflicts_prefer(
  purrr::discard,
  stringr::fixed
)
tidymodels_prefer()

# specify rf model 

rf_spec <- rand_forest(trees = 500, min_n = 5) |> 
  set_engine("ranger") |> 
  set_mode(mode = "regression") # regression or classification? 

save(rf_spec, file = "results/rf_spec.rda") 

# specify ordinary linear regression 

ols_spec <- linear_reg() |> 
  set_engine("lm") |> 
  set_mode("regression")

ols_spec

save(ols_spec, file = "results/ols_spec.rda")

# specify lasso regression 

lasso_spec <- linear_reg(penalty = 0.01, mixture = 1) |> 
  set_engine("glmnet") |> 
  set_mode("regression")

lasso_spec

save(lasso_spec, file = "results/lasso_spec.rda")  

# specify ridge

ridge_spec <- linear_reg(penalty = 0.01, mixture = 0) |> 
  set_engine("glmnet") |> 
  set_mode("regression")

ridge_spec

save(ridge_spec, file = "results/ridge_spec.rda")
