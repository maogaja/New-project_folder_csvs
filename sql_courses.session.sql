/*
CREATE TABLE january_jobs AS
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT(MONTH FROM job_posted_date) = 1;

CREATE TABLE february_jobs AS
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT(MONTH FROM job_posted_date) = 2;

CREATE TABLE march_jobs AS
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT(MONTH FROM job_posted_date) = 3;


SELECT job_schedule_type,
         avg(salary_year_avg) AS avg_yearly_salary,
         avg(salary_hour_avg) AS avg_hourly_salary
FROM     job_postings_fact
WHERE    job_posted_date :: date> '2023-06-01' 
GROUP BY job_schedule_type
ORDER BY job_schedule_type;

SELECT
    EXTRACT(MONTH FROM job_posted_date AT TIME ZONE 'UTC' AT TIME ZONE 'America/New_York') AS month,
    COUNT(*) AS postings_count
FROM
    job_postings_fact
GROUP BY
    month
ORDER BY
    month;

SELECT
    company_dim.name AS company_name,
    COUNT(job_postings_fact.job_id) AS job_postings_count
FROM job_postings_fact
JOIN company_dim  ON job_postings_fact.company_id = company_dim.company_id
WHERE job_postings_fact.job_health_insurance = TRUE
    AND EXTRACT(QUARTER FROM job_postings_fact.job_posted_date) = 2
    AND EXTRACT(YEAR FROM job_postings_fact.job_posted_date) = 2023
GROUP BY company_dim.name
HAVING COUNT(job_postings_fact.job_id) >= 1
ORDER BY job_postings_count DESC;   

SELECT
    COUNT(job_id) AS number_of_jobs,
    CASE
        WHEN job_location = 'Anywhere' THEN 'Remote'
        WHEN job_location = 'Nairobi, Kenya' THEN 'Local'
        ELSE 'Onsite'
    END AS location_category
FROM job_postings_fact
WHERE
     job_title_short = 'Data Analyst'
GROUP BY 
     location_category; 

SELECT 
    job_id,
    job_title,
    salary_year_avg,
    CASE
        WHEN salary_year_avg >= 100000 THEN 'High Salary'
        WHEN salary_year_avg >= 60000 THEN 'Standard Salary'
        WHEN salary_year_avg < 60000 THEN 'Low Salary'
    END AS new_salary_category 
FROM job_postings_fact
WHERE salary_year_avg IS NOT NULL AND job_title_short = 'Data Analyst'
ORDER BY salary_year_avg DESC;

SELECT 
    COUNT(DISTINCT CASE WHEN job_work_from_home = TRUE THEN company_id END) AS wfh_companies,
    COUNT(DISTINCT CASE WHEN job_work_from_home = FALSE THEN company_id END) AS non_wfh_companies
FROM job_postings_fact;

SELECT 
  job_id,
  salary_year_avg,
  CASE
      WHEN job_title ILIKE '%Senior%' THEN 'Senior'
      WHEN job_title ILIKE '%Manager%' OR job_title ILIKE '%Lead%' THEN 'Lead/Manager'
      WHEN job_title ILIKE '%Junior%' OR job_title ILIKE '%Entry%' THEN 'Junior/Entry'
      ELSE 'Not Specified'
  END AS experience_level,
  CASE
      WHEN job_work_from_home THEN 'Yes'
      ELSE 'No' 
  END AS remote_option
FROM 
  job_postings_fact
WHERE 
  salary_year_avg IS NOT NULL 
ORDER BY 
  job_id;


SELECT
     company_id,
     name AS company_name

FROM company_dim

WHERE 
company_id IN (
    SELECT company_id 
    FROM job_postings_fact
    WHERE job_no_degree_mention = TRUE
    ORDER BY    company_id
    )*/
/* Exmaple:
  find   companies that have the most job openings.
  -get the total nimebr of jobs posting per company id(job_posting _fact    
  -return the total numebr of jobs with the company name(company_dim)

WITH company_job_counts AS (
    SELECT 
        company_id,
        COUNT(*) as total_jobs
    FROM 
        job_postings_fact
    GROUP BY 
        company_id
)
SELECT 
    company_dim.name AS company_name,
    company_job_counts .total_jobs
FROM company_dim
LEFT JOIN company_job_counts ON company_dim.company_id = company_job_counts.company_id
ORDER BY total_jobs DESC;*/

