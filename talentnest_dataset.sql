-- =====================================================
-- Window Functions - DAY 2 : ROW_NUMBER, RANK, DENSE_RANK, NTILE
-- Business: "TalentNest" - an IT services company, HR & sales analytics (simulated data)
-- Run this whole file in MySQL Workbench (MySQL 8.0+)
-- Tables : employees, job_applications, rep_sales
-- Salaries are annual CTC in rupees. Note: several salaries are deliberately TIED.
-- =====================================================

CREATE DATABASE IF NOT EXISTS talentnest_db;
USE talentnest_db;

DROP TABLE IF EXISTS rep_sales;
DROP TABLE IF EXISTS job_applications;
DROP TABLE IF EXISTS employees;

-- -----------------------------------------------------
-- 1) employees : 40 employees in 6 departments
-- -----------------------------------------------------
CREATE TABLE employees (
    emp_id      INT PRIMARY KEY,
    emp_name    VARCHAR(40),
    department  VARCHAR(20),
    city        VARCHAR(20),
    job_level   VARCHAR(5),                     -- L1 (junior) ... L5 (senior)
    salary      INT,                            -- annual CTC in rupees
    join_date   DATE
);

INSERT INTO employees VALUES
    (1, 'Aarav Mehta', 'Engineering', 'Bengaluru', 'L5', 3600000, '2019-04-15'),
    (2, 'Ishita Rao', 'Engineering', 'Bengaluru', 'L4', 2800000, '2020-07-01'),
    (3, 'Rohan Kulkarni', 'Engineering', 'Pune', 'L4', 2800000, '2021-01-11'),
    (4, 'Sneha Iyer', 'Engineering', 'Hyderabad', 'L3', 2150000, '2021-09-20'),
    (5, 'Vikram Nair', 'Engineering', 'Bengaluru', 'L3', 2150000, '2022-02-14'),
    (6, 'Kavya Reddy', 'Engineering', 'Hyderabad', 'L3', 1980000, '2022-06-06'),
    (7, 'Aditya Joshi', 'Engineering', 'Pune', 'L2', 1450000, '2023-03-13'),
    (8, 'Meera Pillai', 'Engineering', 'Bengaluru', 'L2', 1450000, '2023-08-21'),
    (9, 'Harsh Vardhan', 'Engineering', 'Gurugram', 'L1', 980000, '2024-07-08'),
    (10, 'Tanvi Deshpande', 'Engineering', 'Pune', 'L1', 950000, '2025-01-06'),
    (11, 'Neha Kapoor', 'Data', 'Gurugram', 'L5', 3200000, '2019-11-04'),
    (12, 'Arjun Malhotra', 'Data', 'Bengaluru', 'L4', 2600000, '2020-10-12'),
    (13, 'Pooja Sharma', 'Data', 'Hyderabad', 'L3', 2050000, '2021-12-01'),
    (14, 'Siddharth Jain', 'Data', 'Pune', 'L3', 2050000, '2022-05-16'),
    (15, 'Riya Banerjee', 'Data', 'Bengaluru', 'L2', 1500000, '2023-06-19'),
    (16, 'Kunal Bhatia', 'Data', 'Gurugram', 'L2', 1380000, '2024-02-05'),
    (17, 'Ananya Ghosh', 'Data', 'Hyderabad', 'L1', 1050000, '2025-03-17'),
    (18, 'Rahul Verma', 'Sales', 'Gurugram', 'L4', 2400000, '2018-08-20'),
    (19, 'Simran Kaur', 'Sales', 'Gurugram', 'L3', 1800000, '2020-03-09'),
    (20, 'Deepak Chauhan', 'Sales', 'Pune', 'L3', 1800000, '2021-07-26'),
    (21, 'Nikhil Agarwal', 'Sales', 'Bengaluru', 'L3', 1800000, '2022-01-10'),
    (22, 'Priya Menon', 'Sales', 'Hyderabad', 'L2', 1250000, '2022-11-14'),
    (23, 'Manish Tiwari', 'Sales', 'Gurugram', 'L2', 1200000, '2023-04-03'),
    (24, 'Shruti Saxena', 'Sales', 'Pune', 'L1', 850000, '2024-09-02'),
    (25, 'Gaurav Yadav', 'Sales', 'Bengaluru', 'L1', 820000, '2025-06-16'),
    (26, 'Nisha Arora', 'Marketing', 'Gurugram', 'L4', 2300000, '2019-06-10'),
    (27, 'Karan Sethi', 'Marketing', 'Bengaluru', 'L3', 1700000, '2021-02-22'),
    (28, 'Aditi Mishra', 'Marketing', 'Pune', 'L2', 1300000, '2022-08-29'),
    (29, 'Varun Chopra', 'Marketing', 'Hyderabad', 'L2', 1300000, '2023-10-09'),
    (30, 'Zoya Khan', 'Marketing', 'Gurugram', 'L1', 900000, '2025-02-24'),
    (31, 'Rekha Nambiar', 'HR', 'Bengaluru', 'L4', 2100000, '2018-01-15'),
    (32, 'Amit Pandey', 'HR', 'Pune', 'L3', 1450000, '2020-05-18'),
    (33, 'Divya Bhatt', 'HR', 'Hyderabad', 'L2', 1100000, '2023-01-30'),
    (34, 'Sakshi Goyal', 'HR', 'Gurugram', 'L1', 780000, '2025-04-21'),
    (35, 'Suresh Raghavan', 'Finance', 'Bengaluru', 'L5', 3000000, '2017-09-11'),
    (36, 'Anjali Dubey', 'Finance', 'Gurugram', 'L4', 2350000, '2020-01-06'),
    (37, 'Mohit Bansal', 'Finance', 'Pune', 'L3', 1750000, '2021-10-18'),
    (38, 'Swati Kulkarni', 'Finance', 'Hyderabad', 'L3', 1750000, '2022-07-04'),
    (39, 'Rajat Sinha', 'Finance', 'Bengaluru', 'L2', 1200000, '2023-12-11'),
    (40, 'Farhan Qureshi', 'Finance', 'Hyderabad', 'L1', 880000, '2025-08-04');

