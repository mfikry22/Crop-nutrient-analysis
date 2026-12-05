-- crop-nutrient-analysis : SQL analysis
-- Run from the folder that holds crop_yield_fertilizer_clean.csv:
--   sqlite3 project.db < queries.sql
-- (or: sqlite3 :memory: < queries.sql  to run without creating a file)

.headers on
.mode csv

DROP TABLE IF EXISTS crop_fertilizer_yield;
CREATE TABLE crop_fertilizer_yield (
    country                TEXT    NOT NULL,
    iso3_code              TEXT    NOT NULL,
    year                   INTEGER NOT NULL,
    fertilizer_kg_per_ha   REAL    NOT NULL,
    cereal_yield_kg_per_ha REAL    NOT NULL,
    PRIMARY KEY (country, year)
);

-- Load the cleaned CSV (header row skipped, one row per country-year)
.import --skip 1 crop_yield_fertilizer_clean.csv crop_fertilizer_yield

.mode column
.width 14 6 6 20 20

.print ''
.print '=== Q1. Dataset coverage and sanity check ==='
SELECT COUNT(*)                     AS rows_loaded,
       COUNT(DISTINCT country)      AS countries,
       MIN(year)                    AS first_year,
       MAX(year)                    AS last_year,
       MIN(cereal_yield_kg_per_ha)  AS min_yield,
       MAX(cereal_yield_kg_per_ha)  AS max_yield
FROM crop_fertilizer_yield;

.print ''
.print '=== Q2. Fertilizer and yield trend per country, 2010 vs 2023 ==='
WITH endpoints AS (
    SELECT country,
           MAX(CASE WHEN year = 2010 THEN fertilizer_kg_per_ha END)   AS fert_2010,
           MAX(CASE WHEN year = 2023 THEN fertilizer_kg_per_ha END)   AS fert_2023,
           MAX(CASE WHEN year = 2010 THEN cereal_yield_kg_per_ha END) AS yield_2010,
           MAX(CASE WHEN year = 2023 THEN cereal_yield_kg_per_ha END) AS yield_2023
    FROM crop_fertilizer_yield
    GROUP BY country
)
SELECT country,
       ROUND(fert_2010, 1)                                    AS fert_2010,
       ROUND(fert_2023, 1)                                    AS fert_2023,
       ROUND(fert_2023 - fert_2010, 1)                        AS fert_change,
       ROUND(100.0 * (fert_2023 - fert_2010) / fert_2010, 1)  AS fert_pct_change,
       ROUND(yield_2010, 1)                                   AS yield_2010,
       ROUND(yield_2023, 1)                                   AS yield_2023,
       ROUND(100.0 * (yield_2023 - yield_2010) / yield_2010, 1) AS yield_pct_change
FROM endpoints
ORDER BY fert_pct_change DESC;

.print ''
.print '=== Q3. Biggest and smallest movers (rank by yield change, then fertilizer change) ==='
WITH endpoints AS (
    SELECT country,
           MAX(CASE WHEN year = 2010 THEN fertilizer_kg_per_ha END)   AS f0,
           MAX(CASE WHEN year = 2023 THEN fertilizer_kg_per_ha END)   AS f1,
           MAX(CASE WHEN year = 2010 THEN cereal_yield_kg_per_ha END) AS y0,
           MAX(CASE WHEN year = 2023 THEN cereal_yield_kg_per_ha END) AS y1
    FROM crop_fertilizer_yield
    GROUP BY country
)
SELECT country,
       ROUND(100.0 * (y1 - y0) / y0, 1) AS yield_pct_change,
       RANK() OVER (ORDER BY 100.0 * (y1 - y0) / y0 DESC) AS yield_rank_up,
       ROUND(100.0 * (f1 - f0) / f0, 1) AS fert_pct_change,
       RANK() OVER (ORDER BY 100.0 * (f1 - f0) / f0 DESC) AS fert_rank_up
FROM endpoints
ORDER BY yield_pct_change DESC;

