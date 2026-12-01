# Too much credit and too few homes? Builds Charts 1, 2, 5, 6 and 7 in the blog and writes out the numbers it quotes.
# Charts 3 and 4 are built by code/charts_bis_oecd.R from openly licensed BIS and OECD data.
# How to run: Rscript code/charts.R <data folder> <output folder>
suppressPackageStartupMessages({library(readxl); library(dplyr); library(tidyr); library(ggplot2); library(readr); library(scales); library(ragg)})
args <- commandArgs(trailingOnly = TRUE)
data_dir <- args[1]; out_dir <- args[2]
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

# Saves each chart twice. The main copy has no title or source line, because the website adds them
# around the image (they are saved alongside in a .caption.json file). The copy in output/standalone/
# keeps the title and source, for anyone who wants to download or share the chart on its own.
save_web_chart <- function(filename, plot, ..., bg = "white") {
  dir.create(dirname(filename), recursive = TRUE, showWarnings = FALSE)
  metadata <- list(file = basename(filename), title = plot$labels$title,
                   subtitle = plot$labels$subtitle, source = plot$labels$caption)
  jsonlite::write_json(metadata, paste0(filename, ".caption.json"), auto_unbox = TRUE, pretty = TRUE)
  standalone <- file.path(dirname(filename), "standalone", basename(filename))
  dir.create(dirname(standalone), recursive = TRUE, showWarnings = FALSE)
  ggplot2::ggsave(standalone, plot = plot, ..., bg = bg)
  artwork <- plot + ggplot2::labs(title = NULL, subtitle = NULL, caption = NULL) +
    ggplot2::theme(plot.title = ggplot2::element_blank(),
                   plot.subtitle = ggplot2::element_blank(),
                   plot.caption = ggplot2::element_blank())
  ggplot2::ggsave(filename, plot = artwork, ..., bg = bg)
}

# Chart style: navy for the UK, the lighter RG brand blue for comparisons, Arial (as on rg-economics.com; Liberation Sans
# is its metric-identical open equivalent), a black box around the plot,
# no gridlines, and labels next to the lines instead of a legend.
UK <- "#051542"; DE <- "#00A6CC"; NAVY <- "#051542"; LIGHT <- "#00A6CC"; INK <- "#000000"; INK2 <- "#4d4d4d"; PANEL <- "#f7f7f7"; BG <- "#ffffff"; FAINT <- "#d4d4d4"
FONT <- if ("Arial" %in% systemfonts::system_fonts()$family) "Arial" else "Liberation Sans"
update_geom_defaults("text", list(family = FONT)); update_geom_defaults("label", list(family = FONT))
theme_rg <- theme_classic(base_size = 15, base_family = FONT) +
  theme(plot.background = element_rect(fill = BG, colour = NA),
        panel.background = element_rect(fill = PANEL, colour = NA),
        panel.border = element_rect(fill = NA, colour = INK, linewidth = 1.3),
        panel.grid = element_blank(),
        axis.line = element_blank(),
        axis.ticks = element_line(colour = INK, linewidth = 0.7), axis.ticks.length = unit(5, "pt"),
        axis.text = element_text(colour = INK, size = 13), axis.title = element_text(colour = INK, face = "bold"),
        plot.title = element_text(face = "bold", colour = NAVY, size = 17),
        plot.subtitle = element_text(colour = INK2, size = 14), plot.caption = element_text(colour = INK2, size = 10, hjust = 0),
        legend.position = "none",
        plot.title.position = "plot", plot.caption.position = "plot", plot.margin = margin(14, 18, 10, 14))
save <- function(p, f) save_web_chart(file.path(out_dir, f), p, device = agg_png, width = 10, height = 6.25, dpi = 160, bg = BG)
log <- c()
pc <- function(x) sprintf("%.1f%%", 100 * x)

# Read the Macrohistory Database (release 6), which covers 18 advanced economies.
# Bank lending is split by who borrows: firms (tbus) or households (thh). The share going to firms is
# firms divided by firms plus households, so the two shares always add to 100%. The database also has a
# total loans series (tloans), but it is not always equal to firms plus households, so it is not used here.
all <- read_excel(file.path(data_dir, "JST.xlsx")) %>%
  mutate(bus_share = tbus / (tbus + thh), mort_share = tmort / tloans,
         bus_gdp = tbus / gdp, hh_gdp = thh / gdp, real_hp = hpnom / cpi)
jst <- all %>% filter(iso %in% c("GBR", "DEU")) %>% mutate(country = recode(iso, GBR = "UK", DEU = "Germany"))

