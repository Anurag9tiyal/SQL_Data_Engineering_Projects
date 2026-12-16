SELECT 
    EXTRACT(YEAR FROM job_posted_date) AS job_posted_year,
    EXTRACT(MONTH FROM job_posted_date) AS job_posted_month,
    COUNT(job_id) AS job_count
FROM job_postings_fact
WHERE job_title_short = 'Data Engineer'
GROUP BY EXTRACT(YEAR FROM job_posted_date),
    EXTRACT(MONTH FROM job_posted_date)
ORDER BY job_posted_year,
    job_posted_month;

SELECT
    job_posted_date,
    DATE_TRUNC('year', job_posted_date) AS year,
    DATE_TRUNC('quarter', job_posted_date) as quarter,
    DATE_TRUNC('month', job_posted_date) as month,
    DATE_TRUNC('week', job_posted_date) as week,
    DATE_TRUNC('day', job_posted_date) as day,
    DATE_TRUNC('hour', job_posted_date) as hour
FROM job_postings_fact
ORDER BY random()
LIMIT 10;

SELECT 
    DATE_TRUNC('month', job_posted_date) AS job_posted_month,
    COUNT(job_id) AS job_count
FROM job_postings_fact
WHERE job_title_short = 'Data Engineer'
    AND EXTRACT(YEAR FROM job_posted_date) = 2024
    --DATE_TRUNC('year', job_posted_date) = 2024-01-01
GROUP BY DATE_TRUNC('month', job_posted_date)
ORDER BY job_posted_month;

SELECT
    job_title_short,
    job_location,
    job_posted_date,
    job_posted_date AT TIME ZONE 'UTC' AT TIME ZONE 'IST'
FROM job_postings_fact
WHERE job_location LIKE 'India';

SELECT
    EXTRACT(HOUR FROM job_posted_date AT TIME ZONE 'UTC' AT TIME ZONE 'IST') AS job_posted_hour,
    COUNT(job_id) AS job_count
FROM 
    job_postings_fact
WHERE 
    job_location LIKE 'India'
GROUP BY 
    EXTRACT(HOUR FROM job_posted_date AT TIME ZONE 'UTC' AT TIME ZONE 'IST')
ORDER BY 
    job_posted_hour;