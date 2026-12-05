# Cleaning log: crop_yield_fertilizer_raw.csv -> crop_yield_fertilizer_clean.csv

Source file: `crop_yield_fertilizer_raw-5ec45f53.csv` (98 data rows + header).
Output file: `crop_yield_fertilizer_clean.csv` (98 data rows + header). No rows were dropped or added.

## Changes made

1. **Country names shortened to plain English.** `"Egypt, Arab Rep."` -> `Egypt` and `Turkiye` -> `Turkey`. Reason: the World Bank WDI long form and the Turkish endonym do not match the short English names used in the charts and in the SQL `WHERE country IN (...)` peer group. The other five names (Morocco, Spain, Brazil, India, Netherlands) were already short and are unchanged.
2. **Header quoting removed.** The raw file quoted country names that contain a comma (e.g. `"Egypt, Arab Rep."`). After step 1 no field contains a comma, so no field is quoted in the output.
3. **Column `iso3` renamed to `iso3_code`.** Reason: clearer name. Values (EGY, MAR, TUR, ESP, BRA, IND, NLD) are unchanged.
4. **Column `fertilizer_kg_per_ha_arable_land` renamed to `fertilizer_kg_per_ha`.** Reason: shorter, readable name. The unit is still kg per hectare of arable land; nothing else changed.
5. **Column `cereal_yield_kg_per_ha` kept as is.** The name already states the metric and unit.
6. **`year` forced to integer.** Reason: it is a calendar year, not a measurement. All 98 values were already whole numbers (2010-2023), so no value changed.
7. **Both measurement columns rounded to 2 decimal places** (full-precision floats in the raw file, e.g. 473.372781065089 -> 473.37). Reason: the source precision is false precision for a chart-and-SQL project; 2 decimals is well below any visible or analytical difference. This is rounding only, not a new value.
8. **Rows sorted by country, then year.** Reason: readable diff and reproducible SQL imports. Row count unchanged at 98.

## Data checks

- **No missing values.** Every one of the 98 rows x 5 columns was populated in the raw file (0 nulls, 0 empty strings). Nothing was filled, imputed, interpolated or estimated.
- **No duplicates.** 98 rows = 7 countries x 14 years; each country-year appears exactly once.
- **No invalid values.** No negative, zero or blank measurements; no outliers removed or capped.
- **One ISO3 code per country.** No country has mixed codes, and no code is shared by two countries.
- **Balance.** Every country has all 14 years (2010-2023), so every trend comparison uses the same window.

## Not done on purpose

- No unit conversion, no deflation, no per-capita normalisation.
- No outlier treatment: Morocco's 2020 yield collapse and Spain's 2023 drop are kept as published.
- No country added or removed, even though the panel mixes very different farming systems (Netherlands vs Morocco).
