--table for january job postings
create table january_jobs AS
    SELECT *
    from job_postings_fact
    where extract(month from job_posted_date) = 1;

--table for febuary job postings
create table febuary_jobs AS
    select *
    from job_postings_fact
    where extract(month from job_posted_date) = 2;


--table for march job postings
create table march_jobs AS
    select *
    from job_postings_fact
    where extract(month from job_posted_date) = 3;

select *
from march_jobs
limit 10;    

select *
from febuary_jobs
limit 10;

--case statement
select 
    COUNT(job_id) AS number_of_jobs,
    CASE
        WHEN job_location = 'Anywhere' then 'Remote'
        WHEN job_location = 'New York, NY' then 'Local'
        ELSE 'Onsite'
        END AS job_category
from 
    job_postings_fact
where 
    job_title_short = 'Data Analyst'  
GROUP BY job_category;

    
        

