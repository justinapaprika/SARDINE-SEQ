setwd("C:/Users/justi/Documents/SardineSeq")

library(tidyverse)

fst_data <- read_table(
  "fst_22.txt",
  col_names = c("chromsome", "position", "numerator", "denominator"),
  na = "-nan") %>%
  filter(!is.na(numerator), !is.na(denominator)) %>%
  mutate(fst = numerator / denominator) %>%
  filter(fst > 0)


ggplot(fst_data, aes(x = position / 1e6, y = fst)) +
  geom_point(alpha = 0.5, size = 0.5, color = "#bf2a22") +
  theme_minimal() +
  labs(x = "Position on scaffold (Mb)", y = "FST")
