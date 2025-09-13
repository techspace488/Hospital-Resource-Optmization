show databases;
use hospital;
describe patients;
select * from patients;
select * from staff;
select * from supply;
SET SQL_SAFE_UPDATES=0; 
CREATE TABLE backup_patients AS SELECT * FROM patients;
CREATE TABLE new_patients AS SELECT * FROM patients;

UPDATE new_patients
SET discharge_time = admission_time
WHERE discharge_time IS NULL;

UPDATE new_patients
SET diagnosis = 'Unknown'
WHERE diagnosis IS NULL OR TRIM(diagnosis) = '';

UPDATE new_patients
SET bed_id = 'Unknown'
WHERE bed_id IS NULL OR TRIM(bed_id) = '';

SELECT * FROM new_patients
WHERE discharge_time IS NULL OR diagnosis IS NULL OR bed_id IS NULL;

-- Step 1: Backup original table
CREATE TABLE backup_staff AS SELECT * FROM staff;

CREATE TABLE new_staff AS SELECT * FROM staff;

UPDATE new_staff
SET shift = 'Night'
WHERE shift IS NULL OR TRIM(shift) = '';


SELECT * FROM new_staff WHERE shift IS NULL OR TRIM(shift) = '';


CREATE TABLE backup_supply AS SELECT * FROM supply;

CREATE TABLE new_supply AS SELECT * FROM supply;

-- Step 3: Replace NULL used_units with MEDIAN (calculated from non-null values only)
UPDATE new_supply
SET used_units = (
    SELECT AVG(used_units) FROM (
        SELECT used_units,
               ROW_NUMBER() OVER (ORDER BY used_units) AS row_num,
               COUNT(*) OVER () AS total_count
        FROM supply
        WHERE used_units IS NOT NULL
    ) sub
    WHERE row_num = FLOOR((total_count + 1) / 2)
       OR row_num = FLOOR((total_count + 2) / 2)
)
WHERE used_units IS NULL;

-- Step 4: Confirm all used_units are cleaned
SELECT * FROM new_supply WHERE used_units IS NULL OR TRIM(used_units) = '';
-- ✅ Median safely imputed for all NULLs


-- Total number of records
SELECT COUNT(*) AS total_records FROM new_patients;

-- Null value count per column
SELECT
  SUM(CASE WHEN discharge_time IS NULL OR TRIM(discharge_time) = '' THEN 1 ELSE 0 END) AS null_discharge_time,
  SUM(CASE WHEN diagnosis IS NULL OR TRIM(diagnosis) = '' THEN 1 ELSE 0 END) AS null_diagnosis,
  SUM(CASE WHEN bed_id IS NULL OR TRIM(bed_id) = '' THEN 1 ELSE 0 END) AS null_bed_id
FROM new_patients;


SET SQL_SAFE_UPDATES=1; 







-- ========== PATIENTS TABLE: wait_time_min & bed_id ==========

-- 📌 Central Tendency
SELECT 
  AVG(wait_time_min) AS mean_wait,
  AVG(bed_id) AS mean_bed
FROM patients;

-- 📌 Variance, StdDev, Range
SELECT 
  VARIANCE(wait_time_min) AS var_wait,
  STDDEV(wait_time_min) AS std_wait,
  MAX(wait_time_min) - MIN(wait_time_min) AS range_wait,
  
  VARIANCE(bed_id) AS var_bed,
  STDDEV(bed_id) AS std_bed,
  MAX(bed_id) - MIN(bed_id) AS range_bed
FROM patients;

-- 📌 Median
SELECT wait_time_min
FROM (
  SELECT wait_time_min,
         ROW_NUMBER() OVER (ORDER BY wait_time_min) AS rn,
         COUNT(*) OVER () AS total_rows
  FROM patients
) ranked
WHERE rn IN (FLOOR((total_rows + 1)/2), CEIL((total_rows + 1)/2));

