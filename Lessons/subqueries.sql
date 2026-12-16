--subqueries
SELECT *
FROM (
        SELECT *
        FROM job_postings_fact
        WHERE salary_hour_avg IS NOT NULL
            OR salary_year_avg IS NOT NULL
    )
LIMIT 10;
WITH valid_salaries AS(
    SELECT *
    FROM job_postings_fact
    WHERE salary_hour_avg IS NOT NULL
        OR salary_year_avg IS NOT NULL
)
SELECT *
FROM valid_salaries;
--Using subqueries in SELECT STATEMENT
--show each job salary next to overall market median 
SELECT job_title_short,
    salary_year_avg,
    (
        SELECT MEDIAN(salary_year_avg)
        FROM job_postings_fact
    ) AS market_median_salary
FROM job_postings_fact
WHERE salary_year_avg IS NOT NULL
LIMIT 10;
--Using subqueries in FROM statement
--stage only jobs that are remote before aggregating to determine remote median salary per job 
SELECT job_title_short,
    MEDIAN(salary_year_avg) AS median_salary,
    (
        SELECT MEDIAN(salary_year_avg)
        FROM job_postings_fact
        WHERE job_work_from_home = True
    ) AS market_remote_median_salary
FROM (
        SELECT job_title_short,
            salary_year_avg
        FROM job_postings_fact
        WHERE job_work_from_home = True
    ) AS clean_jobs
GROUP BY job_title_short
LIMIT 10;
--subqueries in having 
--keep only job titles whose median salary is above the overall market median 
SELECT job_title_short,
    MEDIAN(salary_year_avg) AS median_salary,
    (
        SELECT MEDIAN(salary_year_avg)
        FROM job_postings_fact
        WHERE job_work_from_home = True
    ) AS market_remote_median_salary
FROM (
        SELECT job_title_short,
            salary_year_avg
        FROM job_postings_fact
        WHERE job_work_from_home = True
    ) AS clean_jobs
GROUP BY job_title_short
HAVING MEDIAN(salary_year_avg) >= (
        SELECT MEDIAN(salary_year_avg)
        FROM job_postings_fact
        WHERE job_work_from_home = True
    )
LIMIT 10;
--CTE example
--compare how much more or less does remote jobs pay compared to onsite roles for each job title.
--use a CTE to calculate the median salary by title and work arrangement, then compare those medians.
WITH title_median AS(
    SELECT
        job_title_short,
        job_work_from_home,
        MEDIAN(salary_year_avg)::INTEGER AS median_salary
    FROM job_postings_fact
    WHERE job_country = 'India'
    GROUP BY 
        job_title_short,
        job_work_from_home
)
SELECT
    r.job_title_short,
    r.median_salary AS remote_median_salary,
    o.median_salary AS market_median_salary,
    (r.median_salary-o.median_salary) AS remote_premium
FROM title_median AS r 
INNER JOIN title_median AS o 
ON r.job_title_short = o.job_title_short
WHERE r.job_work_from_home = True
    AND o.job_work_from_home = False
ORDER BY remote_premium DESC;

┌───────────────────────────┬──────────────────────┬───┬────────────────┐
│      job_title_short      │ remote_median_salary │ … │ remote_premium │
│          varchar          │        int32         │ … │     int32      │
├───────────────────────────┼──────────────────────┼───┼────────────────┤
│ Cloud Engineer            │               153985 │ … │          91361 │
│ Software Engineer         │               120000 │ … │          40800 │
│ Business Analyst          │                94500 │ … │          29700 │
│ Senior Data Scientist     │                85000 │ … │           3400 │
│ Data Analyst              │                50000 │ … │         -29200 │
│ Senior Data Analyst       │                55000 │ … │         -34688 │
│ Data Scientist            │                64375 │ … │         -50141 │
│ Machine Learning Engineer │                31250 │ … │         -54500 │
│ Data Engineer             │                61200 │ … │         -70380 │
│ Senior Data Engineer      │                39990 │ … │        -107510 │
└───────────────────────────┴──────────────────────┴───┴────────────────┘

--identify the job postings that have no associated skill before loading them into the data mart
SELECT 
    job_id,
    job_title_short
FROM job_postings_fact AS jpf
WHERE NOT EXISTS(
    SELECT 1
    FROM skills_job_dim AS sjd 
    WHERE jpf.job_id = sjd.job_id

);

