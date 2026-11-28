/*
Question: What are the most in-demand skills for data engineers?
- Join job postings to inner join table similar to query 2
- Identify the top 10 in-demand skills for data engineers
- Focus on jobs in india 
- Why? Retrieves the top 10 skills with the highest demand in the remote job market,
    providing insights into the most valuable skills for data engineers seeking remote work
*/


SELECT 
    skills,
    COUNT(jpf.*) AS demand_count
FROM
    job_postings_fact AS jpf
INNER JOIN skills_job_dim AS sjd 
    ON jpf.job_id = sjd.job_id
INNER JOIN skills_dim AS sd 
    ON sjd.skill_id = sd.skill_id
WHERE jpf.job_title_short = 'Data Engineer'
    AND jpf.job_location = 'India'
GROUP BY 
    sd.skills
ORDER BY 
    demand_count DESC
LIMIT 10;

/*
┌────────────┬──────────────┐
│   skills   │ demand_count │
│  varchar   │    int64     │
├────────────┼──────────────┤
│ sql        │         2406 │
│ python     │         2253 │
│ spark      │         1451 │
│ aws        │         1392 │
│ azure      │         1288 │
│ hadoop     │          848 │
│ java       │          848 │
│ kafka      │          726 │
│ databricks │          725 │
│ scala      │          677 │
└────────────┴──────────────┘
  10 rows         2 columns

The analysis of Data Engineer job postings in India reveals that SQL and Python are the most in-demand skills, with 2,406 and 2,253 associated job postings, respectively. Their significantly higher demand highlights the importance of database management and programming fundamentals in Data Engineering.

Apache Spark ranks third with 1,451 postings, indicating substantial demand for distributed data processing technologies. Cloud platforms such as AWS (1,392 postings) and Azure (1,288 postings) also demonstrate strong market demand, emphasizing the growing importance of cloud-based data infrastructure.

Additionally, Hadoop, Java, Kafka, Databricks and Scala appear among the top ten skills. This indicates that employers value expertise in big data processing, data streaming and distributed computing.

Overall, the findings suggest that aspiring Data Engineers should prioritize SQL and Python before developing specialized expertise in cloud computing, distributed data processing and data engineering frameworks.

*/