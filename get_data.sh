#!/usr/bin/env bash
# Downloads the Jordà-Schularick-Taylor Macrohistory Database (release 6) into the data folder.
# The file is not included in this repository because of its licence (see DATA_LICENCES.md).
set -euo pipefail
mkdir -p data
curl -L -o data/JST.xlsx "https://www.macrohistory.net/app/download/9834512569/JSTdatasetR6.xlsx?t=1763503850"
