-- SQL Project - Cleaning and Preparing Layoff Data

SELECT * 
FROM world_layoffs.layoffs;

-- Step 1: Make a copy of the raw table to use for cleaning,
-- so the original data stays untouched in case we need it later.
CREATE TABLE world_layoffs.layoffs_staging 
LIKE world_layoffs.layoffs;

INSERT layoffs_staging 
SELECT * FROM world_layoffs.layoffs;

-- General data-cleaning flow:
-- 1. Find and remove duplicate records
-- 2. Standardize and correct inconsistent values
-- 3. Review and handle NULL values where needed
-- 4. Drop rows or columns that don’t add value to the analysis

-- 1. Find and remove duplicate records

-- First, quickly inspect the staging table
SELECT *
FROM world_layoffs.layoffs_staging
;

-- Generate a row number per group to help spot duplicates
SELECT company, industry, total_laid_off, `date`,
		ROW_NUMBER() OVER (
			PARTITION BY company, industry, total_laid_off, `date`
        ) AS row_num
	FROM 
		world_layoffs.layoffs_staging;

-- Wrap that logic in a subquery so we only see rows that appear more than once
SELECT *
FROM (
	SELECT company, industry, total_laid_off, `date`,
		ROW_NUMBER() OVER (
			PARTITION BY company, industry, total_laid_off, `date`
			) AS row_num
	FROM 
		world_layoffs.layoffs_staging
) duplicates
WHERE 
	row_num > 1;
    
-- Take a closer look at one specific company (Oda) to confirm if those rows are truly duplicates
SELECT *
FROM world_layoffs.layoffs_staging
WHERE company = 'Oda'
;

-- These look like valid separate entries, so we shouldn’t treat them as duplicates.
-- We’d need to review each potential duplicate carefully in a real scenario.

-- Now find the actual duplicated records with more detailed matching conditions
SELECT *
FROM (
	SELECT company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions,
		ROW_NUMBER() OVER (
			PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions
			) AS row_num
	FROM 
		world_layoffs.layoffs_staging
) duplicates
WHERE 
	row_num > 1;

-- These are the rows we want to remove, where the row number is greater than 1 (i.e., true duplicates).

-- One way is to use a CTE to mark duplicates and then delete from it
WITH DELETE_CTE AS 
(
SELECT *
FROM (
	SELECT company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions,
		ROW_NUMBER() OVER (
			PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions
			) AS row_num
	FROM 
		world_layoffs.layoffs_staging
) duplicates
WHERE 
	row_num > 1
)
DELETE
FROM DELETE_CTE
;

-- Another approach: use a CTE to assign row numbers,
-- then delete from the base table using those row numbers as a filter
WITH DELETE_CTE AS (
	SELECT company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions, 
    ROW_NUMBER() OVER (PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions) AS row_num
	FROM world_layoffs.layoffs_staging
)
DELETE FROM world_layoffs.layoffs_staging
WHERE (company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions, row_num) IN (
	SELECT company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions, row_num
	FROM DELETE_CTE
) AND row_num > 1;

-- Another practical method is:
-- 1) Add a column to store row numbers,
-- 2) Populate it,
-- 3) Delete any rows where the row number is greater than 1,
-- 4) Drop that helper column once we’re done.

ALTER TABLE world_layoffs.layoffs_staging ADD row_num INT;

SELECT *
FROM world_layoffs.layoffs_staging
;

-- Create a second staging table with an explicit row_num column included
CREATE TABLE `world_layoffs`.`layoffs_staging2` (
`company` text,
`location` text,
`industry` text,
`total_laid_off` INT,
`percentage_laid_off` text,
`date` text,
`stage` text,
`country` text,
`funds_raised_millions` int,
row_num INT
);

-- Insert data into the new staging table and calculate row_num on the way in
INSERT INTO `world_layoffs`.`layoffs_staging2`
(`company`,
`location`,
`industry`,
`total_laid_off`,
`percentage_laid_off`,
`date`,
`stage`,
`country`,
`funds_raised_millions`,
`row_num`)
SELECT `company`,
`location`,
`industry`,
`total_laid_off`,
`percentage_laid_off`,
`date`,
`stage`,
`country`,
`funds_raised_millions`,
		ROW_NUMBER() OVER (
			PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions
			) AS row_num
	FROM 
		world_layoffs.layoffs_staging;

-- Now that row_num is stored, remove all duplicated entries (row_num 2 and above)
DELETE FROM world_layoffs.layoffs_staging2
WHERE row_num >= 2;

