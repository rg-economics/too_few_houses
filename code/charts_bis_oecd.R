# Charts 3 and 4 rebuilt from openly licensed data (BIS house prices; OECD national accounts).
# How to run: Rscript code/charts_bis_oecd.R <data folder> <output folder>
suppressPackageStartupMessages({library(dplyr); library(tidyr); library(ggplot2); library(readr); library(scales); library(ragg)})
args <- commandArgs(trailingOnly = TRUE); data_dir <- args[1]; out_dir <- args[2]
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
source_lines <- readLines("code/charts.R")
eval(parse(text = source_lines[grep("^save_web_chart <- function", source_lines):grep("^pc <- function", source_lines)]))
# Match the font of the charts already live on rg-economics.com (Arial; Liberation Sans is its metric-identical open equivalent).
FONT <- if ("Arial" %in% systemfonts::system_fonts()$family) "Arial" else "Liberation Sans"
theme_rg <- theme_rg + theme(text = element_text(family = FONT))

# Chart 3: BIS selected residential property prices, real (deflated by CPI), quarterly averaged to complete years,
# rebased to 1970 = 100. Spain and Portugal have no series back to 1970 so are left out.
hp <- read_csv(file.path(data_dir, "bis_real_house_prices.csv"), show_col_types = FALSE) %>% filter(year >= 1970)
base <- hp %>% filter(year == 1970) %>% select(country, b = real_hp_index_2010_100)
hp <- hp %>% inner_join(base, by = "country") %>% mutate(idx = 100 * real_hp_index_2010_100 / b)
END <- 2025
last <- hp %>% filter(year == END) %>% arrange(desc(idx))
log <- c(log, sprintf("H3 real house prices %d vs 1970 (x): %s", END, paste0(last$country, " ", sprintf("%.2f", last$idx / 100), collapse = "; ")),
         sprintf("H3 2020 vs 1970: UK %.2f, Germany %.2f", hp$idx[hp$country == "UK" & hp$year == 2020] / 100, hp$idx[hp$country == "Germany" & hp$year == 2020] / 100),
         sprintf("H3 economies with series from 1970: %d", n_distinct(hp$country)))
main <- hp %>% filter(country %in% c("UK", "Germany")); oth <- hp %>% filter(!country %in% c("UK", "Germany"))
labm <- main %>% filter(year == END)
p3 <- ggplot() +
  geom_hline(yintercept = 100, colour = INK2, linewidth = 0.4) +
  geom_line(data = oth, aes(year, idx, group = country), colour = FAINT, linewidth = 0.5) +
  geom_line(data = main, aes(year, idx, colour = country), linewidth = 1.1) + geom_point(data = labm, aes(year, idx, colour = country), size = 2.5) +
  geom_text(data = labm, aes(year, idx, label = paste0(country, " ", round(idx))), hjust = -0.1, size = 4.5, colour = INK, family = FONT) +
  scale_colour_manual(values = c(UK = UK, Germany = DE)) +
  scale_x_continuous(breaks = seq(1970, 2020, 10), expand = expansion(mult = c(0.01, 0.2))) +
  labs(title = sprintf("UK house prices rose about %s-fold after inflation, the most of %d economies", round(labm$idx[labm$country == "UK"] / 100, 1), n_distinct(hp$country)),
       subtitle = sprintf("House prices adjusted for inflation, index 1970 = 100, 1970 - %d", END), x = NULL, y = NULL,
       caption = "Source: BIS selected residential property prices (real, deflated by consumer prices), annual averages.\nGrey lines: the other 14 economies with data back to 1970. RG Economics analysis.") + theme_rg
save(p3, "chart3_real_house_prices.png")

# Chart 4: investment (gross fixed capital formation) as a share of GDP, split into housing (dwellings) and
# everything else, averaged over 1995 - 2024 (the longest period all 18 economies cover).
inv <- read_csv(file.path(data_dir, "oecd_investment.csv"), show_col_types = FALSE) %>%
  mutate(housing = gfcf_dwellings / gdp, other = (gfcf_total - gfcf_dwellings) / gdp, total = gfcf_total / gdp)
P0 <- 1995; P1 <- 2024
avg <- inv %>% filter(year >= P0, year <= P1) %>% group_by(country) %>% summarise(n = n(), housing = mean(housing), other = mean(other), total = mean(total)) %>% filter(n == P1 - P0 + 1)
rk <- function(v) rank(v)
avg <- avg %>% mutate(r_total = rk(total), r_house = rk(housing), r_other = rk(other))
log <- c(log, sprintf("I4 averages %d-%d (housing, other, total; rank from lowest of %d): %s", P0, P1, nrow(avg),
                      paste0(avg$country, " ", pc(avg$housing), ", ", pc(avg$other), ", ", pc(avg$total), " (", avg$r_house, ", ", avg$r_other, ", ", avg$r_total, ")", collapse = "; ")))
uk <- avg %>% filter(country == "UK"); de <- avg %>% filter(country == "Germany")
log <- c(log, sprintf("I4 UK-Germany gap %d-%d: total %.1f pp, of which housing %.1f pp and everything else %.1f pp", P0, P1, 100 * (de$total - uk$total), 100 * (de$housing - uk$housing), 100 * (de$other - uk$other)))
yr <- inv %>% filter(country %in% c("UK", "Germany"), year %in% c(1991, 2010, 2019, 2024, 2025)) %>% select(country, year, housing, other)
log <- c(log, sprintf("I4 yearly: %s", paste0(yr$country, " ", yr$year, ": housing ", pc(yr$housing), ", other ", pc(yr$other), collapse = "; ")))
c4 <- avg %>% mutate(country = reorder(country, total)) %>% pivot_longer(c(other, housing), names_to = "part", values_to = "v") %>%
  mutate(part = factor(part, levels = c("housing", "other")))
labs4 <- avg %>% mutate(country = reorder(country, total))
top <- avg %>% slice_max(total, n = 1); top_mid <- top$other + top$housing / 2   # centre of the top bar's housing segment
p4 <- ggplot(c4, aes(v, country, fill = part)) +
  geom_col(width = 0.7) +
  geom_text(data = labs4, aes(total + 0.004, country, label = pc(total)), inherit.aes = FALSE, hjust = 0, size = 3.7, colour = INK, family = FONT) +
  annotate("text", x = 0.003, y = nrow(avg) + 0.95, label = "Everything else (machines, buildings, software, infrastructure)", hjust = 0, size = 3.9, fontface = "bold", colour = NAVY, family = FONT) +
  annotate("text", x = top_mid, y = nrow(avg) + 0.95, label = "Housing", hjust = 0.5, size = 3.9, fontface = "bold", colour = DE, family = FONT) +
  scale_fill_manual(values = c(other = NAVY, housing = DE)) +
  scale_x_continuous(labels = percent, limits = c(0, 0.31), expand = expansion(mult = c(0, 0.02))) +
  scale_y_discrete(expand = expansion(add = c(0.6, 1.5))) +
  labs(title = "The UK invests less mainly because it builds so little housing",
       subtitle = sprintf("Investment as a share of GDP, average %d - %d: housing and everything else", P0, P1), x = NULL, y = NULL,
       caption = "Source: OECD national accounts (gross fixed capital formation by asset and GDP, current prices). RG Economics analysis.") +
  theme_rg + theme(axis.text.y = element_text(colour = INK))
save(p4, "chart4_investment_share.png")
writeLines(log, file.path(out_dir, "key_numbers_bis_oecd.txt")); cat(log, sep = "\n")
