# Reads MHCLG Live Table 118 and saves England's net additional homes for each year as a simple CSV.
# How to run: python3 code/prep.py <Live Table 118 .ods file> <output CSV>
import sys, pandas as pd
src, dst = sys.argv[1], sys.argv[2]
df = pd.read_excel(src, "LT118_unrounded", header=None, engine="odf")
# Find the header row, keep the rows below it and pick out the net additions line for England.
hdr = df.index[df[1].astype(str).eq("Year")][0]
df.columns = df.iloc[hdr]; df = df.iloc[hdr+1:]
df = df[df["Components of net housing supply"].eq("Net additions")][["Year","England"]]
df.to_csv(dst, index=False); print(df.tail(5).to_string())