# Compare all 18 economies on lending and save the table. (House prices and investment: see charts_bis_oecd.R.)
# In the ranks, 1 means the highest value.
xc <- all %>% group_by(iso) %>% summarise(
  firm_share_2020 = bus_share[year == 2020], firm_credit_gdp_2020 = bus_gdp[year == 2020],
  hh_credit_gdp_2020 = hh_gdp[year == 2020], mortgage_share_2020 = mort_share[year == 2020],
  .groups = "drop") %>%
  mutate(across(where(is.numeric), ~ round(.x, 4)))
write_csv(xc, file.path(out_dir, "cross_country.csv"))
rk <- function(v, i) sprintf("%d of %d", rank(-xc[[v]], na.last = "keep")[xc$iso == i], sum(!is.na(xc[[v]])))
log <- c(log,
  sprintf("X firm share 2020: UK %s (rank %s, highest first); Germany %s (rank %s); median %s",
          pc(xc$firm_share_2020[xc$iso == "GBR"]), rk("firm_share_2020", "GBR"),
          pc(xc$firm_share_2020[xc$iso == "DEU"]), rk("firm_share_2020", "DEU"), pc(median(xc$firm_share_2020, na.rm = TRUE))),
  sprintf("X firm share 2020: Switzerland %s, Norway %s, Sweden %s, Japan %s",
          pc(xc$firm_share_2020[xc$iso == "CHE"]), pc(xc$firm_share_2020[xc$iso == "NOR"]),
          pc(xc$firm_share_2020[xc$iso == "SWE"]), pc(xc$firm_share_2020[xc$iso == "JPN"])))

# Chart 1: the share of bank lending to households and firms that goes to firms, UK and Germany.
# The UK series has a break in 1975, so the 1976 share is also logged as a consistent starting point.
c1 <- jst %>% filter(year >= 1960, !is.na(bus_share))
lab1 <- c1 %>% group_by(country) %>% filter(year == max(year))
g <- function(cn, yr, v) c1[[v]][c1$country == cn & c1$year == yr]
log <- c(log,
  sprintf("C1 %s %d share to firms %s (to households %s; mortgage-secured share of all loans %s)",
          lab1$country, lab1$year, pc(lab1$bus_share), pc(1 - lab1$bus_share), pc(lab1$mort_share)),
  sprintf("C1 UK share to firms 1970 %s; 1976 (after the 1975 break) %s", pc(g("UK", 1970, "bus_share")), pc(g("UK", 1976, "bus_share"))),
  sprintf("C1 Germany 1970 share to firms %s", pc(g("Germany", 1970, "bus_share"))),
  sprintf("C1 UK bank credit to firms %s of GDP (1970) -> %s (2020); to households %s -> %s; Germany to firms %s (2020)",
          pc(g("UK", 1970, "bus_gdp")), pc(g("UK", 2020, "bus_gdp")), pc(g("UK", 1970, "hh_gdp")), pc(g("UK", 2020, "hh_gdp")),
          pc(g("Germany", 2020, "bus_gdp"))))
gap1 <- c1 %>% select(year, country, bus_share) %>% pivot_wider(names_from = country, values_from = bus_share) %>%
  filter(year >= 1975) %>% mutate(gap = Germany - UK)
log <- c(log, sprintf("C1 smallest Germany-UK gap in share to firms since 1975: %.1f percentage points (%d)",
                      100 * min(gap1$gap), gap1$year[which.min(gap1$gap)]))
# The other 16 economies are drawn as faint grey lines behind, so the UK and Germany can be seen in context.
# Only the highest in 2020 (Japan) is named.
oth1 <- all %>% filter(!iso %in% c("GBR", "DEU"), year >= 1960, !is.na(bus_share))
top1 <- oth1 %>% filter(year == 2020) %>% slice_max(bus_share, n = 1)
log <- c(log, sprintf("C1 other economies drawn: %d; highest 2020 %s %s", n_distinct(oth1$iso), top1$country, pc(top1$bus_share)))
p1 <- ggplot(c1, aes(year, bus_share, colour = country)) +
  geom_line(data = oth1, aes(group = iso), colour = FAINT, linewidth = 0.5) +
  geom_text(data = top1, aes(label = paste0(country, " ", percent(bus_share, 1))), hjust = -0.1, size = 3.8, colour = INK2) +
  geom_line(linewidth = 1) +
  geom_text(data = lab1, aes(label = paste0(country, " ", percent(bus_share, 1))), hjust = -0.1, size = 4.5, colour = INK) +
  geom_point(data = lab1, size = 2.5) +
  scale_colour_manual(values = c(UK = UK, Germany = DE)) +
  scale_y_continuous(labels = percent, limits = c(0, 0.8)) + scale_x_continuous(expand = expansion(mult = c(0.01, 0.18))) +
  labs(title = "The UK lends the smallest share to firms of 18 advanced economies",
       subtitle = "Share of bank lending to households and non-financial firms that goes to firms",
       x = NULL, y = NULL,
       caption = "Source: Jorda-Schularick-Taylor Macrohistory Database (R6), to 2020. Excludes lending to financial firms. Grey lines: the other 16 economies.\nGermany = West Germany before 1991. The UK series has a break in 1975, so part of the fall that year reflects a change in the data.\nGermany has breaks in 1980, 1990 and 1999. RG Economics analysis.") + theme_rg
