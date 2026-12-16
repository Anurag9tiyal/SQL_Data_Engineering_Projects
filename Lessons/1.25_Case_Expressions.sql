--Bucketing Data
--<25 = Low
--25-50 = Medium
-->50 = High
SELECT
    job_title_short,
    salary_hour_avg,
    CASE
        WHEN salary_hour_avg < 25 THEN 'Low'
        WHEN salary_hour_avg <50 THEN 'Medium'
        ELSE 'High'
    END AS salary_category
FROM job_postings_fact
WHERE salary_hour_avg IS NOT NULL
LIMIT 25;

--handling Null values 
--filter NULL salary values
SELECT
    job_title_short,
    salary_hour_avg,
    CASE
        WHEN salary_hour_avg IS NULL THEN 'Mising'
        WHEN salary_hour_avg < 25 THEN 'Low'
        WHEN salary_hour_avg <50 THEN 'Medium'
        ELSE 'High'
    END AS salary_category
FROM job_postings_fact
LIMIT 25;

--Categorizing Categorical values
--classify job_title column values as:
    --Data Analyst
    --Data Engineer
    --Data Scientist 
SELECT
    job_title,
    CASE
        WHEN job_title LIKE '%Data%' AND job_title LIKE '%Analyst%' THEN 'Data Analyst'
        WHEN job_title LIKE '%Data%' AND job_title LIKE '%Engineer%' THEN 'Data Engineer'
        WHEN job_title LIKE '%Data%' AND job_title LIKE '%Scientist%' THEN 'Data Scientist'
        ELSE 'Other'
    END AS job_title_category,
    job_title_short
FROM job_postings_fact
ORDER BY random()
LIMIT 25;

--Conditional Aggregation
--Calculate Median Salaries for Different Buckets
--< $100k
-->= $100k
SELECT
    job_title_short,
    COUNT(*) AS total_postings,
    MEDIAN(
        CASE
            WHEN salary_year_avg < 100_000 THEN salary_year_avg
            --ELSE NULL is implicit
        END
    ) AS median_low_salary,
    MEDIAN(
        CASE
            WHEN salary_year_avg >= 100_000 THEN salary_year_avg
        END
    ) AS median_high_salary,
FROM job_postings_fact
WHERE salary_year_avg IS NOT NULL
GROUP BY job_title_short;

--Final Example Conditional Calculation
--Compute a standardized salary using yearly salary and adjusted hourly salary (e.g. 2080 hours/year)
--there are typically 2080 working hours in a year.
--Categorize salaries into tiers of:
    --<75K 'Low'
    --75-150k 'Medium'
    -->=150k 'High'

-- Solution:
-- 1. first we calculate a standardized salary by using a case expression in such a what that its value is salary_year_avg if it is mentioned and if it is null then we will calculate the standardized_salary from salary_hour_avg by multiplying it by 2080 to find the yearly salary.
-- 2. Now we will create a CTE with this 
-- 3. Now we will  bucket the standardized_salary into categories of low medium or high using another case expression by using the CTE we created previously

WITH salaries AS(
    SELECT
        job_title_short,
        salary_hour_avg,
        salary_year_avg,
        CASE
            WHEN salary_year_avg IS NOT NULL THEN salary_year_avg
            WHEN salary_hour_avg IS NOT NULL THEN salary_hour_avg * 2080
        END AS standardized_salary
    FROM job_postings_fact
)
SELECT
    *,
    CASE
        WHEN standardized_salary IS NULL THEN 'Missing'
        WHEN standardized_salary < 75_000 THEN 'Low'
        WHEN standardized_salary < 150_000 THEN 'Medium'
        ELSE 'High'
    END AS salary_bucket
FROM salaries
LIMIT 10;