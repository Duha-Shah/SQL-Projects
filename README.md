# SQL Data Job Analysis

## Introduction

This project explores the Data Analyst job market through SQL, focusing on top-paying opportunities, in-demand skills, and the relationship between skill demand and average salaries.

The goal is to understand which technical skills employers value and which ones offer a balance between job opportunities and earning potential.

**SQL queries:** [Explore the project_sql folder](./project_sql/)

## Background

Choosing which technical skills to develop can be challenging for aspiring Data Analysts. This project uses real-world job posting data to explore what employers are looking for, which positions offer higher salaries, and which skills are worth prioritizing.

The dataset comes from [Luke Barousse's SQL Course](https://lukebarousse.com/sql) and includes information about job titles, salaries, locations, companies, and the skills associated with different positions.

### Questions I wanted to answer

1. What are the top-paying Data Analyst jobs?
2. What skills are required for these top-paying jobs?
3. What skills are most in demand for Data Analysts?
4. Which skills are associated with higher salaries?
5. What are the most optimal skills to learn?

## Tools I Used

The following tools were used throughout the project:

- **SQL:** Used to query, filter, join, and analyze the job posting data.
- **PostgreSQL:** The database management system used to store and query the dataset.
- **Visual Studio Code:** Used as the development environment for writing and executing SQL queries.
- **Git & GitHub:** Used for version control and maintaining the project repository.

## The Analysis

Each query examines a different aspect of the Data Analyst job market, from salary opportunities to the skills employers value.

### 1. Top-Paying Data Analyst Jobs

**Question:** What are the highest-paying remote Data Analyst opportunities?

To identify the highest-paying positions, I filtered job postings for Data Analyst roles listed as 'Anywhere', excluded postings without salary information, and sorted the results by average yearly salary in descending order.

```sql
SELECT
    job_id,
    job_title,
    job_location,
    job_schedule_type,
    salary_year_avg,
    job_posted_date,
    name AS company_name
FROM job_postings_fact
LEFT JOIN company_dim
    ON job_postings_fact.company_id = company_dim.company_id
WHERE
    job_title_short = 'Data Analyst'
    AND job_location = 'Anywhere'
    AND salary_year_avg IS NOT NULL
ORDER BY salary_year_avg DESC
LIMIT 10;
```

**Top 10 highest-paying Data Analyst jobs:**

| Job ID | Job Title | Location | Schedule | Average Yearly Salary ($) | Company |
|---:|---|---|---|---:|---|
| 226942 | Data Analyst | Anywhere | Full-time | 650,000 | Mantys |
| 547382 | Director of Analytics | Anywhere | Full-time | 336,500 | Meta |
| 552322 | Associate Director – Data Insights | Anywhere | Full-time | 255,829.50 | AT&T |
| 99305 | Data Analyst, Marketing | Anywhere | Full-time | 232,423 | Pinterest Job Advertisements |
| 1021647 | Data Analyst (Hybrid/Remote) | Anywhere | Full-time | 217,000 | UCLA Health |
| 168310 | Principal Data Analyst (Remote) | Anywhere | Full-time | 205,000 | SmartAsset |
| 731368 | Director, Data Analyst - HYBRID | Anywhere | Full-time | 189,309 | Inclusively |
| 310660 | Principal Data Analyst, AV Performance ... | Anywhere | Full-time | 189,000 | Motional |
| 1749593 | Principal Data Analyst | Anywhere | Full-time | 186,000 | SmartAsset |
| 387860 | ERM Data Analyst | Anywhere | Full-time | 184,000 | Get It Recruit - Information Tech |

**Key Findings:**

- **Highest-Paying Position:** A Data Analyst position at Mantys tops the list with an average yearly salary of $650,000.
- **Wide Salary Range:** The top 10 positions range from $184,000 to $650,000, showing considerable variation in salary potential.
- **Diverse Employers:** Meta, AT&T, Pinterest, and SmartAsset are among the employers offering high-paying opportunities.
- **Variety of Roles:** The results include positions ranging from Data Analyst to Director of Analytics, showing that high-paying opportunities exist across different roles and seniority levels.

### 2. Skills Required for Top-Paying Data Analyst Jobs

**Question:** What skills do employers require for the highest-paying Data Analyst positions?

After identifying the top-paying jobs, I used a Common Table Expression (CTE) to retrieve their job details. I then joined the result with the skills tables to identify the technical skills associated with each position.

```sql
WITH top_paying_jobs AS (
    SELECT
        job_id,
        job_title,
        salary_year_avg,
        name AS company_name
    FROM job_postings_fact
    LEFT JOIN company_dim
        ON job_postings_fact.company_id = company_dim.company_id
    WHERE
        job_title_short = 'Data Analyst'
        AND job_location = 'Anywhere'
        AND salary_year_avg IS NOT NULL
    ORDER BY salary_year_avg DESC
    LIMIT 10
)

SELECT
    top_paying_jobs.*,
    skills
FROM top_paying_jobs
INNER JOIN skills_job_dim
    ON top_paying_jobs.job_id = skills_job_dim.job_id
INNER JOIN skills_dim
    ON skills_job_dim.skill_id = skills_dim.skill_id
ORDER BY salary_year_avg DESC;
```

The query returns 66 rows representing the skills associated with the top 10 jobs. The following table shows the 12 skills associated with one of those positions: Associate Director – Data Insights at AT&T.

| Job ID | Job Title | Company | Average Yearly Salary ($) | Skill |
|---:|---|---|---:|---|
| 552322 | Associate Director – Data Insights | AT&T | 255,829.50 | SQL |
| 552322 | Associate Director – Data Insights | AT&T | 255,829.50 | Python |
| 552322 | Associate Director – Data Insights | AT&T | 255,829.50 | R |
| 552322 | Associate Director – Data Insights | AT&T | 255,829.50 | Azure |
| 552322 | Associate Director – Data Insights | AT&T | 255,829.50 | Databricks |
| 552322 | Associate Director – Data Insights | AT&T | 255,829.50 | AWS |
| 552322 | Associate Director – Data Insights | AT&T | 255,829.50 | Pandas |
| 552322 | Associate Director – Data Insights | AT&T | 255,829.50 | PySpark |
| 552322 | Associate Director – Data Insights | AT&T | 255,829.50 | Jupyter |
| 552322 | Associate Director – Data Insights | AT&T | 255,829.50 | Excel |
| 552322 | Associate Director – Data Insights | AT&T | 255,829.50 | Tableau |
| 552322 | Associate Director – Data Insights | AT&T | 255,829.50 | Power BI |

**Key Findings:**

- **Programming Skills:** SQL, Python, and R feature among the requirements for this position.
- **Cloud and Data Engineering:** Azure, AWS, Databricks, and PySpark point to the importance of cloud platforms and large-scale data processing.
- **Data Analysis and Visualization:** Pandas, Jupyter, Excel, Tableau, and Power BI demonstrate the range of tools used for data analysis and reporting.

These results illustrate that high-paying Data Analyst positions can require a combination of programming, data processing, cloud, and visualization skills. 

### 3. Most In-Demand Skills for Data Analysts

**Question:** Which skills appear most frequently in remote Data Analyst job postings?

To identify the most in-demand skills, I joined the job postings table with the skills tables and used `COUNT()` to calculate how many job postings required each skill. I then grouped the results by skill and sorted them by demand.

```sql
SELECT
    skills,
    COUNT(job_postings_fact.job_id) AS job_demand_count
FROM job_postings_fact
INNER JOIN skills_job_dim
    ON job_postings_fact.job_id = skills_job_dim.job_id
INNER JOIN skills_dim
    ON skills_job_dim.skill_id = skills_dim.skill_id
WHERE
    job_title_short = 'Data Analyst'
    AND job_location = 'Anywhere'
GROUP BY skills
ORDER BY job_demand_count DESC
LIMIT 5;
```

**Top 5 most in-demand skills:**

| Skill | Job Demand Count |
|---|---:|
| SQL | 7,291 |
| Excel | 4,611 |
| Python | 4,330 |
| Tableau | 3,745 |
| Power BI | 2,609 |

**Key Findings:**

- **SQL:** The most frequently requested skill, appearing in 7,291 job postings.
- **Excel:** Ranks second with 4,611 job postings, highlighting the continued importance of spreadsheet skills.
- **Python:** Ranks third with 4,330 job postings, demonstrating strong demand for programming skills.
- **Data Visualization:** Tableau and Power BI complete the top five, emphasizing the importance of presenting and communicating data effectively.

Overall, SQL, Excel, and Python form a strong foundation for Data Analysts, while Tableau and Power BI highlight the demand for data visualization and reporting skills.

### 4. Skills Associated with Higher Salaries

**Question:** Which skills are associated with the highest average salaries?

For this analysis, I calculated the average yearly salary associated with each skill using the `AVG()` aggregate function. I excluded job postings without salary information, grouped the results by skill, and sorted them by average salary to identify the 25 highest-paying skills.

```sql
SELECT
    skills,
    ROUND(AVG(salary_year_avg), 0) AS avg_salary
FROM job_postings_fact
INNER JOIN skills_job_dim
    ON job_postings_fact.job_id = skills_job_dim.job_id
INNER JOIN skills_dim
    ON skills_job_dim.skill_id = skills_dim.skill_id
WHERE
    job_title_short = 'Data Analyst'
    AND salary_year_avg IS NOT NULL
GROUP BY skills
ORDER BY avg_salary DESC
LIMIT 25;
```

**Top 10 skills by average yearly salary:**

| Skill | Average Salary ($) |
|---|---:|
| SVN | 400,000 |
| Solidity | 179,000 |
| Couchbase | 160,515 |
| DataRobot | 155,486 |
| Golang | 155,000 |
| MXNet | 149,000 |
| dplyr | 147,633 |
| VMware | 147,500 |
| Terraform | 146,734 |
| Twilio | 138,500 |

**Key Findings:**

- **Highest Average Salary:** SVN leads the results with an average yearly salary of $400,000.
- **Specialized Technologies:** Skills such as Solidity, Couchbase, DataRobot, and MXNet feature among the highest-paying results.
- **Development and Infrastructure:** Golang, VMware, and Terraform indicate that knowledge extending beyond traditional data analysis tools can also be associated with higher salaries.

These results highlight the relationship between specialized technical skills and salary potential. However, a high average salary does not necessarily indicate high job demand, so salary should be considered alongside the number of job postings requiring each skill. Unlike the previous analyses, this query considers Data Analyst job postings across all locations, rather than filtering exclusively for remote opportunities.

### 5. Most Optimal Skills to Learn

**Question:** Which skills offer the best combination of salary and demand for remote Data Analyst positions?

To identify potentially valuable skills, I used two approaches:

- **CTE approach:** Used separate CTEs to calculate job demand and average salary for each skill, then combined the results.
- **Integrated query approach:** Calculated both metrics in a single query and used the `HAVING` clause to include only skills appearing in more than 10 job postings.

Both queries sort the results by average salary in descending order, followed by job demand.


```sql
WITH skills_demand AS (
    SELECT
        skills_dim.skill_id,
        skills_dim.skills,
        COUNT(job_postings_fact.job_id) AS job_demand_count
    FROM job_postings_fact
    INNER JOIN skills_job_dim
        ON job_postings_fact.job_id = skills_job_dim.job_id
    INNER JOIN skills_dim
        ON skills_job_dim.skill_id = skills_dim.skill_id
    WHERE
        job_title_short = 'Data Analyst'
        AND job_location = 'Anywhere'
        AND salary_year_avg IS NOT NULL
    GROUP BY skills_dim.skill_id
),

average_salary AS (
    SELECT
        skills_dim.skill_id,
        ROUND(AVG(salary_year_avg), 0) AS avg_salary
    FROM job_postings_fact
    INNER JOIN skills_job_dim
        ON job_postings_fact.job_id = skills_job_dim.job_id
    INNER JOIN skills_dim
        ON skills_job_dim.skill_id = skills_dim.skill_id
    WHERE
        job_title_short = 'Data Analyst'
        AND job_location = 'Anywhere'
        AND salary_year_avg IS NOT NULL
    GROUP BY skills_dim.skill_id
)

SELECT
    skills_demand.skill_id,
    skills,
    avg_salary,
    job_demand_count
FROM skills_demand
INNER JOIN average_salary
    ON skills_demand.skill_id = average_salary.skill_id
ORDER BY
    avg_salary DESC,
    job_demand_count DESC    
LIMIT 25;
```

```sql
SELECT
    skills_dim.skill_id,
    skills_dim.skills,
    COUNT(job_postings_fact.job_id) AS job_demand_count,
    ROUND(AVG(salary_year_avg), 0) AS avg_salary
FROM job_postings_fact
INNER JOIN skills_job_dim
    ON job_postings_fact.job_id = skills_job_dim.job_id
INNER JOIN skills_dim
    ON skills_job_dim.skill_id = skills_dim.skill_id
WHERE
    job_title_short = 'Data Analyst'
    AND job_location = 'Anywhere'
    AND salary_year_avg IS NOT NULL
GROUP BY skills_dim.skill_id
HAVING COUNT(job_postings_fact.job_id) > 10
ORDER BY
    avg_salary DESC,
    job_demand_count DESC
LIMIT 25;
```

**Top 10 results from the integrated query approach:**

| Skill ID | Skill | Average Salary ($) | Job Demand Count |
|---:|---|---:|---:|
| 8 | Go | 115,320 | 27 |
| 234 | Confluence | 114,210 | 11 |
| 97 | Hadoop | 113,193 | 22 |
| 80 | Snowflake | 112,948 | 37 |
| 74 | Azure | 111,225 | 34 |
| 77 | BigQuery | 109,654 | 13 |
| 76 | AWS | 108,317 | 32 |
| 4 | Java | 106,906 | 17 |
| 194 | SSIS | 106,683 | 12 |
| 233 | Jira | 104,918 | 20 |

**Key Findings:**

- **Highest Average Salary:** Go leads the results with an average yearly salary of $115,320 and appears in 27 job postings.
- **Cloud Technologies:** Snowflake, Azure, BigQuery, and AWS feature prominently, combining competitive average salaries with consistent job demand.
- **Data Engineering:** Hadoop and SSIS also appear among the results, highlighting opportunities beyond traditional data analysis tools.
- **Strong Demand:** Snowflake has the highest demand among these ten skills, appearing in 37 job postings, with an average salary of $112,948.

These results highlight skills that combine relatively high average salaries with a meaningful level of job demand, making them useful technologies to explore when planning a Data Analyst career.

**Comparison of the two approaches:**

The CTE approach considers all skills with available salary data, while the integrated query applies an additional `HAVING COUNT(job_postings_fact.job_id) > 10` condition. This filters out skills appearing in 10 or fewer job postings, focusing the results on skills with a higher level of demand.


## What I Learned

Throughout this project, I strengthened my SQL skills and gained practical experience working with job posting data.

Some of the key concepts I worked with include:

- **Complex Query Writing:** Practiced writing queries involving multiple `JOIN` operations and Common Table Expressions (CTEs).
- **Data Aggregation:** Used `GROUP BY` and aggregate functions such as `COUNT()` and `AVG()` to summarize and analyze data.
- **Data Filtering:** Applied `WHERE` and `HAVING` clauses to filter records and refine query results.
- **Sorting and Limiting Results:** Used `ORDER BY` and `LIMIT` to organize results and retrieve relevant information.
- **Analytical Thinking:** Learned to translate real-world questions into SQL queries and interpret the results to identify meaningful patterns.

## Conclusions

### Insights

The analysis revealed several useful insights about the Data Analyst job market:

1. **Top-Paying Jobs:** Remote Data Analyst positions offer a wide range of salary opportunities, with the highest-paying position in the results offering $650,000 annually.
2. **Skills for Top-Paying Jobs:** High-paying positions require a combination of programming, cloud, data processing, and visualization skills.
3. **Most In-Demand Skills:** SQL, Excel, and Python are the most frequently requested skills in remote Data Analyst job postings.
4. **Skills Associated with Higher Salaries:** Specialized technologies such as SVN, Solidity, Couchbase, and DataRobot appear among the skills with the highest average salaries.
5. **Optimal Skills to Learn:** Go, Hadoop, Snowflake, Azure, and AWS offer a combination of competitive average salaries and job demand. Snowflake stands out with the highest demand among the top 10 skills, appearing in 37 job postings with an average salary of $112,948.

### Closing Thoughts

This project provided an opportunity to apply SQL concepts to a real-world dataset and gain a better understanding of the Data Analyst job market.

By exploring job postings, salary information, and skill requirements, I learned how SQL can be used to investigate trends, compare opportunities, and answer practical questions.

The analysis also highlighted the importance of building a strong foundation in SQL while developing complementary skills in programming, data visualization, and cloud technologies.

Overall, this project strengthened my SQL knowledge and gave me practical experience in using data to explore career opportunities.

## Acknowledgements

This project was completed while following [Luke Barousse's SQL for Data Analytics course](https://lukebarousse.com/sql). The dataset and project guidance were provided as part of the course.