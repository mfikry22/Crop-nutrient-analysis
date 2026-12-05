# Crop Nutrient and Soil Data Analysis

Practice project: cleaning and analyzing real agricultural data with spreadsheets, SQL and charts.

## The question
How does fertilizer and nutrient use relate to crop yield, and where does Egypt sit compared with similar countries?


**Data:** World Bank World Development Indicators, indicators AG.CON.FERT.ZS (fertilizer consumption, kg per hectare of arable land) and AG.YLD.CREL.KG (cereal yield, kg per hectare), for Egypt, Morocco, Turkey, Spain, Brazil, India and the Netherlands, 2010-2023. The original source behind these two indicators is FAO (FAOSTAT), republished by the World Bank.

**Files:** crop_yield_fertilizer_raw-5ec45f53.csv is the untouched download (98 rows, 5 columns, full source precision); crop_yield_fertilizer_clean.csv is the cleaned panel used in the analysis (same 98 rows, short country names, values rounded to 2 decimals); queries.sql rebuilds the SQLite table from the clean CSV and runs the seven analysis queries.

## Steps
1. Export the raw data
2. Clean it in Google Sheets: missing values, units, country names
3. Load the clean file into SQL and run the queries in queries.sql
4. Chart the results
5. Write what I found in findings.md

## Status
Started December 2026. Work in progress.
