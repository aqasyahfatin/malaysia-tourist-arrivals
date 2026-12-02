# =============================================================
# OSEMN - Part 1: OBTAIN + SCRUB
# Project: Predicting & Exploring Foreign Tourist Arrivals to Malaysia
# Data: data.gov.my - Monthly Foreign Tourist Arrivals by Nationality & Sex
# Input : data/raw/arrivals.csv
# Output: data/processed/cleaned_arrivals.csv
#
# Run from the REPO ROOT:  Rscript scripts/01_obtain_scrub.R
# (or open the folder as an RStudio project / setwd() to the repo root)
# =============================================================

# Month abbreviations (Jan, Feb, ...) must be English for the date steps
Sys.setlocale("LC_TIME", "C")

raw_path   <- "data/raw/arrivals.csv"
clean_path <- "data/processed/cleaned_arrivals.csv"

if (!file.exists(raw_path)) {
  stop("Cannot find ", raw_path, ". Download the CSV from data.gov.my ",
       "(see data/raw/README.md) and run this script from the repo root.")
}

# ---------- O: OBTAIN ----------
# Download the monthly foreign tourist arrivals CSV from data.gov.my
# and save it as data/raw/arrivals.csv
arrivals <- read.csv(raw_path)

# Check column names (date, country, arrivals, arrivals_male, arrivals_female)
names(arrivals)

# View the first few rows
head(arrivals)

# ---------- S: SCRUB ----------

# Converting to Date type
arrivals$date <- as.Date(arrivals$date)

# Format from "date" to "month-year" (e.g. Jan-2020)
arrivals$month_year <- format(arrivals$date, "%b-%Y")

head(arrivals[, c("date", "month_year")])

# Ordered factor based on unique month-year order in date so it is chronological
arrivals$month_year <- factor(arrivals$month_year,
                              levels = unique(arrivals[order(arrivals$date), "month_year"]),
                              ordered = TRUE)

# Remove 'date' column
arrivals$date <- NULL

# Reorder columns to bring 'month_year' to the front
arrivals <- arrivals[, c("month_year",
                         setdiff(names(arrivals), "month_year"))]

# Remove rows with country code XXX (stateless individuals & refugees)
# and rows that contain "ALL" (overall totals - would double count)
arrivals <- arrivals[!arrivals$country %in% c("XXX", "ALL"), ]

# --- Check 1: missing values ---
missing_values <- colSums(is.na(arrivals))
missing_values

# Total number of missing values in the entire dataset
missing_values_total <- sum(is.na(arrivals))

# Missing values per column
missing_values_per_column <- colSums(is.na(arrivals))

cat("Total missing values:", missing_values_total, "\n")
cat("Missing values per column:\n")
print(missing_values_per_column)

# --- Check 2: duplicate rows ---
duplicates <- duplicated(arrivals)
duplicates_count <- sum(duplicates)
duplicate_rows <- arrivals[duplicates, ]

cat("Total duplicate rows:", duplicates_count, "\n")
cat("Duplicate rows:\n")
print(duplicate_rows)

# --- Check 3: invalid (negative) values ---
invalid_arrivals        <- arrivals[arrivals$arrivals < 0, ]
invalid_arrivals_male   <- arrivals[arrivals$arrivals_male < 0, ]
invalid_arrivals_female <- arrivals[arrivals$arrivals_female < 0, ]

# Combine all invalid rows into one dataframe
invalid_rows <- rbind(invalid_arrivals, invalid_arrivals_male, invalid_arrivals_female)

cat("Invalid rows (negative values) in arrivals, arrivals_male, or arrivals_female:\n")
print(invalid_rows)

# Count the number of invalid values in each column
invalid_count_arrivals <- sum(arrivals$arrivals < 0)
invalid_count_male     <- sum(arrivals$arrivals_male < 0)
invalid_count_female   <- sum(arrivals$arrivals_female < 0)

cat("Invalid values in 'arrivals':", invalid_count_arrivals, "\n")
cat("Invalid values in 'arrivals_male':", invalid_count_male, "\n")
cat("Invalid values in 'arrivals_female':", invalid_count_female, "\n")

# Check the structure of the 'arrivals' dataset
# (slides show: 12934 obs. of 5 variables, month_year = Ord.factor w/ 58 levels)
str(arrivals)

# Save the cleaned dataset as a CSV file
dir.create(dirname(clean_path), showWarnings = FALSE, recursive = TRUE)
write.csv(arrivals, clean_path, row.names = FALSE)
cat("Saved:", clean_path, "\n")
