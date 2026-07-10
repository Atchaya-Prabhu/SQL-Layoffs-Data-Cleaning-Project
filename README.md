# 🗃️ MySQL Layoffs Data Cleaning Project

> **SQL | MySQL | Data Cleaning | Data Preparation | Data Quality**

This project demonstrates a complete **data cleaning workflow** using **MySQL**. Starting with a raw layoffs dataset, I applied SQL techniques to identify and remove duplicate records, standardize inconsistent values, handle missing data, convert data types, and prepare the dataset for downstream analytics.

---

# 📋 Table of Contents

- About the Project
- Tech Stack
- Project Workflow
- Data Cleaning Process
- Key SQL Techniques
- Project Structure
- How to Run
- Key Learnings
- Connect with Me

---

# 📝 About the Project

Real-world datasets are rarely clean. Before performing analysis or building dashboards, data must be validated, standardized, and transformed into a reliable format.

In this project, I performed end-to-end data cleaning on a layoffs dataset entirely in **MySQL**, following industry-standard data quality practices.

The final output is a clean dataset that is ready for reporting, business intelligence, or exploratory data analysis.

---

# 🛠️ Tech Stack

- **MySQL**
- **MySQL Workbench**
- **SQL**
- Window Functions
- Common Table Expressions (CTEs)
- Joins
- Data Cleaning Techniques

---

# ⚙️ Project Workflow

The project follows a structured data cleaning process:

### Phase 1 — Data Preparation

- Created a staging table from the raw dataset
- Preserved the original data for backup and auditing

### Phase 2 — Data Cleaning

- Removed duplicate records
- Standardized inconsistent values
- Handled NULL and blank values
- Corrected data types
- Removed unnecessary records
- Produced a clean analytics-ready dataset

---

# 🧹 Data Cleaning Process

## ✅ 1. Created a Staging Table

- Copied the raw layoffs table into a staging table
- Preserved the original dataset before making modifications

---

## ✅ 2. Removed Duplicate Records

Used **ROW_NUMBER()** with window functions to identify duplicate rows based on multiple business columns.

Applied multiple duplicate detection techniques including:

- Window Functions
- Common Table Expressions (CTEs)
- Staging tables with helper columns

Removed duplicate records while preserving the original data.

---

## ✅ 3. Standardized Data

Improved data consistency by:

- Converting blank values to NULL
- Standardizing industry names
- Normalizing "Crypto Currency" and "CryptoCurrency" into **Crypto**
- Removing trailing punctuation from country names
- Cleaning text values

---

## ✅ 4. Handled Missing Values

- Converted blank strings into NULL values
- Populated missing industry values using self joins
- Reviewed remaining NULL values for business relevance

---

## ✅ 5. Converted Data Types

Converted the **Date** column from text format into a proper SQL **DATE** datatype using:

- `STR_TO_DATE()`
- `ALTER TABLE`

---

## ✅ 6. Removed Unnecessary Records

Deleted rows where both:

- Total Laid Off
- Percentage Laid Off

were missing since they provided no analytical value.

---

## ✅ 7. Final Cleanup

Dropped temporary helper columns after the cleaning process was complete.

---

# 💡 Key SQL Techniques Used

- CREATE TABLE
- INSERT INTO
- UPDATE
- DELETE
- ALTER TABLE
- ROW_NUMBER()
- PARTITION BY
- Window Functions
- Common Table Expressions (CTEs)
- Self Joins
- STR_TO_DATE()
- TRIM()
- NULL Handling
- Data Standardization

---

# 📂 Project Structure

```
MySQL-Layoffs-Data-Cleaning/
│
├── layoffs.csv
├── layoffs_cleaning.sql
├── README.md
```

---

# 🚀 How to Run

1. Import the **layoffs.csv** dataset into MySQL.

2. Execute the SQL script sequentially.

3. The script will:

- Create staging tables
- Remove duplicate records
- Standardize data
- Handle missing values
- Convert data types
- Produce a clean dataset ready for analysis

---

# 🎯 Skills Demonstrated

- SQL Data Cleaning
- Data Preparation
- Data Quality
- Data Validation
- Window Functions
- Common Table Expressions (CTEs)
- Self Joins
- Data Transformation
- Data Standardization
- MySQL

---

# 🎓 Key Learnings

Through this project, I strengthened my understanding of:

- Designing repeatable data cleaning workflows
- Identifying and removing duplicate records
- Working with real-world inconsistent datasets
- Handling missing values using SQL
- Standardizing categorical data
- Converting and validating data types
- Preparing datasets for analytics and business intelligence

---

# 📬 Connect With Me

📧 **Email:** atchayaprabhu17@gmail.com

💼 **LinkedIn:**  
https://www.linkedin.com/in/atchayaprabhu17/

💻 **GitHub:**  
https://github.com/Atchaya-Prabhu

⭐ If you found this project helpful, feel free to star the repository!
