"""Downloads the BIS and OECD data behind Charts 3 and 4 and saves them as tidy CSVs in data/.

How to run: python3 code/get_bis_oecd.py data

- BIS selected residential property prices (real, CPI-deflated, index 2010 = 100), averaged to calendar
  years using complete years only -> data/bis_real_house_prices.csv
- OECD national accounts: gross fixed capital formation (total and dwellings) and GDP at current prices,
  national currency -> data/oecd_investment.csv
"""
import csv, io, statistics, sys, urllib.request, zipfile
from collections import defaultdict

out = sys.argv[1] if len(sys.argv) > 1 else "data"
ISO2 = {'AU': 'Australia', 'BE': 'Belgium', 'CA': 'Canada', 'CH': 'Switzerland', 'DE': 'Germany', 'DK': 'Denmark',
        'ES': 'Spain', 'FI': 'Finland', 'FR': 'France', 'GB': 'UK', 'IE': 'Ireland', 'IT': 'Italy', 'JP': 'Japan',
        'NL': 'Netherlands', 'NO': 'Norway', 'PT': 'Portugal', 'SE': 'Sweden', 'US': 'USA'}
ISO3 = {'AUS': 'Australia', 'BEL': 'Belgium', 'CAN': 'Canada', 'CHE': 'Switzerland', 'DEU': 'Germany', 'DNK': 'Denmark',
        'ESP': 'Spain', 'FIN': 'Finland', 'FRA': 'France', 'GBR': 'UK', 'IRL': 'Ireland', 'ITA': 'Italy', 'JPN': 'Japan',
        'NLD': 'Netherlands', 'NOR': 'Norway', 'PRT': 'Portugal', 'SWE': 'Sweden', 'USA': 'USA'}


def get(url):
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 (rg-economics data script)", "Accept": "*/*"})
    with urllib.request.urlopen(req, timeout=180) as r:
        return r.read()


# BIS house prices
z = zipfile.ZipFile(io.BytesIO(get("https://data.bis.org/static/bulk/WS_SPP_csv_flat.zip")))
rows = csv.DictReader(io.TextIOWrapper(z.open(z.namelist()[0]), encoding="utf-8"))
q = defaultdict(lambda: defaultdict(list))
for r in rows:
    if r['VALUE:Value'].startswith('R') and r['UNIT_MEASURE:Unit of measure'].startswith('628') and r['OBS_VALUE:Observation Value']:
        a = r['REF_AREA:Reference area'].split(':')[0]
        if a in ISO2:
            q[a][int(r['TIME_PERIOD:Time period or range'][:4])].append(float(r['OBS_VALUE:Observation Value']))
with open(f"{out}/bis_real_house_prices.csv", "w", newline="") as f:
    w = csv.writer(f); w.writerow(['country', 'year', 'real_hp_index_2010_100'])
    for a in sorted(q):
        for y in sorted(q[a]):
            if len(q[a][y]) == 4:
                w.writerow([ISO2[a], y, round(statistics.mean(q[a][y]), 3)])

# OECD investment by asset and GDP (SDMX API, CSV format)
C = "+".join(ISO3)
base = "https://sdmx.oecd.org/public/rest/data/"
gfcf = base + f"OECD.SDD.NAD,DSD_NAMAIN10@DF_TABLE1_EXPENDITURE_GFCF_ASSET,2.0/A.{C}.S1.S1.P51G.N11G+N111G._T._Z.XDC.V.N.T0102?startPeriod=1970&format=csv"
gdpu = base + f"OECD.SDD.NAD,DSD_NAMAIN10@DF_TABLE1_EXPENDITURE,2.0/A.{C}.S1.S1.B1GQ._Z._Z._Z.XDC.V.N.T0102?startPeriod=1970&format=csv"
g = {(r['REF_AREA'], int(r['TIME_PERIOD'])): float(r['OBS_VALUE'])
     for r in csv.DictReader(io.StringIO(get(gdpu).decode())) if r['OBS_VALUE']}
a = {(r['REF_AREA'], r['INSTR_ASSET'], int(r['TIME_PERIOD'])): float(r['OBS_VALUE'])
     for r in csv.DictReader(io.StringIO(get(gfcf).decode())) if r['OBS_VALUE']}
with open(f"{out}/oecd_investment.csv", "w", newline="") as f:
    w = csv.writer(f); w.writerow(['country', 'iso3', 'year', 'gfcf_total', 'gfcf_dwellings', 'gdp', 'unit'])
    for c in sorted(ISO3):
        for y in range(1970, 2026):
            if (c, 'N11G', y) in a and (c, 'N111G', y) in a and (c, y) in g:
                w.writerow([ISO3[c], c, y, a[(c, 'N11G', y)], a[(c, 'N111G', y)], g[(c, y)], 'national currency, millions, current prices'])
print("Saved bis_real_house_prices.csv and oecd_investment.csv to", out)
