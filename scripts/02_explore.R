# =============================================================
# OSEMN - Part 1: EXPLORE
# Project: Predicting & Exploring Foreign Tourist Arrivals to Malaysia
# Input : data/processed/cleaned_arrivals.csv  (from 01_obtain_scrub.R)
# Output: figures/*.png
#
# Run from the REPO ROOT:  Rscript scripts/02_explore.R
# =============================================================

# install.packages(c("ggplot2", "dplyr", "scales"))   # first time only
library(ggplot2)
library(dplyr)
library(scales)

Sys.setlocale("LC_TIME", "C")   # English month abbreviations

clean_path <- "data/processed/cleaned_arrivals.csv"
fig_dir    <- "figures"
if (!file.exists(clean_path)) stop("Run scripts/01_obtain_scrub.R first.")
dir.create(fig_dir, showWarnings = FALSE, recursive = TRUE)

# ---------- Import + set variables for easier access ----------
data_arrivals <- read.csv(clean_path)

male_arrivals   <- data_arrivals$arrivals_male
female_arrivals <- data_arrivals$arrivals_female
months          <- data_arrivals$month_year
countries       <- data_arrivals$country
arrivals        <- data_arrivals$arrivals

# ---------- Structure & summary ----------
str(data_arrivals)      # report: 12934 obs. of 5 variables
dim(data_arrivals)      # report: 12934 5
head(data_arrivals)
summary(data_arrivals)

# ---------- Standard deviation ----------
sd(arrivals)            # report: 67749.85
sd(male_arrivals)       # report: 37999.61
sd(female_arrivals)     # report: 29925.51

# ---------- Scatter plots ----------
png(file.path(fig_dir, "scatter_male_female.png"), 800, 800)
pairs(data.frame(male_arrivals, female_arrivals)); dev.off()
png(file.path(fig_dir, "scatter_total_male.png"), 800, 800)
pairs(data.frame(arrivals, male_arrivals)); dev.off()
png(file.path(fig_dir, "scatter_total_female.png"), 800, 800)
pairs(data.frame(arrivals, female_arrivals)); dev.off()

# ---------- Correlation ----------
cor(data.frame(male_arrivals, female_arrivals))   # report: 0.9895441
cor(data.frame(arrivals, male_arrivals))          # report: 0.9979686
cor(data.frame(arrivals, female_arrivals))        # report: 0.9967225

# ---------- Line graph of number of arrivals ----------
plot_frame <- data.frame(Month = as.Date(paste0("01-", months), format = "%d-%b-%Y"),
                         Arrivals = arrivals)

p_line <- ggplot(plot_frame, aes(x = Month, y = Arrivals)) +
  geom_smooth(method = "loess", span = 0.3, color = "orange", se = FALSE) +
  scale_x_date(date_labels = "%b-%Y", date_breaks = "6 months",
               limits = as.Date(c("2020-01-01", "2024-10-01"))) +
  labs(title = "Foreign Arrivals by Month in Malaysia",
       x = "Month-Year", y = "Arrivals",
       caption = "Source: Immigration Department of Malaysia") +
  theme_minimal()
print(p_line)
ggsave(file.path(fig_dir, "line_arrivals_by_month.png"), p_line, width = 10, height = 5, dpi = 150)

# ---------- Box plot (log of arrivals per month) ----------
# log(0) = -Inf, so zero-arrival rows are dropped for the box plot only
plot_normal <- data.frame(Month = months, Arrivals = log(arrivals))
plot_normal <- plot_normal[is.finite(plot_normal$Arrivals), ]
plot_normal$Month <- factor(plot_normal$Month, levels = unique(months))

png(file.path(fig_dir, "boxplot_arrivals_by_month.png"), 1400, 700)
boxplot(Arrivals ~ Month, data = plot_normal,
        main = "Foreign Arrivals in Malaysia",
        xlab = "Month-Year",
        ylab = "Arrivals (log)",
        col = "coral",
        outline = FALSE,
        las = 2, cex.axis = 0.6)
dev.off()

# ---------- Top 10 countries by arrivals ----------
# ("ALL" totals were already removed in 01_obtain_scrub.R)
country_summary <- data_arrivals %>%
  group_by(country) %>%
  summarise(total_arrivals = sum(arrivals, na.rm = TRUE)) %>%
  arrange(desc(total_arrivals))

top10 <- head(country_summary, 10)
print(top10)

p_top10 <- ggplot(top10, aes(x = reorder(country, total_arrivals), y = total_arrivals)) +
  geom_col(fill = "coral") +
  coord_flip() +
  scale_y_continuous(labels = label_number(big.mark = ",", accuracy = 1)) +
  labs(title = "Top 10 Countries by Foreign Tourist Arrivals",
       x = "Name of Country", y = "Total Arrivals") +
  theme_minimal()
print(p_top10)
ggsave(file.path(fig_dir, "top10_countries.png"), p_top10, width = 8, height = 5, dpi = 150)

# ---------- Stacked bar chart: total arrivals by year and country ----------
data_arrivals$year <- sub(".*-", "", data_arrivals$month_year)
summary_all_countries <- aggregate(arrivals ~ year + country, data = data_arrivals, sum)
names(summary_all_countries)[3] <- "total_arrivals"

p_stack <- ggplot(summary_all_countries, aes(x = year, y = total_arrivals, fill = country)) +
  geom_bar(stat = "identity") +
  scale_y_continuous(labels = comma) +
  labs(title = "Stacked Bar Chart: Total Arrivals by Year and Country",
       x = "Year", y = "Total Arrivals") +
  theme_minimal(base_size = 12) +
  theme(legend.position = "none")    # ~220 countries: legend would fill the plot
print(p_stack)
ggsave(file.path(fig_dir, "stacked_bar_year_country.png"), p_stack, width = 9, height = 6, dpi = 150)

# ---------- Top 50 countries per year (log scale bar chart) ----------
plot_top_50_arrivals <- function(data, target_year) {

  # Extract year from month_year
  data$year <- sub(".*-", "", data$month_year)

  # Filter for targeted year + valid arrival values
  filtered_data <- subset(data, year == target_year & !is.na(arrivals) &
                            arrivals > 0 & country != "ALL")

  # Summarise total arrivals by country
  summary_data <- aggregate(arrivals ~ country, data = filtered_data, sum)
  names(summary_data)[2] <- "total_arrivals"

  # Top 50 countries (head() avoids NA rows if fewer than 50 countries)
  top_50_indices   <- head(order(summary_data$total_arrivals, decreasing = TRUE), 50)
  top_50_countries <- summary_data[top_50_indices, ]

  ggplot(top_50_countries,
         aes(x = reorder(country, total_arrivals),
             y = log(total_arrivals), fill = country)) +
    geom_bar(stat = "identity", show.legend = FALSE) +
    scale_y_continuous(labels = comma) +
    labs(title = paste("Top 50 Countries with Total Arrivals in", target_year, "(Log Scale)"),
         x = "Country", y = "Log of Total Arrivals") +
    theme_minimal(base_size = 16) +
    theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1))
}

# Inside a script, ggplot objects must be print()-ed to show up in a loop
for (yr in c("2020", "2021", "2022", "2023", "2024")) {
  p_year <- plot_top_50_arrivals(data_arrivals, yr)
  print(p_year)
  ggsave(file.path(fig_dir, paste0("top50_countries_", yr, ".png")),
         p_year, width = 14, height = 7, dpi = 120)
}

cat("Explore step done. Figures saved in", fig_dir, "\n")
