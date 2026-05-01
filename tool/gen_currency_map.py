import csv

src = r"C:\Users\walee\.cursor\projects\g-CUST-LaneCab\agent-tools\b19f1b7a-1862-475b-9b5a-eb077365be74.txt"
out = r"g:\CUST\LaneCab\lib\core\currency_country_iso_map.dart"

m = {}
with open(src, encoding="utf-8") as f:
    for row in csv.DictReader(f):
        cc = (row.get("ISO3166-1-Alpha-2") or "").strip()
        cur = (row.get("ISO4217-currency_alphabetic_code") or "").strip()
        if cc and cur and len(cc) == 2:
            m[cc] = cur

lines = [
    "// ISO 3166-1 alpha-2 -> ISO 4217 currency (from datasets/country-codes).",
    "// Regenerate with: python tool/gen_currency_map.py",
    "",
    "const Map<String, String> kIsoCountryToCurrency = {",
]
for k in sorted(m.keys()):
    lines.append(f"  '{k}': '{m[k]}',")
lines.append("};")
lines.append("")

with open(out, "w", encoding="utf-8") as f:
    f.write("\n".join(lines))

print("wrote", out, "entries", len(m))