SELECT bed_id
FROM (
  SELECT bed_id,
         ROW_NUMBER() OVER (ORDER BY bed_id) AS rn,
         COUNT(*) OVER () AS total_rows
  FROM patients
) ranked
WHERE rn IN (FLOOR((total_rows + 1)/2), CEIL((total_rows + 1)/2));

-- 📌 Mode
SELECT wait_time_min
FROM patients
GROUP BY wait_time_min
ORDER BY COUNT(*) DESC
LIMIT 1;

SELECT bed_id
FROM patients
GROUP BY bed_id
ORDER BY COUNT(*) DESC
LIMIT 1;

-- 📌 Skewness
SELECT (
  SUM(POWER(wait_time_min - (SELECT AVG(wait_time_min) FROM patients), 3)) /
  (COUNT(*) * POWER((SELECT STDDEV(wait_time_min) FROM patients), 3))
) AS skew_wait
FROM patients;

SELECT (
  SUM(POWER(bed_id - (SELECT AVG(bed_id) FROM patients), 3)) /
  (COUNT(*) * POWER((SELECT STDDEV(bed_id) FROM patients), 3))
) AS skew_bed
FROM patients;

-- 📌 Kurtosis
SELECT (
  SUM(POWER(wait_time_min - (SELECT AVG(wait_time_min) FROM patients), 4)) /
  (COUNT(*) * POWER((SELECT STDDEV(wait_time_min) FROM patients), 4)) - 3
) AS kurt_wait
FROM patients;

SELECT (
  SUM(POWER(bed_id - (SELECT AVG(bed_id) FROM patients), 4)) /
  (COUNT(*) * POWER((SELECT STDDEV(bed_id) FROM patients), 4)) - 3
) AS kurt_bed
FROM patients;

-- ========== STAFF TABLE: absent ==========

-- 📌 Central Tendency
SELECT 
  AVG(absent) AS mean_absent
FROM staff;

-- 📌 Variance, StdDev, Range
SELECT 
  VARIANCE(absent) AS var_absent,
  STDDEV(absent) AS std_absent,
  MAX(absent) - MIN(absent) AS range_absent
FROM staff;

-- 📌 Median
SELECT absent
FROM (
  SELECT absent,
         ROW_NUMBER() OVER (ORDER BY absent) AS rn,
         COUNT(*) OVER () AS total_rows
  FROM staff
) ranked
WHERE rn IN (FLOOR((total_rows + 1)/2), CEIL((total_rows + 1)/2));

-- 📌 Mode
SELECT absent
FROM staff
GROUP BY absent
ORDER BY COUNT(*) DESC
LIMIT 1;

-- 📌 Skewness
SELECT (
  SUM(POWER(absent - (SELECT AVG(absent) FROM staff), 3)) /
  (COUNT(*) * POWER((SELECT STDDEV(absent) FROM staff), 3))
) AS skew_absent
FROM staff;

-- 📌 Kurtosis
SELECT (
  SUM(POWER(absent - (SELECT AVG(absent) FROM staff), 4)) /
  (COUNT(*) * POWER((SELECT STDDEV(absent) FROM staff), 4)) - 3
) AS kurt_absent
FROM staff;

-- ========== SUPPLY TABLE: used_units & inventory_level ==========

-- 📌 Central Tendency
SELECT 
  AVG(used_units) AS mean_units,
  AVG(inventory_level) AS mean_inventory
FROM supply;

-- 📌 Variance, StdDev, Range
SELECT 
  VARIANCE(used_units) AS var_units,
  STDDEV(used_units) AS std_units,
  MAX(used_units) - MIN(used_units) AS range_units,

  VARIANCE(inventory_level) AS var_inventory,
  STDDEV(inventory_level) AS std_inventory,
  MAX(inventory_level) - MIN(inventory_level) AS range_inventory
FROM supply;

-- 📌 Median
SELECT used_units
FROM (
  SELECT used_units,
         ROW_NUMBER() OVER (ORDER BY used_units) AS rn,
         COUNT(*) OVER () AS total_rows
  FROM supply
) ranked
WHERE rn IN (FLOOR((total_rows + 1)/2), CEIL((total_rows + 1)/2));

