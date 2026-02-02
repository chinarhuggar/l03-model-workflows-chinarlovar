# L03 Model workflows & recipes ----
# WHAT DOES SCRIPT DO?
# This script completes Exercise 4:
# - Task 1: Visualize relationships and determine transformations
# - Task 2: Define new recipe with transformations
# - Task 3: Fit new workflow and compare RMSE
# - Task 4: Calculate percentage of predictions within 25% of actual

# NOTE: This script uses random processes if using random forest
# Set seed before any random operations

## load packages ---- 
library(tidyverse)
library(tidymodels)

# handle conflicts

conflicted::conflicts_prefer(
  purrr::discard,
  stringr::fixed
)
tidymodels_prefer()

# load training and testing data 

load("data/kc_train.rda")
load("data/kc_test.rda")

# load a model specification (using OLS for this exercise)
load("results/ols_spec.rda")

##### ex 4 task 1

# Visualization 1: price_log10 vs sqft_lot
p1 <- ggplot(kc_train, aes(x = log10(sqft_lot), y = price_log10)) +
  geom_point(alpha = 0.1) +
  geom_smooth(method = "lm", color = "blue") +
  labs(title = "price_log10 vs log10(sqft_lot)")

print(p1)
ggsave("results/plots/ex4_sqft_lot_relationship.png", p1, width = 8, height = 6)

# Visualization 2: price_log10 vs lat

p2 <- ggplot(kc_train, aes(x = lat, y = price_log10)) +
  geom_point(alpha = 0.1) +
  geom_smooth(method = "lm", formula = y ~ poly(x, 2), color = "blue") +
  labs(title = "price_log10 vs lat (with polynomial fit)")

print(p2)
ggsave("results/plots/ex4_lat_relationship.png", p2, width = 8, height = 6)

# ex 4 task 2

kc_rec_new <- recipe(
  price_log10 ~ waterfront + sqft_living + sqft_lot + bedrooms + lat + date, 
  data = kc_train
) |> 
  step_dummy(all_nominal_predictors()) |> 
  step_log(sqft_lot, base = 10) |> 
  step_poly(lat, degree = 2) |> 
  step_date(date, features = "month", keep_original_cols = FALSE)

# new recipe 

print(kc_rec_new)

# Check that recipe works by prepping and baking
kc_rec_new_prepped <- kc_rec_new |> 
  prep() |> 
  bake(new_data = NULL)

print(head(kc_rec_new_prepped))

print(names(kc_rec_new_prepped))


save(kc_rec_new, file = "results/recipe/kc_rec_new.rda")

# ex 4 task 3

# Create new workflow with OLS and new recipe
ols_wkflow_new <- workflow() |> 
  add_model(ols_spec) |> 
  add_recipe(kc_rec_new)

print(ols_wkflow_new)

# Fit the workflow
ols_fit_new <- fit(ols_wkflow_new, kc_train)

print(ols_fit_new)

# Make predictions and calculate RMSE
ols_pred_new <- predict(ols_fit_new, kc_test)

ols_rmse_new <- kc_test |> 
  select(price_log10) |> 
  bind_cols(ols_pred_new) |> 
  rmse(price_log10, .pred)

print(ols_rmse_new)

# Load previous RMSE results for comparison
load("results/all_rmse.rda")

print(all_rmse)

print(ols_rmse_new$.estimate)


# Save new results
save(ols_fit_new, file = "results/fitted_models/ols_fit_new.rda")
save(ols_wkflow_new, file = "results/workflow/ols_wkflow_new.rda")

# ex 4 task 4

# Create predictions dataset
predictions_df <- kc_test |> 
  select(price, price_log10) |> 
  bind_cols(ols_pred_new) |> 
  mutate(
    # Convert predictions back to original price scale
    pred_price = 10^.pred,
    # Calculate the ratio of predicted to actual
    ratio = pred_price / price,
    # Calculate absolute percentage error
    pct_error = abs((pred_price - price) / price) * 100,
    # Check if within 25%
    within_25pct = pct_error <= 25
  )

# Calculate proportion within 25%
within_25_summary <- predictions_df |> 
  summarize(
    n_total = n(),
    n_within_25 = sum(within_25pct),
    proportion_within_25 = mean(within_25pct),
    percentage_within_25 = mean(within_25pct) * 100
  )

cat("\n--- Summary Statistics ---\n")
print(within_25_summary)

save(predictions_df, file = "results/predictions_df.rda")
save(within_25_summary, file = "results/within_25_summary.rda")