.print ''
.print '=== Q4. Egypt vs peer average (Morocco, Turkey, Spain), every year ==='
WITH peers AS (
    SELECT year,
           AVG(fertilizer_kg_per_ha)   AS peer_fert,
           AVG(cereal_yield_kg_per_ha) AS peer_yield
    FROM crop_fertilizer_yield
    WHERE country IN ('Morocco', 'Turkey', 'Spain')
    GROUP BY year
)
SELECT e.year,
       ROUND(e.fertilizer_kg_per_ha, 1)   AS egypt_fert,
       ROUND(p.peer_fert, 1)              AS peer_avg_fert,
       ROUND(e.fertilizer_kg_per_ha - p.peer_fert, 1) AS fert_gap,
       ROUND(e.cereal_yield_kg_per_ha, 1) AS egypt_yield,
       ROUND(p.peer_yield, 1)             AS peer_avg_yield,
       ROUND(e.cereal_yield_kg_per_ha - p.peer_yield, 1) AS yield_gap
FROM crop_fertilizer_yield e
JOIN peers p ON p.year = e.year
WHERE e.country = 'Egypt'
ORDER BY e.year;

.print ''
.print '=== Q5. Overall relationship: Pearson r and slope, fertilizer vs cereal yield (all 98 rows) ==='
SELECT COUNT(*) AS n,
       ROUND((COUNT(*) * SUM(f * y) - SUM(f) * SUM(y)) /
             (SQRT(COUNT(*) * SUM(f * f) - SUM(f) * SUM(f)) *
              SQRT(COUNT(*) * SUM(y * y) - SUM(y) * SUM(y))), 3) AS pearson_r,
       ROUND((COUNT(*) * SUM(f * y) - SUM(f) * SUM(y)) /
             (COUNT(*) * SUM(f * f) - SUM(f) * SUM(f)), 2) AS slope_kg_yield_per_kg_fert
FROM (SELECT fertilizer_kg_per_ha AS f, cereal_yield_kg_per_ha AS y FROM crop_fertilizer_yield);

.print ''
.print '=== Q6. Relationship within each country (Pearson r over 14 years) ==='
SELECT country,
       COUNT(*) AS n,
       ROUND((COUNT(*) * SUM(f * y) - SUM(f) * SUM(y)) /
             (SQRT(COUNT(*) * SUM(f * f) - SUM(f) * SUM(f)) *
              SQRT(COUNT(*) * SUM(y * y) - SUM(y) * SUM(y))), 3) AS pearson_r
FROM (SELECT country, fertilizer_kg_per_ha AS f, cereal_yield_kg_per_ha AS y FROM crop_fertilizer_yield)
GROUP BY country
ORDER BY pearson_r DESC;

.print ''
.print '=== Q7. COVID check: change from 2019 to 2020, and 2019-2021 average vs 2017-2019 average ==='
WITH pre AS (
    SELECT country, AVG(cereal_yield_kg_per_ha) AS y1719, AVG(fertilizer_kg_per_ha) AS f1719
    FROM crop_fertilizer_yield WHERE year BETWEEN 2017 AND 2019 GROUP BY country
), covid AS (
    SELECT country, AVG(cereal_yield_kg_per_ha) AS y1921, AVG(fertilizer_kg_per_ha) AS f1921
    FROM crop_fertilizer_yield WHERE year BETWEEN 2019 AND 2021 GROUP BY country
), step AS (
    SELECT a.country,
           MAX(CASE WHEN a.year = 2019 THEN a.cereal_yield_kg_per_ha END) AS y2019,
           MAX(CASE WHEN a.year = 2020 THEN a.cereal_yield_kg_per_ha END) AS y2020,
           MAX(CASE WHEN a.year = 2019 THEN a.fertilizer_kg_per_ha END)   AS f2019,
           MAX(CASE WHEN a.year = 2020 THEN a.fertilizer_kg_per_ha END)   AS f2020
    FROM crop_fertilizer_yield a GROUP BY a.country
)
SELECT s.country,
       ROUND(100.0 * (s.y2020 - s.y2019) / s.y2019, 1) AS yield_2019_to_2020_pct,
       ROUND(100.0 * (s.f2020 - s.f2019) / s.f2019, 1) AS fert_2019_to_2020_pct,
       ROUND(100.0 * (c.y1921 - p.y1719) / p.y1719, 1) AS yield_avg_shift_pct
FROM step s
JOIN pre p   ON p.country = s.country
JOIN covid c ON c.country = s.country
ORDER BY yield_2019_to_2020_pct ASC;
