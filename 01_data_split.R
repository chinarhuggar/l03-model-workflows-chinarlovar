# L03 Model workflows & recipes ----
# WHAT DOES SCRIPT DO?
# This script completes Exercise 1:
# - Loads and prepares the KC housing data
# - Transforms the outcome variable (log10)
# - Re-types categorical variables as factors
# - Performs initial split into training and testing sets

## load packages ----

library(tidyverse)
library(tidymodels)

# handle conflicts

conflicted::conflicts_prefer(
  purrr::discard,
  stringr::fixed
)
tidymodels_prefer()


kc_house <- read_csv("data/kc_house_data.csv") |> 
  janitor::clean_names() |> 
  mutate(
    price_log10 = log10(price), 
    waterfront = factor(waterfront), 
    view = factor(view, ordered = TRUE), 
    grade = factor(grade, ordered = TRUE), 
    condition = factor(condition, ordered = TRUE)
  )

# splitting the data -- 

set.seed(5677) 

#default valuefor # of strata is 4 per help page
kc_split <- kc_house |> 
  initial_split(prop = .8, strata = price_log10)


# extract training and testing splits 

kc_train <- training(kc_split)
kc_test <- testing(kc_split)

# save training and testing splits 
save(kc_train, file = "data/kc_train.rda")
save(kc_test, file = "data/kc_test.rda")

# training split check

nrow(kc_train)
nrow(kc_train) / nrow(kc_house)

# testing split check

nrow(kc_test)
nrow(kc_test) / nrow(kc_house)

########################

# NOTE: This script uses random processes (data splitting with initial_split)

# Verify data loaded correctly
cat("\n========== DATA VERIFICATION ==========\n")

cat("\n--- Summary of Response Variable (price_log10) ---\n")
summary(kc_house$price_log10)

cat("\n--- Summary of Original Price ---\n")
summary(kc_house$price)



