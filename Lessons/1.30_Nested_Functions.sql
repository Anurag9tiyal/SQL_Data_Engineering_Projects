--Array Intro
SELECT ['python', 'sql', 'r'] AS skills_array;
--Array Functions
WITH job_titles AS(
    SELECT DISTINCT(job_title_short) AS jobs
    FROM job_postings_fact
),
job_titles_array AS(
    SELECT ARRAY_AGG(
            jobs
            ORDER BY jobs
        ) AS jobs_array
    FROM job_titles
)
SELECT jobs_array [1] AS first_job,
    jobs_array [2] AS second_job,
    jobs_array [3] AS third_job,
    jobs_array [11]
FROM job_titles_array;
--Struct Intro
SELECT { skills: 'python',
    type: 'programming language' } AS skills_struct;
--Struct Functions
WITH skills_struct AS(
    SELECT STRUCT_PACK(
            skills := 'python',
            type := 'programming language'
        ) AS s
)
SELECT s.skills,
    s.type
FROM skills_struct;
--Creating struct from an existing table 
WITH skill_table AS(
    SELECT 'python' AS skillx,
        'programming' AS typex
    UNION ALL
    SELECT 'sql',
        'query language'
    UNION ALL
    SELECT 'r',
        'programming'
)
SELECT STRUCT_PACK(
        skill := skillx,
        type := typex
    )
FROM skill_table;
WITH jobs_and_location AS(
    SELECT job_title_short AS title,
        job_location AS locations
    FROM job_postings_fact
    LIMIT 10
)
SELECT STRUCT_PACK(
        role := title,
        location := locations
    )
FROM jobs_and_location;
--Array of structs
WITH jobs_and_location AS(
    SELECT job_title_short AS title,
        job_location AS locations
    FROM job_postings_fact
    LIMIT 10
), jobs_array_of_struct AS(
        SELECT
            ARRAY_AGG(--creating array
                STRUCT_PACK(--creating struct
                    role := title,
                    location := locations
                )
            ) AS array_of_job_structs
        FROM jobs_and_location
)
SELECT array_of_job_structs [4].location
FROM jobs_array_of_struct;

--MAP
WITH skill_map AS(
    SELECT MAP{'skill':'python', 'type':'programming'} AS skill_type
)
SELECT
    skill_type['skill'],
    skill_type['type']
FROM skill_map;


--JSON
WITH raw_skill_json AS(
    SELECT 
        '{"skill":"python", "type":"programming"}'::JSON AS skill_json
        --or TO_JSON('{"skill":"python", "type":"programming"}') AS skill_json
)
SELECT
    STRUCT_PACK(
        skill:=json_extract_string(skill_json, '$.skill'),
        type:=json_extract_string(skill_json, '$.type')
    )
FROM raw_skill_json;




--Array Final Example 
--Build a flat skill table for co-workers to access job_titles, salary_info and skills in one table 
--we would join our tables and the resultant would look something like this 
-- ┌────────┬─────────────────────┬─────────────────┬─────────┐
-- │ job_id │   job_title_short   │ salary_year_avg │ skills  │
-- │ int32  │       varchar       │     double      │ varchar │
-- ├────────┼─────────────────────┼─────────────────┼─────────┤
-- │   4593 │ Data Analyst        │            NULL │ sql     │
-- │   4594 │ Data Analyst        │            NULL │ sql     │
-- │   4594 │ Data Analyst        │            NULL │ python  │
-- │   4594 │ Data Analyst        │            NULL │ r       │
-- │   4595 │ Data Analyst        │            NULL │ sql     │
-- │   4596 │ Senior Data Analyst │            NULL │ sql     │
-- │   4597 │ Data Analyst        │            NULL │ sql     │
-- │   4597 │ Data Analyst        │            NULL │ python  │
-- │   4599 │ Data Analyst        │            NULL │ r       │
-- │   4599 │ Data Analyst        │            NULL │ python  │
-- └────────┴─────────────────────┴─────────────────┴─────────┘
--As it can be seen here there are multiple skills required for one posting like jobid 4594, so we will put all the required skills per posting in an array, and since its an aggregate function we will group by all other columns 
CREATE OR REPLACE TEMP TABLE job_skills_array AS
SELECT
    jpf.job_id,
    jpf.job_title_short,
    jpf.salary_year_avg,
    ARRAY_AGG(sd.skills) AS skills_array
FROM job_postings_fact AS jpf
LEFT JOIN skills_job_dim AS sjd 
    ON jpf.job_id = sjd.job_id 
LEFT JOIN skills_dim AS sd 
    ON sjd.skill_id = sd.skill_id
GROUP BY
    jpf.job_id,
    jpf.job_title_short,
    jpf.salary_year_avg;

--from the prespective of a Data Analyst, analyze the median salary per skill 
WITH flat_skills AS(
    SELECT
        job_id,
        job_title_short,
        salary_year_avg,
        UNNEST(skills_array) AS skill
    FROM job_skills_array
)
SELECT
    skill,
    MEDIAN(salary_year_avg) AS median_salary
FROM flat_skills
GROUP BY skill
ORDER BY median_salary DESC;



--Array of structs-Final Example
--Build a flat skills & type table for coworkers to access job titles, salary info, skills and type in one table 
CREATE OR REPLACE TEMP TABLE job_skills_array_struct AS
SELECT
    jpf.job_id,
    jpf.job_title_short,
    jpf.salary_year_avg,
    ARRAY_AGG(
        STRUCT_PACK(
            skill_type:=sd.type,
            skill_name:=sd.skills
        )
    ) AS skills_type_array
FROM job_postings_fact AS jpf
LEFT JOIN skills_job_dim AS sjd 
    ON jpf.job_id = sjd.job_id 
LEFT JOIN skills_dim AS sd 
    ON sjd.skill_id = sd.skill_id
GROUP BY ALL;

-- From the prespective of Data Analyst, Analyze the median salary per type of skill

WITH flat_skills_type AS(
    SELECT
        job_id,
        job_title_short,
        salary_year_avg,
        UNNEST(skills_type_array).skill_type AS skill_type,
        UNNEST(skills_type_array).skill_name AS skill_name
    FROM job_skills_array_struct
)
SELECT
    skill_type,
    MEDIAN(salary_year_avg) AS median_salary
FROM flat_skills_type
GROUP BY skill_type
ORDER BY median_salary DESC;


SELECT *
FROM information_schema.columns
ORDER BY table_name, ordinal_position;

DESCRIBE information_schema;