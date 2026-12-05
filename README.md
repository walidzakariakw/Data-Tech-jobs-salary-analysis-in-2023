# Data & Tech Jobs Salary Analysis In 2023
## SUMMARY

**This project analyzes a comprehensive dataset of 2023 global Data & Tech job postings to uncover salary trends, in-demand roles, and geographic salary distribution. The goal was to build an interactive Excel, enterprise-grade analytical tool that allows users to explore the job market dynamically moving beyond static charts to a custom-built application experience with dynamic search engine and interactive VBA dropdown lists.**

![EXCEL Dashboard Demo](Assets/Excel_Dashboard_Demo.gif)
------------------------------------------------------------------------------
## How to use it?
1. Clone the repo through the command terminal or download it as zip file.
2. Download CSVs files from the link [Download Data CSVs files](https://drive.google.com/file/d/1GfJWXwdH3I9T48mmIJsOArJtPfjLqEdI/view?usp=sharing) 
2. Use PostgreSQL client or through pg_admin 4 to import CSVs files then run SQL Quires.
3. Open EXCEL Dashborad and click on edit content. 
4. Close the EXCEL Dashboard and make it trusted if needed, description in [click to see how to make it trusted](https://github.com/walidzakariakw/Data-Tech-jobs-salary-analysis-in-2023/tree/main/Data%20%26%20Tech%20Jobs%20Analysis%20Excel%20Dashboard/How%20to%20make%20the%20file%20trusted).
5. Now you are ready to use it. 
------------------------------------------------------------------------------
## Tech Stack & Skills Demonstrated
- **Database & Querying:** PostgreSQL (Advanced SQL)

- **Data Transformation:** Power Query (Excel)

- **Data Modeling:** Complex Formula Using IF, FILTER, XLOOKUP, etc.. (Excel)

- **Frontend / UI:** Advanced Excel VBA (Macros, Dynamic Search Engine)

- **Data Visualization:** Custom Excel Dashboard And Dynamic Charts 
------------------------------------------------------------------------------
## Key Business Insights
### 1. The "Contractor Premium" in Tech
Contrary to the traditional belief that full-time roles are the most lucrative, the data reveals that **Contractors command the highest median salary ($96,720)**, significantly outpacing Full-time employees ($79,200). This suggests that specialized tech talent can earn a premium by taking on short-term, high-impact contract roles rather than traditional employment.

### 2. The High Cost of Seniority
The salary gap between entry/mid-level roles and senior roles is massive. While Data Analysts average around $80,850, **Senior Data Scientists see a median salary jump to $152,000**. This steep ceiling (nearly double) highlights the high market demand for advanced machine learning and data engineering skills.

### 3. The "Degree Not Required" Trend
Using conditional aggregation to analyze the job_no_degree_mention field, the data shows a surprising volume of high-paying tech roles that do not explicitly require a formal degree. This indicates that the tech industry continues to shift toward skills-based hiring (portfolios, certifications, and practical experience) over traditional educational degree.

### 4. Geographic Pay Disparities
While remote work is prevalent, compensation is still heavily tied to geography. The geographical analysis revealed that North America and specific Western European countries dominate the salary landscape, with median tech salaries routinely exceeding $80,000–$100,000+, while other regions see significantly lower averages for the exact same job titles.

### 5. Seasonal Hiring Peaks (The "Q1 & Q3 Surge")
The monthly job posting matrix shows that hiring isn't evenly distributed across the year. There are distinct spikes in job postings during January/February (Q1) and August/September (Q3). This suggests that tech companies finalize their annual hiring budgets in Q1 and ramp up recruitment again before the end of the year.

------------------------------------------------------------------------------ 
------------------------------------------------------------------------------ 
## Creating Data Tables, Fetching The Data And Setting User Ownership

The code below creates tables with appropriate data types for each column as well as modeling the data by assigning a unique primary key (INT) type to avoid IDs duplicates and appropriate referencing by linking the foreign key in the [skills_dim.job_id] to the primary key of [job_postings_fact.job_id], This structure ensures data consistency and optimizes query performance.
<details>
    <summary><b>Click to view the SQL Code For Creating Data Tables</b></summary>

```sql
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
```
</details>

------------------------------------------------------------------------------
This script uses the high-performance COPY command to bulk load the raw CSV files into the PostgreSQL database. It explicitly defines the format, delimiters, and UTF-8 encoding to ensure accurate data parsing and prevent character errors.
<details>
    <summary><b>Click to view the SQL Code For Fetching The Data</b></summary>

```sql
-- Importing data into tables from CSV files
-- Note: Update the file path to match your local directory structure
COPY job_postings_fact 
FROM 'D:\Developer\SQL VS\Data_job_postings_analysis_project\csv_files\job_postings_fact.csv' 
WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

COPY skills_dim 
FROM 'D:\Developer\SQL VS\Data_job_postings_analysis_project\csv_files\skills_dim.csv' 
WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');
```
</details>

------------------------------------------------------------------------------
Verifying data integrity by confirming that all table constraints (Primary and Foreign Keys) were successfully created.
<details>
    <summary><b>Click to view the SQL Code For Checking Constraints Creation</b></summary>

```sql
-- Checking keys constraints in tables to verify that all constraints are correct
SELECT conname, contype
FROM pg_constraint
WHERE conrelid = 'job_postings_fact'::regclass;

SELECT conname, contype
FROM pg_constraint
WHERE conrelid = 'skills_dim'::regclass;
```
</details>

------------------------------------------------------------------------------
Assigns administrative ownership of the tables to the postgres user to ensure proper access control and security.
<details>
    <summary><b>Click to view the SQL Code For Setting User Ownership</b></summary>

```sql
-- Set ownership of the tables to the postgres user
ALTER TABLE public.skills_dim OWNER to postgres;
ALTER TABLE public.job_postings_fact OWNER to postgres;
```
</details>

------------------------------------------------------------------------------
------------------------------------------------------------------------------
## Data Queries And Insights

### 1- Calculates max, min, median, quartiles, job rank by Job Title
Using a CTE and percentile_cont functions, this script aggregates salary distributions (25th, 50th, and 75th percentiles) for each job title. The final output utilizes the RANK() window function to order job titles by their median salary.
<details>
    <summary><b>Click to view the SQL Code</b></summary>

```SQL
WITH job_aggregation AS(
SELECT DISTINCT
    job_title_short,
    MAX(yearly_avg_salary) AS max_salary,
    percentile_cont(0.25) WITHIN GROUP (ORDER BY yearly_avg_salary) AS QUART_25_PERCENT,
    percentile_cont(0.5) WITHIN GROUP (ORDER BY yearly_avg_salary) AS median_salary,
    percentile_cont(0.75) WITHIN GROUP (ORDER BY yearly_avg_salary) AS QUART_75_PERCENT,
    MIN(yearly_avg_salary) AS min_salary,
    round(stddev(yearly_avg_salary)::NUMERIC, 0) AS Standard_deviation
FROM job_postings_fact
GROUP BY job_title_short
ORDER BY median_salary ASC
)
SELECT 
    job_title_short,
    max_salary,
    QUART_25_PERCENT,
    median_salary,
    QUART_75_PERCENT,
    min_salary,
    Standard_deviation,
    RANK() OVER (ORDER BY median_salary) AS job_ranK
FROM job_aggregation 
ORDER BY job_ranK DESC
;
```
</details>

![job title aggergation functions](Assets/1_Job_salary_aggergate_functions_by_job_title.png)

**EXCEL formula, could be used with MIN, MAX, MEDIAN etc as well.**
The below is the calculation used to create the result in EXCEL Dashboard.
- I used FILTER() function along with SEARCH() function to look for the selected job title, country, job type.
- The ($V$2) cell contains value (All countries) to exclude country selection when we do not need the calculartion for specific country.
<details>
    <summary><b>Click to view the EXCEL Formula</b></summary>

```EXCEL   
=IFERROR(
  STDEV.S(
     FILTER(
             jobs[salary_year_avg],IF(
                 country=$V$2,
                    (jobs[job_title_short]=$D2)*
                    (ISNUMBER(SEARCH(type,jobs[job_schedule_type])))*
                    (jobs[salary_year_avg]<>0),
                    (jobs[job_title_short]=$D2)*
                    (jobs[job_country]=country)*
                    (ISNUMBER(SEARCH(type,jobs[job_schedule_type])))*
                    (jobs[salary_year_avg]<>0)
                    )
            )
        ),0
)
``` 
</details>

![EXCEL job title aggergation functions](Assets/1_EXCEL_job_title_aggergation_function.jpg)

-----------------------------------------------------------------------------
### 2- Calculates median salary by Job Type measured by Job Title
Because the job_schedule_type column often contains messy, combined strings (Full-time, Part-time), I used an array (unnest) combined with ILIKE pattern matching to accurately extract specific job types. The query also filters out any records where the salary is listed as 0 to prevent skewing the median. Finally, it uses percentile_cont(0.5) to find the true median salary for each category, ordered from highest to lowest.
<details>
    <summary><b>Click to view the SQL Code</b></summary>

```sql
-- calculates meidan salary by job type measured by job title
WITH target_types AS (
    SELECT unnest(ARRAY['Contractor', 'Full-time', 'Temp work', 'Part-time', 'Internship']) AS job_type
)
SELECT 
    t.job_type,
    percentile_cont(0.5) WITHIN GROUP (ORDER BY f.yearly_avg_salary) AS median_salary
FROM job_postings_fact AS f
JOIN target_types AS t 
  ON f.job_schedule_type ILIKE '%' || t.job_type || '%' 
WHERE f.job_title_short = 'Data Analyst'
  AND f.yearly_avg_salary <> 0 
GROUP BY t.job_type
ORDER BY median_salary DESC
;
```
</details>

![median salary by job_type](Assets/2_median_salary_by_job_type.png)

**EXCEL formula to calculate median salary by job type measured by country and job title.**
The below is the calculation used to create the result in EXCEL Dashboard.
- I used here FILTER() function along with IF() function to look for the selected job type, country, job title.
- The ($V$2) cell contains value (All countries) to exclude country selection when we do not need the calculartion for specific country.
<details>
    <summary><b>Click to view the EXCEL Formula</b></summary>

```EXCEL   
=MEDIAN(
   FILTER(
      jobs[salary_year_avg],
                    IF(country=$V$2,
                                 (ISNUMBER(SEARCH(AA2,jobs[job_schedule_type])))
                                 *(jobs[job_title_short]=title)*
                                 (jobs[salary_year_avg]<>0),
                                 (ISNUMBER(SEARCH(AA2,jobs[job_schedule_type])))*
                                 (jobs[job_title_short]=title)*
                                 (jobs[job_country]=country)*
                                 (jobs[salary_year_avg]<>0)
                     )
         )
)
```
</details>

![EXCEL median salary by job_type](Assets/2_EXCEL_meidan_salary_by_job_type.png)
-----------------------------------------------------------------------------
### 3- Calculates job postings count by month for all Job Titles measured by Job TYPE
This query calculates the monthly job posting volume (Jan–Dec) for 'Full-time' roles across all job titles. It uses CTEs and conditional aggregation (FILTER) to pivot the data into distinct month columns
<details>
    <summary><b>Click to view the SQL Code</b></summary>

```SQL
-- calculates job postings count by month for all job titles measured by job type
with target_type as(
    SELECT 
        unnest(ARRAY['Contractor', 'Full-time', 'Temp work', 'Part-time', 'Internship']) AS job_type
)
SELECT 
    DISTINCT job_title_short,
    t.job_type,
    count(*) AS count_job_postings,
    COUNT(*) FILTER (WHERE (EXTRACT(MONTH FROM job_posted_date)) = 1) AS JAN,
    COUNT(*) FILTER (WHERE (EXTRACT(MONTH FROM job_posted_date)) = 2) AS FEB,
    COUNT(*) FILTER (WHERE (EXTRACT(MONTH FROM job_posted_date)) = 3) AS MAR,
    COUNT(*) FILTER (WHERE (EXTRACT(MONTH FROM job_posted_date)) = 4) AS APR,
    COUNT(*) FILTER (WHERE (EXTRACT(MONTH FROM job_posted_date)) = 5) AS MAY,
    COUNT(*) FILTER (WHERE (EXTRACT(MONTH FROM job_posted_date)) = 6) AS JUN,
    COUNT(*) FILTER (WHERE (EXTRACT(MONTH FROM job_posted_date)) = 7) AS JUL,
    COUNT(*) FILTER (WHERE (EXTRACT(MONTH FROM job_posted_date)) = 8) AS AUG,
    COUNT(*) FILTER (WHERE (EXTRACT(MONTH FROM job_posted_date)) = 9) AS SEP,
    COUNT(*) FILTER (WHERE (EXTRACT(MONTH FROM job_posted_date)) = 10) AS OCT,
    COUNT(*) FILTER (WHERE (EXTRACT(MONTH FROM job_posted_date)) = 11) AS NOV,
    COUNT(*) FILTER (WHERE (EXTRACT(MONTH FROM job_posted_date)) = 12) AS DEC
FROM job_postings_fact AS j
JOIN target_type AS t
ON j.job_schedule_type ILIKE '%' || t.job_type || '%' 
WHERE t.job_type = 'Full-time'
GROUP BY job_title_short, t.job_type
;
```
</details>

![job count by month](Assets/3_job_count_by_months.png)

**EXCEL formula to count job postings for job titles by total count and by month.**
The below is the calculation used to create the result in EXCEL Dashboard.
- I used here SUMPROCUCT() function to sum all true and false value when IF() function calculates them in the array, then you get the total count from SUMPRODUCT() function.
- For the month version i extracted the month from the Date.timestamp first by using TEXT(date, "mmm") then used the same SUMPRODUCT() function to sum all true values when i meets the condition for the specific month.
<details>
    <summary><b>Click to view the EXCEL Formula</b></summary>
    
```EXCEL 
-- Below to calculate total job postings count for each job titles for the whole 2023 year
=SUMPRODUCT(
        IF(country=$V$2,
               (jobs[job_title_short]=$D2)*
               (ISNUMBER(SEARCH(type,jobs[job_schedule_type]))*
               (jobs[salary_year_avg]<>0)),
               (jobs[job_title_short]=$D2)*
               (jobs[job_country]=country)*
               (ISNUMBER(SEARCH(type,jobs[job_schedule_type])))
               *(jobs[salary_year_avg]<>0)
         )
)

-- Below to calculate job positngs count for each job titles for each month in the year of 2023
=SUMPRODUCT(
    IF(
        (TEXT($B$2#,"mmm")=I$1)*($A$2#=$D2),
                        IF(country=$V$2,
                            (jobs[job_title_short]=$D2)*
                            (ISNUMBER(SEARCH(type,jobs[job_schedule_type]))*
                            (jobs[salary_year_avg]<>0)),
                            (jobs[job_title_short]=$D2)*
                            (jobs[job_country]=country)*
                            (ISNUMBER(SEARCH(type,jobs[job_schedule_type]))*
                            (jobs[salary_year_avg]<>0))
                        )
     )
)


```
</details>

![EXCEL job count by month](Assets/3_EXCEL_job_count_by_month.png)
-----------------------------------------------------------------------------
### 4- Calculates median salary for all countries measured by Job Type and Job Title
This query calculates the median salary for 'Data Analyst' roles by country. It filters exclusively for Full-time positions and returns the top 10 highest-paying countries.
<details>
    <summary><b>Click to view the SQL Code</b></summary>

```sql
-- calculates median salary for all countries measured by job type and job title
with target_type as(
    SELECT 
        unnest(ARRAY['Contractor', 'Full-time', 'Temp work', 'Part-time', 'Internship']) AS job_type
)
SELECT
    DISTINCT job_country,
    percentile_cont(0.5) WITHIN GROUP (ORDER BY yearly_avg_salary) AS median_salary
FROM job_postings_fact AS j
JOIN target_type AS t
ON j.job_schedule_type ILIKE '%' || t.job_type || '%' 
WHERE t.job_type = 'Full-time' 
    AND job_title_short = 'Data Analyst'
GROUP BY job_country
ORDER BY median_salary DESC
LIMIT 10
;
```
</details>

![Top 10 country by_meidan_salary](Assets/4_Top_10_country_by_meidan_salary_.png)

**EXCEL formula to calculate median salary by country .**
The below is the calculation used to create the result in EXCEL Dashboard.
- I used here FILTER() function to filter the data by job title and job type.
- Used MEDIAN() function to get the median salary for the filtered data bove.
<details>
    <summary><b>Click to view the EXCEL Formula</b></summary>
    
```EXCEL 
=MEDIAN(
FILTER(jobs[salary_year_avg],
               (jobs[job_country]=$V3)*(jobs[job_title_short]=title)*
               (ISNUMBER(SEARCH(type,jobs[job_schedule_type])))*
               (jobs[salary_year_avg]<>0)
      )
)
```
</details>

![EXCEL top 10 country by median salary](Assets/4_EXCEL_top_10_country_by_median_salary.png)

-----------------------------------------------------------------------------
### 5- Calculates max, median, min salaries for all platforms job postings
This query calculates the minimum, median, and maximum salary ranges for the top 10 job platforms. It focuses exclusively on Full-time roles to compare which platforms offer the best pay.
<details>
    <summary><b>Click to view the SQL Code</b></summary>

```sql
-- calculates max, median, min salaries for all platforms job postings
with target_type as(
    SELECT 
        unnest(ARRAY['Contractor', 'Full-time', 'Temp work', 'Part-time', 'Internship']) AS job_type
)
SELECT
    job_via AS platform,
    MIN(yearly_avg_salary) AS min_salary,
    percentile_cont(0.5) WITHIN GROUP (ORDER BY yearly_avg_salary) AS median_salary,
    MAX(yearly_avg_salary) AS max_salary
FROM job_postings_fact AS j
JOIN target_type AS t
ON j.job_schedule_type ILIKE '%' || t.job_type || '%' 
WHERE t.job_type = 'Full-time' 
GROUP BY platform
ORDER BY median_salary DESC
LIMIT 10
;
```
</details>

![top_10_platforms_by_median_salary](Assets/5_top_10_platforms_by_median_salary.png)

**EXCEL formula to calculate median salary by platfom for job title.**
The below is the calculation used to create the result in EXCEL Dashboard.
- I used here FILTER() function to filter the data by platform, job title and job type.
- Used MEDIAN() function to get the median salary for the filtered data bove.
- The ($V$2) cell contains value (All countries) to exclude country selection when we do not need the calculartion for specific country.
<details>
    <summary><b>Click to view the EXCEL Formula</b></summary>
    
```EXCEL 
=MEDIAN(
    IF(country=$V$2,
        IF(
            (jobs[job_via]=AF2)*
            (jobs[job_title_short]=title)*
            (ISNUMBER(SEARCH(type,jobs[job_schedule_type])))*
            (jobs[salary_year_avg]<>0),jobs[salary_year_avg]),
        IF(
            (jobs[job_via]=AF2)*
            (jobs[job_title_short]=title)*
            (ISNUMBER(SEARCH(type,jobs[job_schedule_type])))*
            (jobs[job_country]=country)*
            (jobs[salary_year_avg]<>0),jobs[salary_year_avg])
    )
)
```
</details>

![Assets/5 EXCEL platform search](Assets/5_EXCEL_platform_search.png)

-----------------------------------------------------------------------------
### 6- Calculates the difference between job postings count with and without degree requirement
Using conditional aggregation (FILTER), this query calculates the split between degree-required and no-degree-required job postings then order them by highest job count.
<details>
    <summary><b>Click to view the SQL Code</b></summary>

```sql
-- calculates difference between job postings count with and without degree requirement
SELECT
    job_title_short,
    count(*) FILTER (WHERE job_no_degree_mention = 'false') As degree_required,
    count(*) FILTER (WHERE job_no_degree_mention = 'true') As no_degree_required
FROM job_postings_fact 
GROUP BY job_title_short
ORDER BY no_degree_required DESC
;
```
</details>

![degree vs no degree by job title](Assets/6_degree_vs_no_degree_by_job_title.png)
-----------------------------------------------------------------------------