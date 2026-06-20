use hospital_hmis;

----------------------------------------------------
-- HOSPITAL OVERVIEW
----------------------------------------------------
-- How many patients are registered?

SELECT COUNT(*)TOTAL_PATIENTS FROM patient;

-- How many admissions occured?
 
 SELECT COUNT(*)TOTAL_ADMISSIONS FROM ADMISSION;
 
 -- How many doctors work in the hospital?
 
 SELECT COUNT(*)TOTAL_DOCTORS FROM doctor;
 
 -- How many departments exist?
 
 SELECT COUNT(*)TOTAL_DEPT FROM department;
 
 --------------------------------------------
 -- Patient Demographics
 --------------------------------------------
 
 -- Gender Distribution
 
 SELECT gender , COUNT(*)TOTAL_PATIENTS FROM patient 
 GROUP BY gender 
 ORDER BY TOTAL_PATIENTS DESC;
 
 -- Age Group Distribution
 
 WITH CTE AS (SELECT p.patient_id AS Patients, 
 timestampdiff(YEAR , p.date_of_birth , h.admission_date ) AS AGE
 FROM patient P
 JOIN admission h ON
 p.patient_id = h.patient_id)
 
 
 SELECT CASE 
       WHEN AGE < 18 THEN 'Child'
       WHEN AGE < 30 THEN 'Young'
       WHEN AGE < 60 THEN 'Middle Age'
       ELSE 'Seniour Citizen'
       END AS AGE_GROUP , 
       COUNT(*) AS Patients
FROM CTE 
GROUP BY AGE_GROUP;

-- Top cities by patients 

SELECT city , COUNT(*) AS Patients
FROM patient
GROUP BY city 
ORDER BY Patients DESC 
LIMIT 10;

-- Bed Occupancy %

SELECT ROUND(
COUNT(CASE WHEN bed_status = "Occupied" THEN 1 END) / COUNT(bed_id) * 100 , 
2) AS Percentage
FROM bed;

----------------------------------
-- ADMISSION ANALYSIS 
---------------------------------

-- Monthly admission trend

SELECT   
MONTHNAME(admission_date)MONTHS
,COUNT(*)PATIENTS
FROM admission
GROUP BY MONTHS;

-- Admission by department

SELECT d.department_name ,
       COUNT(a.admission_id) AS Admissions
FROM department d 
JOIN admission a on
d.department_id = a.department_id
GROUP BY department_name 
Order by Admissions Desc;

-- Top diseases 

SELECT
di.disease_name,
COUNT(*) AS Cases_count
FROM admission a
JOIN disease di
ON a.disease_id = di.disease_id
GROUP BY di.disease_name
ORDER BY cases_count DESC
LIMIT 10;

-- Common Disease category's

SELECT di.disease_category , 
COUNT(*)Cases_count
FROM admission a 
JOIN disease di ON
a.disease_id = di.disease_id
GROUP BY di.disease_category 
order by Cases_count DESC
LIMIT 10;

 
----------------------------------
-- Patient Stay Analysis
----------------------------------

-- Average length of stay

SELECT
ROUND(
AVG(DATEDIFF(discharge_date,admission_date)),
2
) AS avg_stay_days
FROM admission
WHERE discharge_date IS NOT NULL;

-- Longest hospital stay 

SELECT patient_id , 
      DATEDIFF(discharge_date , admission_date ) AS stay_days
FROM admission
ORDER BY stay_days DESC
LIMIT 10;
       
--------------------------------------
-- FINANCIAL ANALYSIS
--------------------------------------

-- Total Revenue 

SELECT ROUND(SUM(total_amount),2) AS Total_revenue from billing;

-- Revenue by payment mod

SELECT payment_mode , 
      sum(total_amount)Revenue
      FROM  billing
      GROUP BY payment_mode
      ORDER BY Revenue;
   
 -- Revenue by month
 
 SELECT year(bill_date)Years,
 MONTHNAME(bill_date)Months, 
      SUM(total_amount)Revenue
      FROM billing
      GROUP BY Years , Months
      ORDER BY Revenue DESC;
   
	-- Payment Status breakdown
  
  SELECT payment_status , 
      COUNT(*) AS Total_bills 
      FROM billing
      GROUP BY payment_status
      ORDER BY Total_bills;
      
      
------------------------------------------
-- DEPARTMENT PERFORMANCE
------------------------------------------
      
-- Department Revenue
      
SELECT  d.department_name , 
			sum(b.total_amount)Revenue
FROM department d
JOIN admission a ON 
		d.department_id  = a.department_id 
join billing b on 
		a.admission_id  = b.admission_id
GROUP BY d.department_name
ORDER BY Revenue DESC;
      
