/*Question: What are the top-paying data analyst jobs, and what skills are required?** 
- Identify the top 10 highest-paying Data Analyst jobs and the specific skills required for these roles.
- Filters for roles with specified salaries that are remote
- Why? It provides a detailed look at which high-paying jobs demand certain skills, 
helping job seekers understand which skills to develop that align with top salaries in the data analyst field.*/

WITH top_paying_jobs AS (
    SELECT              
            job_id,
            job_title,
            salary_year_avg,
            name AS company_name

    FROM   
            job_postings_fact
    LEFT JOIN 
            company_dim ON job_postings_fact.company_id = company_dim.company_id
    WHERE   
            job_title_short= 'Data Analyst' 
            AND salary_year_avg IS NOT NULL 
            AND job_location ILIKE '%Anywhere%'
    ORDER BY
            salary_year_avg DESC
    LIMIT 10
)
SELECT  
    top_paying_jobs.*,
    skills
FROM top_paying_jobs
iNNER JOIN skills_job_dim ON top_paying_jobs.job_id = skills_job_dim.job_id
iNNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
ORDER BY 
        salary_year_avg DESC;

/*Here are the key insights from this data:
The non-negotiables (must-have skills):
-SQL appears in all 8 job postings — it's essentially mandatory
-Python appears in 7 out of 8 — nearly as critical
-Tableau appears in 6 out of 8 — the dominant visualisation tool*?