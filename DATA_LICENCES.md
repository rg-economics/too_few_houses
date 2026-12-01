# Data licences

The MIT licence in `LICENSE` covers the code in this repository only. The data, and anything made from them, keep their own licences.

## Jordà-Schularick-Taylor Macrohistory Database (release 6)

- Source: https://www.macrohistory.net/database/
- Licence: Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International (CC BY-NC-SA 4.0).
- The file is not included here. `get_data.sh` downloads it from the source.
- Charts 1 and 2, `output/cross_country.csv` and the lending figures in `output/key_numbers.txt` are made from this database, so they are shared under the same CC BY-NC-SA 4.0 licence.
- Please cite: Òscar Jordà, Moritz Schularick and Alan M. Taylor (2017), "Macrofinancial History and the New Business Cycle Facts", in NBER Macroeconomics Annual 2016, volume 31, edited by Martin Eichenbaum and Jonathan A. Parker. Chicago: University of Chicago Press.

## BIS selected residential property prices (Chart 3)

- Source: Bank for International Settlements, https://data.bis.org/topics/RPP
- Terms: BIS statistics may be reused provided the BIS is cited as the source (https://www.bis.org/terms_statistics.htm).
- `data/bis_real_house_prices.csv` holds annual averages of the real (CPI-deflated) series for 16 economies. Source: BIS.

## OECD national accounts (Chart 4)

- Source: OECD, Annual GDP and components (expenditure approach), gross fixed capital formation by asset and GDP at current prices. See https://www.oecd.org/en/data/indicators/investment-by-asset.html
- Licence: OECD data are available under the Creative Commons Attribution 4.0 International licence (CC BY 4.0).
- `data/oecd_investment.csv` holds total investment, investment in dwellings and GDP for 18 economies. Source: OECD.

## MHCLG Live Table 118 and Indicators of new supply

- Source: https://www.gov.uk/government/statistical-data-sets/live-tables-on-net-supply-of-housing and https://www.gov.uk/government/statistics/housing-supply-indicators-of-new-supply-england-april-to-june-2026
- Licence: Open Government Licence v3.0 (https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
- `data/LT118.ods` is included here under that licence. Contains public sector information licensed under the Open Government Licence v3.0.

## Datta and Kulka (2025), Solving Britain's Housing Crisis

- Source: https://thinkhouse.org.uk/site/assets/files/3280/cage1125.pdf (CAGE, University of Warwick).
- No data file is included. Chart 6 uses eight rounded percentages printed on the report's Figure 27, quoted with credit to the authors.

## ONS housing affordability (Chart 7)

- Source: Office for National Statistics, Housing affordability in England and Wales: 2025, table 1c (https://www.ons.gov.uk/peoplepopulationandcommunity/housing/bulletins/housingaffordabilityinenglandandwales/2025).
- Licence: Open Government Licence v3.0. `data/ons_affordability_england.csv` holds the England row of table 1c. Contains public sector information licensed under the Open Government Licence v3.0.