/*Example
Find the count of remote job postings per skill
-display the top 5 skills by their demand in remote jobs, specifically for Data Analyst roles.
-include skill ID, name, count of postings requiring the skill

WITH remote_job_skills AS (
    SELECT 
       skill_id,
       COUNT(*) AS skill_count
    FROM 
        skills_job_dim AS skills_to_job
    INNER JOIN job_postings_fact AS job_postings ON job_postings.job_id = skills_to_job.job_id
    WHERE 
        job_postings.job_work_from_home = TRUE
        AND job_postings.job_title_short = 'Data Analyst'
    GROUP BY skill_id
)
SELECT 
        skills.skill_id,
        skills AS skill_name,
        skill_count
FROM remote_job_skills
INNER JOIN skills_dim AS skills ON remote_job_skills.skill_id = skills.skill_id
ORDER BY skill_count DESC
LIMIT 5;

Problem*/

/*Identify the top 5 skills that are most frequently mentioned in job postings. Use a subquery to find the skill IDs with the highest counts in the skills_job_dim table and then join this result with the skills_dim table to get the skill names.

Hint
Focus on creating a subquery that identifies and ranks (ORDER BY in descending order) the top 5 skill IDs by their frequency (COUNT) of mention in job postings.
Then join this subquery with the skills table (skills_dim) to match IDs to skill names.

SELECT skills_dim.skills
FROM skills_dim
INNER JOIN (
    SELECT 
        skill_id,
        COUNT(job_id) AS skill_count
    FROM skills_job_dim
    GROUP BY skill_id
    ORDER BY COUNT(job_id) DESC
    LIMIT 5
) AS top_skills ON skills_dim.skill_id = top_skills.skill_id
ORDER BY top_skills.skill_count DESC; 

Problem
Determine the size category ('Small', 'Medium', or 'Large') for each company by first identifying the number of job postings they have.
 Use a subquery to calculate the total job postings per company. A company is considered 'Small' if it has less than 10 job postings, 'Medium' if the number of job postings is between 10 and 50, and 'Large' if it has more than 50 job postings. Implement a subquery to aggregate job counts per company before classifying them based on size.

Hint
Aggregate job counts per company in the subquery. This involves grouping by company and counting job postings.
Use this subquery in the FROM clause of your main query.
In the main query, categorize companies based on the aggregated job counts from the subquery with a CASE statement.
The subquery prepares data (counts jobs per company), and the outer query classifies companies based on these counts.*/


/*SELECT
   company_id,
   name,
   CASE
       WHEN job_count < 10 THEN 'Small'
       WHEN job_count BETWEEN 10 AND 50 THEN 'Medium'
       ELSE 'Large'
   END AS company_size
FROM (
 SELECT
       company_dim.company_id,
       company_dim.name,
       COUNT(job_postings_fact.job_id) AS job_count
   FROM company_dim
   INNER JOIN job_postings_fact 
       ON company_dim.company_id = job_postings_fact.company_id
   GROUP BY
       company_dim.company_id,
       company_dim.name
) AS company_job_count;*/

