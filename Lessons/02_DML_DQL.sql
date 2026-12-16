--CTAS
CREATE OR REPLACE TABLE staging.job_posting_flat AS
SELECT
    jpf.job_id,
    jpf.job_title_short,
    jpf.job_title,
    jpf.job_location,
    jpf.job_via,
    jpf.job_schedule_type,
    jpf.job_work_from_home,
    jpf.search_location,
    jpf.job_posted_date,
    jpf.job_no_degree_mention,
    jpf.job_health_insurance,
    jpf.job_country,
    jpf.salary_rate,
    jpf.salary_year_avg,
    jpf.salary_hour_avg,
    cd.company_id, 
    cd.name AS company_name
FROM data_jobs.job_postings_fact AS jpf
LEFT JOIN data_jobs.company_dim AS cd
    ON jpf.company_id = cd.company_id;

SELECT *
FROM staging.job_posting_flat;


--CVAS
CREATE OR REPLACE VIEW main.priority_jobs_flat_view AS
SELECT 
    jpf.*
FROM staging.job_posting_flat AS jpf
LEFT JOIN staging.priority_roles AS r
ON jpf.job_title_short = r.role_name
WHERE
    priority_lvl = 1;

SELECT *
FROM main.priority_jobs_flat_view;


-- CTTAS
CREATE OR REPLACE TEMPORARY TABLE senior_jobs_temp_flat AS 
SELECT *
FROM main.priority_jobs_flat_view
WHERE job_title_short = 'Senior Data Engineer';


--DELETE Command
DELETE FROM staging.job_posting_flat
WHERE job_posted_date < '2024-01-01';


--TRUNCATE Command
TRUNCATE TABLE staging.job_posting_flat;


--Rebuilding job_posting_flat with fresh data only
INSERT INTO staging.job_posting_flat
SELECT
    jpf.job_id,
    jpf.job_title_short,
    jpf.job_title,
    jpf.job_location,
    jpf.job_via,
    jpf.job_schedule_type,
    jpf.job_work_from_home,
    jpf.search_location,
    jpf.job_posted_date,
    jpf.job_no_degree_mention,
    jpf.job_health_insurance,
    jpf.job_country,
    jpf.salary_rate,
    jpf.salary_year_avg,
    jpf.salary_hour_avg,
    cd.company_id, 
    cd.name AS company_name
FROM data_jobs.job_postings_fact AS jpf
LEFT JOIN data_jobs.company_dim AS cd
    ON jpf.company_id = cd.company_id
WHERE job_posted_date >= '2024-01-01';

SELECT COUNT(*)
FROM staging.job_posting_flat;
SELECT COUNT(*)
FROM main.priority_jobs_flat_view;
SELECT COUNT(*)
FROM senior_jobs_temp_flat;