-- Average bill amount by department
      
SELECT
d.department_name,
ROUND(AVG(b.total_amount),2) avg_bill
FROM billing b
JOIN admission a
ON b.admission_id=a.admission_id
JOIN department d
ON a.department_id=d.department_id
GROUP BY d.department_name;


--------------------------------------
-- DOCTOR PERFORMANCE
--------------------------------------

-- Patients handled by doctors

SELECT
doctor_id,
COUNT(*) AS patients_handled
FROM patient_diagnostic
GROUP BY doctor_id
ORDER BY patients_handled DESC;

--  Doctor Ranking 

SELECT
doctor_id,
COUNT(*) patients_handled,
RANK() OVER(
ORDER BY COUNT(*) DESC
) doctor_rank
FROM patient_diagnostic
GROUP BY doctor_id;


--------------------------
-- PHARMACY ANALYSIS
--------------------------

-- Most  prescribed medicines

SELECT
d.drug_name,
COUNT(*) prescriptions
FROM prescription p
JOIN drug d
ON p.drug_id=d.drug_id
GROUP BY d.drug_name
ORDER BY prescriptions DESC
LIMIT 10;

-- Commom Diagnostic Test Category

SELECT t.test_category , 
       COUNT(*) AS Cases_count 
FROM patient_diagnostic p
JOIN diagnostic_test t 
ON p.test_id = t.test_id
GROUP BY t.test_category
ORDER BY Cases_count DESC;

----------------------------
-- Insurance Analysis
----------------------------

SELECT
ip.provider_name,
COUNT(*) patients
FROM patient_insurance pi
JOIN insurance_provider ip
ON pi.insurance_provider_id=ip.insurance_provider_id
GROUP BY ip.provider_name
ORDER BY patients DESC;

-- Insurance Covered Amount

SELECT ROUND(
       (SUM(insurance_covered_amount) / SUM(total_amount)) * 100, 
       2) AS insurance_coverage_percentage
FROM billing;


-------------------------------------
-- ADVANCE ANALYSIS
-------------------------------------


-- Top 5 Revenue Departments

WITH dept_rev AS
(
SELECT
d.department_name,
SUM(b.total_amount) revenue
FROM billing b
JOIN admission a
ON b.admission_id=a.admission_id
JOIN department d
ON a.department_id=d.department_id
GROUP BY d.department_name
)

SELECT *
FROM dept_rev
ORDER BY revenue DESC
LIMIT 5;


-- Department ranking

SELECT
department_name,
revenue,
DENSE_RANK() OVER(
ORDER BY revenue DESC
) rank_no
FROM
(
SELECT
d.department_name,
SUM(b.total_amount) revenue
FROM billing b
JOIN admission a
ON b.admission_id=a.admission_id
JOIN department d
ON a.department_id=d.department_id
GROUP BY d.department_name
) x;

-----------------------------------------
-- Insights
----------------------------------------

-- Executive Insights

/* The hospital served 30000 unique patients across all departments during the analysis period.
Average patient length of stay was 5 days, indicating overall hospital resource utilization.
The highest patient volume was observed in the Surgery department, suggesting increased demand for those services.
Infectious disease was the most common diagnosis, accounting for the largest share of admissions.

 -- Patient Analytics Insights

The 19–35 age group represented the largest patient segment, indicating higher healthcare utilization among young adults.
Male/Female patients accounted for 53.1% and 44.9% of total admissions, showing a relatively balanced patient demographic.
A small percentage of patients experienced extended hospital stays (>10 days), which may indicate severe conditions or resource-intensive treatments.

-- Department Performance Insights

The Surgery department handled the highest number of admissions, highlighting its critical role in hospital operations.
Some departments showed significantly lower patient volumes, suggesting opportunities for resource reallocation.
Department-level patient distribution indicates that hospital demand is concentrated in a few key specialties.

-- Diagnostics Insights

Pathology was the most frequently performed diagnostic test, indicating high demand for that diagnostic service.
Diagnostic activity closely followed admission patterns, suggesting effective utilization of testing facilities.
Certain diagnostic categories were underutilized, which may require further investigation into service demand.

-- Bed & Resource Utilization Insights

Bed occupancy reached 65.06%, demonstrating the level of hospital capacity utilization.
High occupancy rates may indicate potential resource constraints during peak admission periods.
Monitoring occupancy trends can help optimize bed allocation and reduce patient wait times.

-- Financial Insights

Total  revenue generated during the analysis period was 1.6 billion.
Insurance-covered amounts represented 58% of total billing, reducing direct patient payment burden.
A significant portion of revenue originated from Surgery department, making it a key revenue-generating department.