/*Your goal is to find the names of companies that have an average salary greater than the overall average salary across all job postings.

You'll need to use two tables: company_dim (for company names) and job_postings_fact (for salary data). The solution requires using subqueries.

Hint
Think of it as needing three pieces of information:

The average salary for each company.

The single overall average salary across all jobs.

The names of the companies.

You'll build this query from the inside out.

Part 1️⃣ (Inner Subquery): Overall Average.

Goal: Get the single, overall average salary from all job postings.

Action: Write a subquery: SELECT AVG(salary_year_avg) FROM job_postings_fact.

Use: This will go inside your WHERE clause at the very end for comparison.

Part 2️⃣ (Subquery for JOIN): Average Salary Per Company.

Goal: Get the average salary for each company.

Action: Write a subquery that selects company_id and calculates AVG(salary_year_avg). You must GROUP BY company_id here.

Use: This subquery will be treated like a temporary table that you JOIN to company_dim.

Part 3️⃣ (Main Query): Putting It All Together.

Goal: Select company names and filter them based on the averages you calculated.

Action:

Start with SELECT name FROM company_dim.

JOIN your subquery from Part 2 to the company_dim table using company_id. This connects company names to their specific average salaries.

Use a WHERE clause to filter the results, keeping only rows where the company's average salary (from your Part 2 subquery) is greater than the overall average salary (your Part 1 subquery).
*

SELECT 
    company_dim.name
FROM 
    company_dim
INNER JOIN (
    -- Subquery to calculate average salary per company
    SELECT 
        company_id, 
        AVG(salary_year_avg) AS avg_salary
    FROM job_postings_fact
    GROUP BY coSmpany_id
    ) AS company_salaries ON company_dim.company_id = company_salaries.company_id
-- Filter for companies with an average salary greater than the overall average
WHERE company_salaries.avg_salary > (
    -- Subquery to calculateS the overall average salary
    SELECT AVG(salary_year_avg)
    FROM job_postings_fact
);

WITH title_diversity  AS (
    SELECT 
       company_id,
        COUNT(DISTINCT job_title) AS unique_job_titles
        FROM job_postings_fact
        GROUP BY company_id )
SELECT
    company_dim.name,
    title_diversity.unique_job_titles
FROM title_diversity
INNER JOIN company_dim ON title_diversity.company_id = company_dim.company_id
ORDER BY title_diversity.unique_job_titles DESC 
LIMIT 10;

WITH ave_country_salary AS (
    SELECT 
        job_country,
        AVG(salary_year_avg) AS avg_salary
    FROM job_postings_fact
    GROUP BY job_country
)
SELECT 
    job_country,
    avg_salary,
    job_titles,
    company_dim.name AS company_name
    case
        when avg_salary > 100000 then 'High Salary'
        when avg_salary between 60000 and 100000 then 'Standard Salary'
        else 'Low Salary'
    end as salary_category

  Find  job postings from the first quartes that have a salry greater than 70K
-Combine job posting tables from the first quarter of  2023(January- March)
Get job pssting with an average yearly salary > 70,000

SELECT 
    job_title_short,
    salary_year_avg,
    job_posted_date::date,
    job_location,
    job_via

FROM (
    SELECT *
    FROM january_jobs
    UNION ALL
    SELECT *    
    FROM february_jobs
    UNION ALL           
    SELECT *
    FROM march_jobs
) AS first_quarter_jobs
    
WHERE salary_year_avg > 70000 
AND job_title_short = 'Data Analyst'

ORDER BY salary_year_avg DESC;

-- Select job postings with salary information
(
SELECT 
    job_id, 
    job_title, 
    'With Salary Info' AS salary_info  -- Custom field indicating salary info presence
FROM 
    job_postings_fact
WHERE 
    salary_year_avg IS NOT NULL OR salary_hour_avg IS NOT NULL  
)
UNION ALL

(
SELECT 
    job_id, 
    job_title, 
    'Without Salary Info' AS salary_info  -- Custom field indicating absence of salary info
FROM 
    job_postings_fact
WHERE 
    salary_year_avg IS NULL AND salary_hour_avg IS NULL 
)
ORDER BY 
    salary_info DESC, 
    job_id; */

Problem

-- CTE for combining job postings from January, February, and March
WITH combined_job_postings AS (
    SELECT job_id, job_posted_date
    FROM january_jobs
    UNION ALL
    SELECT job_id, job_posted_date
    FROM february_jobs
    UNION ALL
    SELECT job_id, job_posted_date
    FROM march_jobs
),
-- CTE for calculating monthly skill demand based on the combined postings
monthly_skill_demand AS (
    SELECT
        skills_dim.skills,  
        EXTRACT(YEAR FROM combined_job_postings.job_posted_date) AS year,  
        EXTRACT(MONTH FROM combined_job_postings.job_posted_date) AS month,  
        COUNT(combined_job_postings.job_id) AS postings_count 
    FROM
        combined_job_postings
    INNER JOIN skills_job_dim ON combined_job_postings.job_id = skills_job_dim.job_id  
    INNER JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id  
    GROUP BY
        skills_dim.skills, 
        year, 
        month
)
-- Main query to display the demand for each skill during the first quarter
SELECT
    skills,  
    year,  
    month,  
    postings_count 
FROM
    monthly_skill_demand
ORDER BY
    skills, 
    year,
    month;  