SELECT inventory_level
FROM (
  SELECT inventory_level,
         ROW_NUMBER() OVER (ORDER BY inventory_level) AS rn,
         COUNT(*) OVER () AS total_rows
  FROM supply
) ranked
WHERE rn IN (FLOOR((total_rows + 1)/2), CEIL((total_rows + 1)/2));

-- 📌 Mode
SELECT used_units
FROM supply
GROUP BY used_units
ORDER BY COUNT(*) DESC
LIMIT 1;

SELECT inventory_level
FROM supply
GROUP BY inventory_level
ORDER BY COUNT(*) DESC
LIMIT 1;

-- 📌 Skewness
SELECT (
  SUM(POWER(used_units - (SELECT AVG(used_units) FROM supply), 3)) /
  (COUNT(*) * POWER((SELECT STDDEV(used_units) FROM supply), 3))
) AS skew_units
FROM supply;

SELECT (
  SUM(POWER(inventory_level - (SELECT AVG(inventory_level) FROM supply), 3)) /
  (COUNT(*) * POWER((SELECT STDDEV(inventory_level) FROM supply), 3))
) AS skew_inventory
FROM supply;

-- 📌 Kurtosis
SELECT (
  SUM(POWER(used_units - (SELECT AVG(used_units) FROM supply), 4)) /
  (COUNT(*) * POWER((SELECT STDDEV(used_units) FROM supply), 4)) - 3
) AS kurt_units
FROM supply;

SELECT (
  SUM(POWER(inventory_level - (SELECT AVG(inventory_level) FROM supply), 4)) /
  (COUNT(*) * POWER((SELECT STDDEV(inventory_level) FROM supply), 4)) - 3
) AS kurt_inventory
FROM supply;



-- Patients: Convert age to CHAR
SELECT 
  CAST(age AS CHAR) AS age_text,
  CAST(wait_time_min AS DECIMAL(10,2)) AS wait_time_clean
FROM patients;

-- Supply: Convert used_units to INT
SELECT 
  CAST(used_units AS SIGNED) AS units_integer
FROM supply;







-- IQR for used_units in supply (OUTLIERS detection only)
WITH ordered_units AS (
    SELECT used_units,
           ROW_NUMBER() OVER (ORDER BY used_units) AS rn,
           COUNT(*) OVER () AS total_rows
    FROM supply
),
iqr_values AS (
    SELECT 
        MAX(CASE WHEN rn = FLOOR(total_rows * 0.25) THEN used_units END) AS Q1,
        MAX(CASE WHEN rn = FLOOR(total_rows * 0.75) THEN used_units END) AS Q3
    FROM ordered_units
)
SELECT s.*
FROM supply s, iqr_values
WHERE s.used_units < (iqr_values.Q1 - 1.5 * (iqr_values.Q3 - iqr_values.Q1))
   OR s.used_units > (iqr_values.Q3 + 1.5 * (iqr_values.Q3 - iqr_values.Q1));



-- Example: Replace outlier used_units with median
-- Step 1: Create a temp view for Q1 and Q3

-- Step 1: Create a temp view for Q1 and Q3

UPDATE supply
SET used_units = 42  -- Use the actual value returned from Step 1
WHERE used_units < (25 - 1.5 * (75 - 25))
   OR used_units > (75 + 1.5 * (75 - 25));

-- Dummy Variable Creation (Example)
-- Patients gender
SELECT 
    gender,
    CASE WHEN gender = 'Male' THEN 1 ELSE 0 END AS is_male
FROM patients;

-- Staff shift
SELECT 
    shift,
    CASE 
        WHEN shift = 'Morning' THEN 1
        WHEN shift = 'Evening' THEN 2
        WHEN shift = 'Night' THEN 3
        ELSE 0
    END AS shift_code
FROM staff;










-- Normalize age in patients
SELECT 
  age,
  (age - (SELECT MIN(age) FROM patients)) / 
  ((SELECT MAX(age) FROM patients) - (SELECT MIN(age) FROM patients)) AS age_normalized
FROM patients;