SELECT * FROM world_layoffs.layoffs_staging2;

-- 2. Standardize Data (make values consistent and tidy)

SELECT * 
FROM world_layoffs.layoffs_staging2;

-- Check distinct values in industry to see if there are blanks or inconsistent entries
SELECT DISTINCT industry
FROM world_layoffs.layoffs_staging2
ORDER BY industry;

-- Review rows where industry is missing or an empty string
SELECT *
FROM world_layoffs.layoffs_staging2
WHERE industry IS NULL 
OR industry = ''
ORDER BY industry;

-- Inspect specific companies to understand what industry they should belong to
SELECT *
FROM world_layoffs.layoffs_staging2
WHERE company LIKE 'Bally%';

SELECT *
FROM world_layoffs.layoffs_staging2
WHERE company LIKE 'airbnb%';

-- Some companies (like Airbnb) clearly belong to a certain industry (e.g. travel),
-- but the industry column wasn’t filled in for every row.

-- To avoid manually fixing each row, we’ll let rows with the same company name
-- “fill in” the missing industry values.

-- First, turn empty strings into NULL so they’re easier to work with
UPDATE world_layoffs.layoffs_staging2
SET industry = NULL
WHERE industry = '';

-- Verify that all previously blank industries are now NULL
SELECT *
FROM world_layoffs.layoffs_staging2
WHERE industry IS NULL 
OR industry = ''
ORDER BY industry;

-- Use a self-join to copy industry values from non-null rows
-- to rows where industry is currently NULL but the company is the same.
UPDATE layoffs_staging2 t1
JOIN layoffs_staging2 t2
ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE t1.industry IS NULL
AND t2.industry IS NOT NULL;

-- Check again to confirm which industry values are still missing
SELECT *
FROM world_layoffs.layoffs_staging2
WHERE industry IS NULL 
OR industry = ''
ORDER BY industry;

-- ---------------------------------------------------

-- Next, standardize the “Crypto” industry so all variations use the same label
SELECT DISTINCT industry
FROM world_layoffs.layoffs_staging2
ORDER BY industry;

-- Normalize different Crypto spellings into a single value: 'Crypto'
UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry IN ('Crypto Currency', 'CryptoCurrency');

-- Confirm that the industry values are now consistent
SELECT DISTINCT industry
FROM world_layoffs.layoffs_staging2
ORDER BY industry;

-- --------------------------------------------------
-- Now review the full table again for other inconsistencies
SELECT *
FROM world_layoffs.layoffs_staging2;

-- One issue: the country column has both 'United States' and 'United States.'
-- (with a trailing period). Let’s clean that up.

SELECT DISTINCT country
FROM world_layoffs.layoffs_staging2
ORDER BY country;

-- Remove the trailing period from country names, if present
UPDATE layoffs_staging2
SET country = TRIM(TRAILING '.' FROM country);

-- Re-check distinct country values to make sure they match
SELECT DISTINCT country
FROM world_layoffs.layoffs_staging2
ORDER BY country;

-- Let’s also fix the date format so it’s stored as a proper DATE type
SELECT *
FROM world_layoffs.layoffs_staging2;

-- Convert the text-based date into a real date using STR_TO_DATE
UPDATE layoffs_staging2
SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y');

-- Now change the column type from text to DATE
ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;

SELECT *
FROM world_layoffs.layoffs_staging2;

-- 3. Review Null Values

-- The NULLs in total_laid_off, percentage_laid_off, and funds_raised_millions
-- look reasonable and may represent genuinely missing data.
-- Keeping them as NULL can actually help when doing analysis later.

-- So, for now, we’ll leave these NULL values as they are.

-- 4. Remove rows or columns that aren’t useful

-- Identify rows where total_laid_off is missing
SELECT *
FROM world_layoffs.layoffs_staging2
WHERE total_laid_off IS NULL;

-- Narrow it down to rows where *both* total_laid_off and percentage_laid_off are NULL,
-- since those records don’t tell us anything about layoffs.
SELECT *
FROM world_layoffs.layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

-- Remove rows that have neither total_laid_off nor percentage_laid_off populated,
-- since they don’t contribute to layoff analysis.
DELETE FROM world_layoffs.layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

SELECT * 
FROM world_layoffs.layoffs_staging2;

-- Drop the row_num helper column now that it has served its purpose
ALTER TABLE layoffs_staging2
DROP COLUMN row_num;

SELECT * 
FROM world_layoffs.layoffs_staging2;