-- -----------------------------------------------------
-- 2) job_applications : 30 applications, some candidates applied more than once
-- -----------------------------------------------------
CREATE TABLE job_applications (
    app_id          INT PRIMARY KEY,
    candidate_name  VARCHAR(40),
    email           VARCHAR(60),                -- same email = same person
    role_applied    VARCHAR(30),
    source          VARCHAR(20),                -- LinkedIn, Naukri, Referral, Careers Page
    applied_on      DATE
);

INSERT INTO job_applications VALUES
    (1, 'Rakesh Pal', 'rakesh.pal@gmail.com', 'Data Analyst', 'LinkedIn', '2026-09-02'),
    (2, 'Sana Mirza', 'sana.mirza@gmail.com', 'Backend Developer', 'Naukri', '2026-09-03'),
    (3, 'Tarun Bedi', 'tarun.bedi@yahoo.com', 'Sales Executive', 'Referral', '2026-09-04'),
    (4, 'Rakesh Pal', 'rakesh.pal@gmail.com', 'Data Analyst', 'Naukri', '2026-09-10'),
    (5, 'Jyoti Rawat', 'jyoti.rawat@gmail.com', 'HR Executive', 'Careers Page', '2026-09-11'),
    (6, 'Mehul Shah', 'mehul.shah@outlook.com', 'Data Analyst', 'LinkedIn', '2026-09-12'),
    (7, 'Sana Mirza', 'sana.mirza@gmail.com', 'Backend Developer', 'LinkedIn', '2026-09-15'),
    (8, 'Ankit Rana', 'ankit.rana@gmail.com', 'Frontend Developer', 'Naukri', '2026-09-16'),
    (9, 'Pallavi Joshi', 'pallavi.joshi@gmail.com', 'Marketing Associate', 'Careers Page', '2026-09-18'),
    (10, 'Rakesh Pal', 'rakesh.pal@gmail.com', 'Data Analyst', 'Careers Page', '2026-09-22'),
    (11, 'Imran Qadri', 'imran.qadri@gmail.com', 'Backend Developer', 'Referral', '2026-09-23'),
    (12, 'Nidhi Kohli', 'nidhi.kohli@yahoo.com', 'Data Analyst', 'LinkedIn', '2026-09-25'),
    (13, 'Tarun Bedi', 'tarun.bedi@yahoo.com', 'Sales Executive', 'LinkedIn', '2026-09-29'),
    (14, 'Varsha Nair', 'varsha.nair@gmail.com', 'Finance Analyst', 'Naukri', '2026-10-01'),
    (15, 'Mehul Shah', 'mehul.shah@outlook.com', 'Data Analyst', 'Naukri', '2026-10-03'),
    (16, 'Kabir Anand', 'kabir.anand@gmail.com', 'Frontend Developer', 'LinkedIn', '2026-10-05'),
    (17, 'Ankit Rana', 'ankit.rana@gmail.com', 'Frontend Developer', 'LinkedIn', '2026-10-06'),
    (18, 'Lavanya S', 'lavanya.s@gmail.com', 'HR Executive', 'Referral', '2026-10-08'),
    (19, 'Pallavi Joshi', 'pallavi.joshi@gmail.com', 'Marketing Associate', 'LinkedIn', '2026-10-09'),
    (20, 'Dev Malhotra', 'dev.malhotra@gmail.com', 'Sales Executive', 'Naukri', '2026-10-12'),
    (21, 'Sana Mirza', 'sana.mirza@gmail.com', 'Backend Developer', 'Referral', '2026-10-14'),
    (22, 'Ritika Paul', 'ritika.paul@gmail.com', 'Finance Analyst', 'Careers Page', '2026-10-15'),
    (23, 'Yash Thakur', 'yash.thakur@gmail.com', 'Data Analyst', 'LinkedIn', '2026-10-17'),
    (24, 'Nidhi Kohli', 'nidhi.kohli@yahoo.com', 'Data Analyst', 'Naukri', '2026-10-20'),
    (25, 'Arnav Gill', 'arnav.gill@gmail.com', 'Backend Developer', 'LinkedIn', '2026-10-22'),
    (26, 'Esha Gupta', 'esha.gupta@gmail.com', 'Marketing Associate', 'Naukri', '2026-10-24'),
    (27, 'Kabir Anand', 'kabir.anand@gmail.com', 'Frontend Developer', 'Careers Page', '2026-10-27'),
    (28, 'Om Prakash', 'om.prakash@gmail.com', 'Sales Executive', 'Referral', '2026-10-28'),
    (29, 'Tanya Bose', 'tanya.bose@gmail.com', 'Data Analyst', 'LinkedIn', '2026-10-30'),
    (30, 'Yash Thakur', 'yash.thakur@gmail.com', 'Data Analyst', 'Referral', '2026-11-02');

