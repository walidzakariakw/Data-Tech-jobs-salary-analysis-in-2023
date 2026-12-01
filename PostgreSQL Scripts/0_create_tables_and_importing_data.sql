-- Create company_dim table with primary key (i disabled the primary key to prevent relevece errors during fetching the date)
CREATE TABLE public.company_dim
(
    company_id INT, --PRIMARY KEY,
    name TEXT,
    link TEXT,
    link_google TEXT,
    thumbnail TEXT
);

-- Create skills_dim table with primary key (i disabled the primary key to prevent relevece errors during fetching the date)
CREATE TABLE public.skills_dim
(
    skill_id INT, --PRIMARY KEY,
    skills TEXT,
    type TEXT
);

-- Create job_postings_fact table with primary key (i disabled the primary/foreign keys to prevent relevece errors during fetching the date)
CREATE TABLE public.job_postings_fact
(
    job_id INT, --PRIMARY KEY,
    company_id INT,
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
    salary_year_avg NUMERIC,
    salary_hour_avg NUMERIC
    --FOREIGN KEY (company_id) REFERENCES public.company_dim (company_id)
);

-- Create skills_job_dim table with a composite primary key and foreign keys (i disabled the primary/foreign keys to prevent relevece errors during fetching the date)
CREATE TABLE public.skills_job_dim
(
    job_id INT,
    skill_id INT
    /*PRIMARY KEY (job_id, skill_id),
    FOREIGN KEY (job_id) REFERENCES public.job_postings_fact (job_id),
    FOREIGN KEY (skill_id) REFERENCES public.skills_dim (skill_id)*/
);

-- Set ownership of the tables to the postgres user
ALTER TABLE public.company_dim OWNER to postgres;
ALTER TABLE public.skills_dim OWNER to postgres;
ALTER TABLE public.job_postings_fact OWNER to postgres;
ALTER TABLE public.skills_job_dim OWNER to postgres;

-- Create indexes on foreign key columns for better performance
CREATE INDEX idx_company_id ON public.job_postings_fact (company_id);
CREATE INDEX idx_skill_id ON public.skills_job_dim (skill_id);
CREATE INDEX idx_job_id ON public.skills_job_dim (job_id);

--------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------


-- Importing data into tables from csv files 
COPY job_postings_fact 
FROM 'D:\Developer\SQL VS\Data_job_postings_analysis_project\csv_files\job_postings_fact.csv' 
WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

COPY company_dim 
FROM 'D:\Developer\SQL VS\Data_job_postings_analysis_project\csv_files\company_dim.csv' 
WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

COPY skills_dim 
FROM 'D:\Developer\SQL VS\Data_job_postings_analysis_project\csv_files\skills_dim.csv' 
WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

COPY skills_job_dim 
FROM 'D:\Developer\SQL VS\Data_job_postings_analysis_project\csv_files\skills_job_dim.csv' 
WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

--------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------

-- Adding primary and foreign keys to tables to enhance performance and improve data accuracy 
ALTER TABLE company_dim
ADD PRIMARY KEY (company_id);

ALTER TABLE job_postings_fact
ADD PRIMARY KEY (job_id);

ALTER TABLE skills_dim
ADD PRIMARY KEY (skill_id);

ALTER TABLE skills_job_dim
ADD PRIMARY KEY (job_id, skill_id);


ALTER TABLE job_postings_fact
ADD FOREIGN KEY (company_id) REFERENCES company_dim (company_id);

ALTER TABLE skills_job_dim
ADD FOREIGN KEY (job_id) REFERENCES job_postings_fact (job_id);

ALTER TABLE skills_job_dim
ADD FOREIGN KEY (skill_id) REFERENCES skills_dim (skill_id);

--------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------

-- Checking keys constraints in tables to verify that all constraints are correct
SELECT conname, contype
FROM pg_constraint
WHERE conrelid = 'job_postings_fact'::regclass;

SELECT conname, contype
FROM pg_constraint
WHERE conrelid = 'company_dim'::regclass;

SELECT conname, contype
FROM pg_constraint
WHERE conrelid = 'skills_dim'::regclass;

SELECT conname, contype
FROM pg_constraint
WHERE conrelid = 'skills_job_dim'::regclass;

--------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------