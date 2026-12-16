--UNION
SELECT UNNEST([1, 1, 1, 2])
UNION 
SELECT UNNEST([1, 1, 3]);
--UNION ALL
SELECT UNNEST([1, 1, 1, 2])
UNION ALL
SELECT UNNEST([1, 1, 3]);
--INTERSECT
SELECT UNNEST([1, 1, 1, 2])
INTERSECT
SELECT UNNEST([1, 1, 3]);
--INTERSECT ALL
SELECT UNNEST([1, 1, 1, 2])
INTERSECT ALL
SELECT UNNEST([1, 1, 3]);
--EXCEPT
SELECT UNNEST([1, 1, 1, 2])
EXCEPT
SELECT UNNEST([1, 1, 3]);
--EXCEPT ALL
SELECT UNNEST([1, 1, 1, 2])
EXCEPT ALL
SELECT UNNEST([1, 1, 3]);


--create two temporary tables containing job postings from 2023 and 2024
CREATE OR REPLACE TEMP TABLE jobs_2023 AS
SELECT
    * EXCLUDE (job_id, job_posted_date) --duckdb specific
FROM 
    job_postings_fact
WHERE
    EXTRACT(YEAR FROM job_posted_date) = 2023;

CREATE OR REPLACE TEMP TABLE jobs_2024 AS
SELECT
    * EXCLUDE (job_id, job_posted_date) --duckdb specific
FROM 
    job_postings_fact
WHERE
    EXTRACT(YEAR FROM job_posted_date) = 2024;

--1. which unique job postings appeared in either 2023 or 2024?
SELECT * FROM jobs_2023
UNION
SELECT * FROM jobs_2024;

SELECT
    'jobs_2023' AS table_name,
    COUNT(*)
FROM jobs_2023
UNION
SELECT
    'jobs_2024' AS table_name,
    COUNT(*)
FROM jobs_2024;

--2. what job postings appeared across both years, counting duplicates?
SELECT * FROM jobs_2023
UNION ALL
SELECT * FROM jobs_2024;

--3. which job postings appeared in 2023 but not in 2024?
SELECT * FROM jobs_2023
EXCEPT
SELECT * FROM jobs_2024;

--which job postings from 2023 remain after subtracting matching 2024 postings, one-for-one?
SELECT * FROM jobs_2023
EXCEPT ALL
SELECT * FROM jobs_2024;

--which job postings appeared in both the years?
SELECT * FROM jobs_2023
INTERSECT
SELECT * FROM jobs_2024;

--which job postings appeared in both the years, preserving duplicate counts?
SELECT * FROM jobs_2023
INTERSECT ALL
SELECT * FROM jobs_2024;

-- SELECT
--     job_title,
--     CASE
--         WHEN job_title LIKE '%Data%' AND job_title LIKE '%Analyst%' THEN 'Data Analyst'
--         WHEN job_title LIKE '%Data%' AND job_title LIKE '%Engineer%' THEN 'Data Engineer'
--         WHEN job_title LIKE '%Data%' AND job_title LIKE '%Scientist%' THEN 'Data Scientist'
--         ELSE 'Other'
--     END AS job_title_category,
--     job_title_short
-- FROM job_postings_fact
-- ORDER BY random()
-- LIMIT 25;

--using text function lower() to clean job_title data 
WITH title_lower AS(
    SELECT
        job_title,
        LOWER(TRIM(job_title)) AS job_title_clean
    FROM job_postings_fact
)

SELECT
    job_title,
    CASE
        WHEN job_title_clean LIKE '%data%' AND job_title_clean LIKE '%analyst%' THEN 'Data Analyst'
        WHEN job_title_clean LIKE '%data%' AND job_title_clean LIKE '%engineer%' THEN 'Data Engineer'
        WHEN job_title_clean LIKE '%data%' AND job_title_clean LIKE '%scientist%' THEN 'Data Scientist'
        ELSE 'Other'
    END AS job_title_category
FROM title_lower
ORDER BY random()
LIMIT 25;