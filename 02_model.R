# L03 Model workflows & recipes ----
# WHAT DOES SCRIPT DO?
# This script will create a model specs
# and save them to disk 


## load packages ---- 
library(tidyverse)
library(tidymodels)

# handle conflicts

tidymodels_conflicts() 

# specify rf model 

rf_spec <- rand_forest(trees = 500, min_n = 5) |> 
  set_engine("ranger") |> 
  set_mode(mode = "regression") # regression or classification? 

save(rf_spec, file = "results/rf_spec.rda") 

# specify ordinary linear regression 

ols_spec <- lm(, kc_train)

ols_spec