-- -----------------------------------------------------
-- 3) rep_sales : quarterly sales of 12 reps in 4 regions (48 rows)
-- -----------------------------------------------------
CREATE TABLE rep_sales (
    rep_id        INT,
    rep_name      VARCHAR(40),
    region        VARCHAR(10),                  -- North, South, East, West
    quarter       VARCHAR(7),                   -- '2026-Q1' ... '2026-Q4'
    sales_amount  INT                           -- rupees
);

INSERT INTO rep_sales VALUES
    (101, 'Ajay Thakur', 'North', '2026-Q1', 2100000),
    (102, 'Bhavna Sood', 'North', '2026-Q1', 2950000),
    (103, 'Chetan Rawal', 'North', '2026-Q1', 2400000),
    (104, 'Divya Raman', 'South', '2026-Q1', 2200000),
    (105, 'Elango M', 'South', '2026-Q1', 1500000),
    (106, 'Fathima Noor', 'South', '2026-Q1', 1500000),
    (107, 'Gautam Sen', 'East', '2026-Q1', 3050000),
    (108, 'Hema Das', 'East', '2026-Q1', 2150000),
    (109, 'Indranil Roy', 'East', '2026-Q1', 1050000),
    (110, 'Jignesh Patel', 'West', '2026-Q1', 2250000),
    (111, 'Komal Shinde', 'West', '2026-Q1', 2300000),
    (112, 'Laxman Rathod', 'West', '2026-Q1', 2300000),
    (101, 'Ajay Thakur', 'North', '2026-Q2', 1000000),
    (102, 'Bhavna Sood', 'North', '2026-Q2', 2550000),
    (103, 'Chetan Rawal', 'North', '2026-Q2', 1900000),
    (104, 'Divya Raman', 'South', '2026-Q2', 1500000),
    (105, 'Elango M', 'South', '2026-Q2', 1650000),
    (106, 'Fathima Noor', 'South', '2026-Q2', 2450000),
    (107, 'Gautam Sen', 'East', '2026-Q2', 2900000),
    (108, 'Hema Das', 'East', '2026-Q2', 2850000),
    (109, 'Indranil Roy', 'East', '2026-Q2', 2950000),
    (110, 'Jignesh Patel', 'West', '2026-Q2', 2550000),
    (111, 'Komal Shinde', 'West', '2026-Q2', 1500000),
    (112, 'Laxman Rathod', 'West', '2026-Q2', 2150000),
    (101, 'Ajay Thakur', 'North', '2026-Q3', 3100000),
    (102, 'Bhavna Sood', 'North', '2026-Q3', 3100000),
    (103, 'Chetan Rawal', 'North', '2026-Q3', 2450000),
    (104, 'Divya Raman', 'South', '2026-Q3', 2900000),
    (105, 'Elango M', 'South', '2026-Q3', 2650000),
    (106, 'Fathima Noor', 'South', '2026-Q3', 1950000),
    (107, 'Gautam Sen', 'East', '2026-Q3', 1000000),
    (108, 'Hema Das', 'East', '2026-Q3', 2550000),
    (109, 'Indranil Roy', 'East', '2026-Q3', 1650000),
    (110, 'Jignesh Patel', 'West', '2026-Q3', 2750000),
    (111, 'Komal Shinde', 'West', '2026-Q3', 2750000),
    (112, 'Laxman Rathod', 'West', '2026-Q3', 3050000),
    (101, 'Ajay Thakur', 'North', '2026-Q4', 2450000),
    (102, 'Bhavna Sood', 'North', '2026-Q4', 1750000),
    (103, 'Chetan Rawal', 'North', '2026-Q4', 1000000),
    (104, 'Divya Raman', 'South', '2026-Q4', 1450000),
    (105, 'Elango M', 'South', '2026-Q4', 2900000),
    (106, 'Fathima Noor', 'South', '2026-Q4', 1200000),
    (107, 'Gautam Sen', 'East', '2026-Q4', 1000000),
    (108, 'Hema Das', 'East', '2026-Q4', 2100000),
    (109, 'Indranil Roy', 'East', '2026-Q4', 1700000),
    (110, 'Jignesh Patel', 'West', '2026-Q4', 900000),
    (111, 'Komal Shinde', 'West', '2026-Q4', 1450000),
    (112, 'Laxman Rathod', 'West', '2026-Q4', 1550000);

-- Quick check
SELECT COUNT(*) AS employees_rows FROM employees;   -- expected 40
SELECT COUNT(*) AS job_applications_rows FROM job_applications;   -- expected 30
SELECT COUNT(*) AS rep_sales_rows FROM rep_sales;   -- expected 48
