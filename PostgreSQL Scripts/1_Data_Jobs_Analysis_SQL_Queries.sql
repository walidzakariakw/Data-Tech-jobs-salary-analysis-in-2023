
-- caculates max, min, median, quartile, job rank by job title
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
----------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------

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
----------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------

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
----------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------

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
----------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------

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
----------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------

-- calculates difference between job postings with and without degree requirement
SELECT
    job_title_short,
    count(*) FILTER (WHERE job_no_degree_mention = 'false') As degree_required,
    count(*) FILTER (WHERE job_no_degree_mention = 'true') As no_degree_required
FROM job_postings_fact 
GROUP BY job_title_short
ORDER BY no_degree_required DESC
;
----------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------