save(p1, "chart1_credit_to_firms.png")

# Chart 2: bank lending to firms and to households as a share of GDP, UK and Germany.
# This shows that the UK's falling share to firms comes from household borrowing growing much faster.
c1b <- jst %>% filter(year >= 1960, !is.na(bus_gdp), !is.na(hh_gdp)) %>%
  select(year, country, Households = hh_gdp, Firms = bus_gdp) %>%
  pivot_longer(c(Households, Firms), names_to = "who", values_to = "v") %>%
  mutate(series = paste(country, tolower(who)))
lab1b <- c1b %>% group_by(series) %>% filter(year == max(year))
log <- c(log, sprintf("C2 %s %d %s of GDP", lab1b$series, lab1b$year, pc(lab1b$v)),
         sprintf("C2 Germany households 1970 %s of GDP", pc(c1b$v[c1b$series == "Germany households" & c1b$year == 1970])))
p1b <- ggplot(c1b, aes(year, v, colour = country, linetype = who, group = series)) +
  geom_line(linewidth = 1) + geom_point(data = lab1b, size = 2.5) +
  geom_text(data = lab1b, aes(label = paste0(series, " ", percent(v, 1))), hjust = -0.08, size = 4.2, colour = INK) +
  scale_colour_manual(values = c(UK = UK, Germany = DE)) +
  scale_linetype_manual(values = c(Households = "solid", Firms = "22")) +
  scale_y_continuous(labels = percent, limits = c(0, NA)) + scale_x_continuous(breaks = seq(1960, 2020, 20), expand = expansion(mult = c(0.01, 0.4))) +
  labs(title = "UK lending to firms grew, but lending to households grew far faster",
       subtitle = "Bank lending to households and to non-financial firms, % of GDP",
       x = NULL, y = NULL,
       caption = "Source: Jorda-Schularick-Taylor Macrohistory Database (R6), to 2020. Solid lines: households; dashed lines: firms.\nGermany = West Germany before 1991. Series breaks: UK 1975; Germany 1980, 1990, 1999. RG Economics analysis.") + theme_rg
save(p1b, "chart2_credit_to_gdp.png")

# Chart 5: net additional homes in England each year.
# Live Table 118 (November 2026 edition) includes the final 2025-26 figure.
na <- read_csv(file.path(out_dir, "net_additions.csv"), show_col_types = FALSE) %>%
  transmute(year = Year, homes = as.numeric(England))
stopifnot(!anyNA(na$homes))
log <- c(log, sprintf("C5 peak %s %s; 2021-22 %s; 2022-23 %s; 2023-24 %s; 2024-25 %s; 2025-26 %s",
  na$year[which.max(na$homes)], comma(max(na$homes)), comma(na$homes[na$year == "2021-22"]), comma(na$homes[na$year == "2022-23"]),
  comma(na$homes[na$year == "2023-24"]), comma(na$homes[na$year == "2024-25"]), comma(na$homes[na$year == "2025-26"])))
p4 <- ggplot(na, aes(year, homes)) +
  geom_col(width = 0.8, fill = UK) +
  annotate("segment", x = nrow(na) - 1.5, xend = nrow(na) + 0.5, y = 300000, yend = 300000, linetype = "dashed", colour = INK2) +
  annotate("text", x = nrow(na) + 0.5, y = 330000, label = "1.5m target implied ~300,000 a year;\nnow needs close to 400,000", hjust = 1, size = 3.8, colour = INK2) +
  scale_y_continuous(labels = comma, limits = c(0, 360000), expand = c(0, 0)) +
  scale_x_discrete() +
  labs(title = "Housing supply in England has fallen since 2021-22",
       subtitle = "Net additional dwellings, England, financial years",
       x = NULL, y = NULL,
       caption = "Source: MHCLG Live Table 118 (November 2026).") + theme_rg +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1, size = 9))
