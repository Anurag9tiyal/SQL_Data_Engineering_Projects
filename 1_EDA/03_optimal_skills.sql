/*
Question: What are the most optimal skills for data engineers—balancing both demand and salary?
- Create a ranking column that combines demand count and median salary to identify the most valuable skills.
- Focus only on jobs in India Data Engineer positions with specified annual salaries.
- Why?
    - This approach highlights skills that balance market demand and financial reward. It weights core skills appropriately instead of letting rare, outlier skills distort the results.
    - The natural log transformation ensures that both high-salary and widely in-demand skills surface as the most practical and valuable to learn for data engineering careers.
*/


SELECT
    sd.skills,
    MEDIAN(jpf.salary_year_avg) AS median_salary,
    COUNT(jpf.*) AS demand_count,
    ROUND(LN(COUNT(jpf.*)), 1) AS ln_demand_count,
    ROUND((MEDIAN(jpf.salary_year_avg) * LN(COUNT(jpf.*)))/10_00_000, 2) AS optimal_score
FROM
    job_postings_fact AS jpf
INNER JOIN skills_job_dim AS sjd
    ON jpf.job_id = sjd.job_id
INNER JOIN skills_dim AS sd
    ON sjd.skill_id = sd.skill_id
WHERE 
    jpf.job_title_short = 'Data Engineer'
    -- AND jpf.job_work_from_home = True
    AND jpf.salary_year_avg IS NOT NULL
    AND jpf.job_location = 'India'
GROUP BY 
    sd.skills
ORDER BY
    optimal_score DESC
LIMIT 25;


/*
┌────────────┬───────────────┬──────────────┬─────────────────┬───────────────┐
│   skills   │ median_salary │ demand_count │ ln_demand_count │ optimal_score │
│  varchar   │    double     │    int64     │     double      │    double     │
├────────────┼───────────────┼──────────────┼─────────────────┼───────────────┤
│ sql        │      119875.0 │           84 │             4.4 │          0.53 │
│ python     │      120000.0 │           65 │             4.2 │           0.5 │
│ azure      │      119875.0 │           50 │             3.9 │          0.47 │
│ tableau    │      135450.0 │           16 │             2.8 │          0.38 │
│ power bi   │      124900.0 │           19 │             2.9 │          0.37 │
│ java       │      110625.0 │           26 │             3.3 │          0.36 │
│ aws        │       96773.0 │           43 │             3.8 │          0.36 │
│ spark      │       99011.5 │           36 │             3.6 │          0.35 │
│ gcp        │      125200.0 │           16 │             2.8 │          0.35 │
│ git        │      127700.0 │           14 │             2.6 │          0.34 │
│ nosql      │      108261.5 │           22 │             3.1 │          0.33 │
│ hadoop     │      101250.0 │           21 │             3.0 │          0.31 │
│ mongodb    │       96773.0 │           22 │             3.1 │           0.3 │
│ sap        │      156000.0 │            7 │             1.9 │           0.3 │
│ oracle     │       96773.0 │           20 │             3.0 │          0.29 │
│ excel      │      145257.0 │            7 │             1.9 │          0.28 │
│ r          │      155799.0 │            6 │             1.8 │          0.28 │
│ kafka      │       94636.5 │           18 │             2.9 │          0.27 │
│ kubernetes │      139000.0 │            7 │             1.9 │          0.27 │
│ databricks │       79200.0 │           29 │             3.4 │          0.27 │
│ pandas     │      142500.0 │            6 │             1.8 │          0.26 │
│ snowflake  │       88049.5 │           19 │             2.9 │          0.26 │
│ sql server │      90386.25 │           16 │             2.8 │          0.25 │
│ scala      │       83999.5 │           17 │             2.8 │          0.24 │
│ ssis       │      124625.0 │            7 │             1.9 │          0.24 │
└────────────┴───────────────┴──────────────┴─────────────────┴───────────────┘
  25 rows                                                           5 columns

Key insights from your analysis
Your results suggest that SQL, Python, and Azure offer the strongest overall balance of demand and salary among the skills analysed for Data Engineer roles in India.
1. SQL and Python are the strongest overall choices
- SQL ranks #1, with a median annual salary of 119,875 and demand count of 84.
- Python ranks #2, with a median salary of 120,000 and demand count of 65.
- Their high demand counts and competitive salaries produce the two highest optimal scores: 0.53 and 0.50.
Insight: SQL and Python are foundational skills that combine strong employer demand with good salary potential. They should be top priorities for aspiring Data Engineers.
2. Azure performs particularly well
- Azure ranks #3, with a median salary of 119,875 and demand count of 50.
- Its optimal score of 0.47 is higher than AWS (0.36) and GCP (0.35).
Insight: Azure shows a strong combination of demand and salary in this dataset. Cloud-platform knowledge appears valuable for Data Engineering roles.

3. Some less-demanded skills have attractive salaries

Skill	Median salary	Demand count	Optimal score
Tableau	    135,450	        16	            0.38
GCP	        125,200	        16	            0.35
Git	        127,700	        14	            0.34
SAP	        156,000	        7	            0.30
Excel	    145,257	        7	            0.28
R	        155,799	        6	            0.28

Insight: Higher salaries do not automatically translate into higher optimal scores. Skills such as SAP and R have attractive median salaries, but their lower demand counts reduce their overall ranking.

This demonstrates why considering both salary and demand is more informative than considering salary alone.

4. Big Data and distributed processing remain relevant
- Spark: 36 postings, median salary 99,011.50.
- Hadoop: 21 postings, median salary 101,250.
- Kafka: 18 postings, median salary 94,636.50.
- Databricks: 29 postings, median salary 79,200.
Insight: Spark, Hadoop, Kafka, and Databricks appear among the relevant skills for Data Engineering. They provide specialized knowledge in distributed processing, data streaming, and data platforms.

5. AWS has higher demand than Spark but a lower salary
- AWS: demand count 43, median salary 96,773.
- Spark: demand count 36, median salary 99,011.50.
AWS has greater demand, but Spark has a slightly higher median salary. Their optimal scores are relatively close: 0.36 and 0.35.

*/
