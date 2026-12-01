# Too much credit and too few homes?

This repository holds the data, code and charts behind the RG Economics blog post "Too much credit and too few homes?" ([read the blog](https://www.rg-economics.com/too-much-credit-and-too-few-homes)). It is Part 1 of our Housing Series.

The blog tests a popular claim: that British money gets sucked into property rather than into the machines, buildings and software that make workers more productive. It works through seven charts:

1. Where UK bank lending goes: to households or to firms, compared with 16 other advanced economies (Charts 1 and 2).
2. How far house prices have risen after inflation in the UK, Germany and 14 other economies (Chart 3).
3. How much the UK invests compared with 17 other advanced economies, split into housing and everything else (Chart 4).
4. How many homes England actually builds (Chart 5).
5. Whether new homes are built where people want to live (Chart 6).
6. How far house prices have pulled away from earnings in England since 1997 (Chart 7).

## How to run it

You need R (with the packages readxl, dplyr, tidyr, ggplot2, readr, scales, ragg, jsonlite and systemfonts) and Python 3 (with pandas and odfpy). The charts use Arial, or Liberation Sans if Arial isn't installed. Then, from the top folder:

```bash
./get_data.sh                                              # downloads the Macrohistory Database (Charts 1 and 2)
python3 code/get_bis_oecd.py data                          # optional: re-downloads the BIS and OECD data (Charts 3 and 4)
python3 code/prep.py data/LT118.ods output/net_additions.csv
Rscript code/charts.R data output                          # Charts 1, 2, 5, 6 and 7
Rscript code/charts_bis_oecd.R data output                 # Charts 3 and 4
```

## How it works

- `get_data.sh` downloads the Jordà-Schularick-Taylor Macrohistory Database (release 6). It covers 18 advanced economies to 2020 and isn't stored here because of its licence.
- `code/get_bis_oecd.py` downloads BIS house prices and OECD investment and GDP and saves them as `data/bis_real_house_prices.csv` and `data/oecd_investment.csv`. Both files are already included, so you only need to run it to refresh the data.
- `code/prep.py` reads MHCLG Live Table 118 (in `data/`) and saves England's net additional homes for each year as a simple CSV.
- `code/charts.R`:
  - **Lending (Charts 1 and 2).** It splits bank lending by who borrows and works out the share going to firms. That's business loans divided by business plus household loans, so the two shares add up to 100%. Lending to financial firms isn't in the data. Chart 2 shows lending to each as a share of GDP.
  - **Housebuilding (Chart 5).** It charts net additional homes from Live Table 118 (November 2026 edition, which includes the final 2025/26 figure).
  - **Location (Chart 6).** It uses the eight percentages printed on Figure 27 of Datta and Kulka (2025).
  - **Affordability (Chart 7).** It charts the ONS ratio of median house price to median full-time earnings for England, copied from table 1c of the 2025 release into `data/ons_affordability_england.csv`.
- `code/charts_bis_oecd.R`:
  - **House prices (Chart 3).** It uses the BIS real (inflation-adjusted) house price series, averages each complete year and sets 1970 to 100. Spain and Portugal have no series back to 1970 so are left out.
  - **Investment (Chart 4).** It divides total investment and investment in dwellings by GDP and averages them over 1995 to 2024, the longest period all 18 economies cover. "Everything else" is total investment minus dwellings.

## Outputs

All outputs are written to `output/`:

| File | What it is |
| --- | --- |
| `chart1_credit_to_firms.png` to `chart7_affordability.png` | The seven charts as they appear on the website. The title, subtitle and source for each are in the matching `.caption.json` file. |
| `standalone/` | The same charts with their titles and sources, for downloading or sharing |
| `key_numbers.txt` | The numbers quoted in the blog from Charts 1, 2, 5, 6 and 7 |
| `key_numbers_bis_oecd.txt` | The numbers quoted in the blog from Charts 3 and 4 |
| `cross_country.csv` | All 18 economies compared on lending |
| `net_additions.csv` | England's net additional homes by year |

## Main limitations

- **The lending data stop in 2020.** The house price and investment data run to 2025 and 2024.
- **"Everything else" in Chart 4 includes government investment** as well as investment by firms.
- **Germany is not a typical comparator.** It has one of the highest shares of lending to firms and the smallest rise in house prices of the 16 economies with data back to 1970.
- **The lending series have breaks.** Germany means West Germany before 1991. There are also breaks in 1975 for the UK and in 1980, 1990 and 1999 for Germany.
- **Housebuilding figures cover England only,** whilst the other data cover the whole UK.
- **Chart 6 uses rounded values read from a published figure.** The build data cover homes registered with the NHBC, which is most but not all new homes.
- **These charts show a pattern, not proof of cause.** A shortage of homes pushes prices up, and bigger mortgages then follow higher prices, so cause and effect run both ways.

## Licences

The code is released under the MIT licence (see `LICENSE`). The data keep their own licences (see `DATA_LICENCES.md`). Anything made from the Macrohistory Database, which means Charts 1 and 2 and `cross_country.csv`, is shared under CC BY-NC-SA 4.0.

RG Economics Ltd, https://www.rg-economics.com
