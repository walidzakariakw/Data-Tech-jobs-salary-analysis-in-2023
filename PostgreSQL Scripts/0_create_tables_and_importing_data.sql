-- Create skills_dim table with primary key (job_id)
CREATE TABLE public.job_postings_fact
(
    job_id INT PRIMARY KEY,
    job_title_short VARCHAR(255),
    job_title TEXT,
    job_location TEXT,
    job_via TEXT,
    job_schedule_type TEXT,
    job_work_from_home BOOLEAN,
    search_location TEXT,
    job_posted_date TIMESTAMP,
    job_no_degree_mention BOOLEAN,
    job_health_insurance BOOLEAN,
    job_country TEXT,
    salary_rate TEXT,
    yearly_avg_salary NUMERIC,
    company_name TEXT
);

-- Create skills_dim table with foreign key referencing job_postings_fact (job_id).
CREATE TABLE public.skills_dim
(
    job_id INT REFERENCES job_postings_fact (job_id),
    job_skills TEXT
);


-- Set ownership of the tables to the postgres user
ALTER TABLE public.skills_dim OWNER to postgres;
ALTER TABLE public.job_postings_fact OWNER to postgres;


--------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------


-- Importing data into tables from csv files 
COPY job_postings_fact 
FROM 'D:\Developer\SQL VS\Data_job_postings_analysis_project\csv_files\job_postings_fact.csv' 
WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

COPY skills_dim 
FROM 'D:\Developer\SQL VS\Data_job_postings_analysis_project\csv_files\skills_dim.csv' 
WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

--------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------

-- Adding primary and foreign keys to tables to enhance performance and improve data accuracy 

ALTER TABLE job_postings_fact
ADD PRIMARY KEY (job_id);

ALTER TABLE skills_dim
ADD PRIMARY KEY (skill_id);

ALTER TABLE skills_dim
ADD FOREIGN KEY (job_id) REFERENCES job_postings_fact (job_id);

--------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------

-- Checking keys constraints in tables to verify that all constraints are correct
SELECT conname, contype
FROM pg_constraint
WHERE conrelid = 'job_postings_fact'::regclass;

SELECT conname, contype
FROM pg_constraint
WHERE conrelid = 'skills_dim'::regclass;

--------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------