save(p4, "chart5_net_additions.png")

# Chart 6: where new homes were built compared with where people want to live, from Datta and Kulka (2025).
# New builds are homes registered with the NHBC in projects started from 2010 to 2020. Unmet demand is the
# report's modelled housing gap for 2014. The underlying data are not published, so the values are the
# rounded labels printed on the report's Figure 27 (page 31). The 2019 to 2024 gap in its Figure 19
# (50.5%, 28%, 16% and 6%) rounds to the same numbers.
lv <- c("Densification\n(inner parts of larger towns and cities)", "Urban extension\n(edges of larger towns and cities)",
        "Small town extension", "New rural development")
k <- tibble(type = factor(rep(lv, 2), levels = rev(lv)),
            measure = factor(rep(c("gap", "built"), each = 4), levels = c("built", "gap")),
            value = c(0.50, 0.28, 0.16, 0.06, 0.29, 0.40, 0.19, 0.12)) %>%
  mutate(label = paste0(percent(value, 1), ifelse(measure == "gap", " of unmet demand", " of new builds")))
log <- c(log, "C6 Datta & Kulka Fig 27: gap (2014) densification 50%, urban ext 28%, small town 16%, rural 6%; builds (2010-20) 29%, 40%, 19%, 12%")
p5 <- ggplot(k, aes(value, type, fill = measure)) +
  geom_col(position = position_dodge(width = 0.8), width = 0.75) +
  geom_text(aes(label = label), position = position_dodge(width = 0.8), hjust = -0.05, size = 3.9, colour = INK) +
  scale_fill_manual(values = c(gap = DE, built = UK)) +
  scale_x_continuous(labels = percent, limits = c(0, 0.85), breaks = seq(0, 0.5, 0.1), expand = c(0, 0)) +
  labs(title = "Half the unmet demand is inside larger towns and cities",
       subtitle = "Share of unmet housing demand and of new builds by type of location, Great Britain",
       x = NULL, y = NULL,
       caption = "Source: Datta & Kulka (2025), Solving Britain's Housing Crisis, CAGE/Warwick, Figure 27. New builds are NHBC-registered projects started\n2010 - 2020; unmet demand is the report's modelled 2014 housing gap from Rightmove searches and listings. Larger = over 20,000 people.") +
  theme_rg
save(p5, "chart6_where_homes_are_built.png")

# Chart 7: median house price divided by median annual earnings for full-time workers, England, 1997 to 2025.
# The data are copied from table 1c of the ONS workbook "House price to workplace-based earnings ratio"
# (Housing affordability in England and Wales: 2025) into data/ons_affordability_england.csv.
af <- read_csv(file.path(data_dir, "ons_affordability_england.csv"), show_col_types = FALSE)
log <- c(log, sprintf("C7 England price to earnings ratio 1997 %.2f; 2002 %.2f; peak %.2f (%d); 2025 %.2f",
  af$ratio[af$year == 1997], af$ratio[af$year == 2002], max(af$ratio), af$year[which.max(af$ratio)], af$ratio[af$year == 2025]))
lab7 <- af %>% filter(year %in% c(1997, af$year[which.max(af$ratio)], max(year))) %>% mutate(h = c(0, 0.5, 0.9))
p7 <- ggplot(af, aes(year, ratio)) +
  geom_line(linewidth = 1, colour = UK) + geom_point(data = lab7, size = 2.5, colour = UK) +
  geom_text(data = lab7, aes(label = sprintf("%d: %.1f", year, ratio), hjust = h), vjust = -1.1, size = 4.5, colour = INK) +
  scale_y_continuous(limits = c(0, 11), breaks = seq(0, 10, 2), expand = c(0, 0)) +
  scale_x_continuous(breaks = seq(1997, 2025, 4), expand = expansion(mult = c(0.03, 0.05))) +
  labs(title = "A typical home now costs 7.6 times typical earnings, up from 3.5 in 1997",
       subtitle = "Median house price divided by median annual earnings of full-time workers, England",
       x = NULL, y = NULL,
       caption = "Source: ONS, Housing affordability in England and Wales: 2025, table 1c.\nEarnings are workplace-based gross annual earnings. RG Economics analysis.") +
  theme_rg
save(p7, "chart7_affordability.png")

writeLines(log, file.path(out_dir, "key_numbers.txt")); cat(log, sep = "\n")
