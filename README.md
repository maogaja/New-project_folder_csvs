# Introduction
I dove into the data job market, focusing on data analyst roles. This project explored top-paying jobs, in-demand skills, and where high demand met high salary in data analytics.

The SQL queries I used: [project_sql folder](/project_sql/)

# Background
Driven by a quest to navigate the data analyst job market more effectively, this project pinpoints top-paid and in-demand skills. 

It is packe with insight on job_titles, salaries, locations, and essential skills.

### The Questions I wanted to Answer
1. What are the top_paying data analyst jobs?
2. What skills are required for these top-paying jobs? 
3. What skills are most in demand to be a data analyst?
4. Which skills are assocaited with higher salaries?
5. What are thr most optimal skills to learn? 

# Tools I used
For my deep dive into the Data Analyst job market, I harnessed the power of several key tools: 

- **SQL:** The backbone of my analysis, allowing me to query the database and unearth critical insights.

- **PostgresSQL:** The chosen database management system, ideal for handling the job posting data.

- **Visual Studio Code:** My go-to for database management and executing SQL queries.

- **Git & Github:** Essential for version control and sharing my SQL scripts and analysis, ensuring collaboration and project tracking.

# The Analysis
Each query in this project investigated specific aspects of the Data Analyst job market. Here's how I approcahed each question: 

### 1. Top Paying Data Analyst Jobs
To identify the highest-paying roles, I filtered data analyst positions by average yearly salary and location, focusing on remote jobs. This query highlights the high paying opportunities in the field.

```sql
SELECT              
        job_id,
        job_title,
        job_location,
        job_schedule_type,
        salary_year_avg,
        job_posted_date,
        job_via,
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
        salary_year_avg DESC;
```

Here's the breakdown of the top data analyst jobs in 2023:
- **Wide Salary Range:** Top 10 paying data analyst roles span from $184,000 to $650,000. This indicates siginifant salary potential in the field.
- **Diverse Employers:** Companies like SmartAsset, Meta, and AT&T are among those offering high salaries, showing a broad interest across different industries. 
- **Job Title Variety:** There's a high diversity in job titles, from Data Analyst to Director of Analytics, reflecting varied roles and specializations within  Data Analytics.  


    ![Top Paying Roles](assets\1_top_paying_da_roles.png)

* Bar graph visualizing the salary for the top 10 salaries for data analyst: GeminiAI generated this grapg from my SQL query results*

### 2. Skills for Top Paying Jobs
To understand what skills are required for the top-paying jobs, I joined the job postings with the skills data, providing insights into what employers value for high-compensation roles. 
```sql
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
INNER JOIN skills_job_dim ON top_paying_jobs.job_id = skills_job_dim.job_id
INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
ORDER BY 
        salary_year_avg DESC;
```
Here is the breakdown of the most demanded skills for the top 10 highest paying jobs:
- **SQL** is the leading with a bold count of 8.
- **Python** follows closely with a count of 7.
- **Tableau** is also highly sought after, with a count of 6
- **Other** skills such as **R**, **Snowflake**, **Pandas**, and **Excel** show varying degrees of demand.

![Top Paying Skills](assets\2_top_paying-job_skills.png)

Graph visualizing the count of skills for the top paying jobs for data analysts; ChatGPT generated this graph from my SQL query result.


### 3. In-demand Skills for Data Analysts
This query helped to identify the skills most frequntly requested in job postings, directing focus to areas with high demand

![Top Demanded Skills](assets\3_top_demanded_skills.png)

Table of the demand for the top 5 skills in Data Analyst job postings

Here's the breakdown of the most demanded skills for Data Analyst in 2023
- **SQL** and **Excel** remain fundamental, emphasizing the need for strong foundational skills in data processing and spreadsheet manipulation.
- **Programming** and **Visualization Tools** like **Python**, **Tableau**, and **Power BI** are essential, pointing towards the increasing importance of technical skills in data storytelling and decision support.

### 4. Skill Based on Salary

```sql
SELECT 
    skills,
    ROUND(AVG(salary_year_avg), 0)AS avg_salary

FROM    job_postings_fact
iNNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
iNNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
WHERE 
        job_title_short = 'Data Analyst'
        AND job_work_from_home = 'TRUE'
        AND salary_year_avg IS NOT NULL

GROUP BY 
        skills
ORDER BY 
        avg_salary DESC

LIMIT 25;
```
Here's a breakdown of the results of the top paying skills for Data Analysts:

- ***High Demand for Big Data & ML Skills;** Top Salaries are commanded by analysts skilled in Big Data Tech. (PySpark, Couchbase), Machine Learning tools(DataRobot, Jupyter), and Python libraries(Pandas, NumPy), reflecting the industry's high valuation of data processing and predictive modelling capabilities.
- **Software Development & Deployment Proficiency:**Knowledge in development and deployment tools(GitLab, Kubernetes, Airflow) indicates  a lucrative crossover between Data Analysis and Engineering, with a premium on skills that facilitate automation  and effecint data pipeline management.
- **Cloud Computing Expertise** Familiarity with cloud and data engineering tools(Elasticsearch, Databricks, GCP) underscores the growing importance of cloud-based analytics environments, suggesting that cloud proficiency significantly boosts earning potential in data analytics. 

![Top Paying Skills](assets\4_top_paying_skills.png)

Table of the average salary for the top 10 paying skills for data analysts

## 5. Most Optimal Skills to Learn
Combining insights from demand and salary data, this quey pinpoints skills that are both in high demand and have high salaries -offering strategic focus for skills development.

```sql
WITH skills_demand AS (
    SELECT 
        skills_dim.skill_id,
        skills_dim.skills,
        COUNT(skills_job_dim.job_id) AS demand_count       
    FROM    job_postings_fact
    iNNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
    iNNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
    WHERE 
            job_title_short = 'Data Analyst'
            AND salary_year_avg IS NOT NULL
            AND job_work_from_home = 'TRUE'
    GROUP BY 
            skills_dim.skill_id,
            skills_dim.skills
), average_salary AS (
    SELECT 
        skills_job_dim.skill_id,
        ROUND(AVG(salary_year_avg), 0)AS avg_salary

    FROM    job_postings_fact
    iNNER JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
    iNNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
    WHERE 
            job_title_short = 'Data Analyst'
            AND salary_year_avg IS NOT NULL
            AND job_work_from_home = 'TRUE'            
    GROUP BY 
            skills_job_dim.skill_id
)
SELECT
    skills_demand.skill_id,
    skills_demand.skills,
    demand_count,
    avg_salary
FROM 
    skills_demand
INNER JOIN average_salary ON skills_demand.skill_id = average_salary.skill_id
WHERE 
    demand_count > 10
ORDER BY 
    avg_salary DESC,
    demand_count DESC    
LIMIT 25;
```
Table of the most optimal skills for Data Analysts sorted by salary.

Here's a breakdown of these skills
- **High Demand Programming Languages:** **Python** and **R** stand out  for their demand. Their average salaries however indicate that while proficiency is highly valued, it is also widely available.
- **Cloud Tools and Tech** these have a significant demand with relatively high salaries, showing a growing imprtance of Cloud platforms and Big Data.
- **Business Intelligence and Visualization Tools**: Tableau and Looker with high demand count and average salaries, highlight the critical role of data visualization and business intelligence in deriving actionable insights.



# What I Learned

Throughout this project, I have honed several key SQL techniques and skills:

- **Complex Query Construction**: Learning to build advanced SQL queries that combine multiple tables and employ functions like **`WITH`** clauses for temporary tables.
- **Data Aggregation**: Utilizing **`GROUP BY`** and aggregate functions like **`COUNT()`** and **`AVG()`** to summarize data effectively.
- **Analytical Thinking**: Developing the ability to translate real-world questions into actionable SQL queries that got insightful answers.

### Insights
From the analysis, several general insights emerged:

1. **Top-Paying Data Analyst Jobs**: The highest-paying jobs for data analysts that allow remote work offer a wide range of salaries, the highest at $650,000!
2. **Skills for Top-Paying Jobs**: High-paying data analyst jobs require advanced proficiency in SQL, suggesting it’s a critical skill for earning a top salary.
3. **Most In-Demand Skills**: SQL is also the most demanded skill in the data analyst job market, thus making it essential for job seekers.
4. **Skills with Higher Salaries**: Specialized skills, such as SVN and Solidity, are associated with the highest average salaries, indicating a premium on niche expertise.
5. **Optimal Skills for Job Market Value**: SQL leads in demand and offers for a high average salary, positioning it as one of the most optimal skills for data analysts to learn to maximize their market value.

# Conclusions
This project enhanced my SQL skills and provided valuable insights into the data analyst job market. The findings from the analysis serve as a guide to prioritizing skill development and job search efforts. I can now position myself in the competitive job market by focusing on high-demand, high-salary skills. Most importantly, I see the importance of continuous learning and adaptation to emerging trends in the field of Data Analytics.


