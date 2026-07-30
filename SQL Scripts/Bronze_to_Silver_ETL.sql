--Creating the Database
CREATE DATABASE SalesOps_DB;
USE SalesOps_DB;

--Creating the Bronze Schema
CREATE SCHEMA Bronze;

--Creating The Silver Schema
CREATE SCHEMA Silver;


/*
Adding the tables to be cleaned
prd_info
cust_info
CUST_AZ12
LOC_A101
PX_CAT_G1V2
sales_details
*/

SELECT * FROM Bronze.cust_info
SELECT * FROM Bronze.prd_info
SELECT * FROM Bronze.CUST_AZ12
SELECT * FROM Bronze.LOC_A101
SELECT * FROM Bronze.PX_CAT_G1V2
SELECT * FROM Bronze.sales_details


-- Inspecting the Customer Info Table
--Check for null in customer id and customer key
SELECT 
	*
FROM Bronze.cust_info
WHERE cst_id IS  NULL OR cst_key IS NULL

--Check If first or lastname is missing
SELECT 
	*
FROM Bronze.cust_info
WHERE cst_firstname IS  NULL OR cst_lastname IS NULL

--Check For Duplicates
WITH duplicate_table AS (
	SELECT 
	*,
	ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) AS rank
FROM Bronze.cust_info
)
--Checking How many duplicate ID 29466 has
SELECT * FROM duplicate_table 
WHERE rank = 1 AND cst_id IS NOT NULL

--Check for extra Spacing in first and last name
SELECT TRIM(cst_firstname) FROM Bronze.cust_info
SELECT TRIM(cst_lastname) FROM Bronze.cust_info

--Check for missing Gender and marital status
SELECT 
	DISTINCT cst_gndr
FROM Bronze.cust_info

SELECT 
	DISTINCT cst_marital_status
FROM Bronze.cust_info;


--Cleaning The customer info table
SELECT
	CustomerID,
	CustomerKey,
	FullName,
	MaritalStatus,
	Gender,
	DateCreated
INTO Silver.CustomerInfo
FROM (
		SELECT 
	cst_id AS CustomerID,
	cst_key AS CustomerKey,
	cst_firstname AS FirstName,
	cst_lastname AS LastName,

	-- Concatinate And Trim the first and last name to return a single column called fullname
	TRIM(cst_firstname) + ' ' + TRIM(cst_lastname) AS FullName,

	--Change marital status from M, S, NULL to Married, Single and Unknown Respesctively
	CASE
		WHEN cst_marital_status = 'M' THEN 'Married'
		WHEN cst_marital_status = 'S' THEN 'Single'
		ELSE 'Unknown'
	END AS MaritalStatus,

	--Change Gender From M, F, NULL to Male, Female, Other Respectively
	CASE 
		WHEN cst_gndr = 'M' THEN 'Male'
		WHEN cst_gndr = 'F' THEN 'Female'
		ELSE 'Others'
	END AS Gender,

	--Set created date column in DATE format
	CAST(cst_create_date AS DATE) AS DateCreated,
	
	--Filter Out the colum That has No NULL in it
	ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) AS rank
FROM Bronze.cust_info
) AS CustomerInfo
WHERE rank = 1 AND CustomerID IS NOT NULL

--Create the New Customer Info table into the Silver Schema


--Inspecting Product Table
--Check for duplicates
SELECT ProductKey, COUNT(*)
FROM Gold.DimProduct
GROUP BY ProductKey
HAVING COUNT(*) > 1;

R
--Check for null in profuct id and product key
SELECT 
	*
FROM Bronze.prd_info
WHERE prd_id IS NULL OR prd_key IS NULL

--Check gor missing Product name, product line and product cost
SELECT 
	*
FROM Bronze.prd_info
WHERE prd_cost IS NULL OR prd_nm IS NULL

SELECT DISTINCT prd_line
FROM Bronze.prd_info

--Clean date Column (End date is actually older than Sart date)

SELECT
prd_start_dt,
CAST(
		DATEADD(DAY, -1, LEAD(prd_start_dt) OVER(partition by prd_key ORDER BY prd_start_dt))
		AS DATE)
FROM Bronze.prd_info

SELECT * 
INTO silver.ProductInfo
FROM (
	--Cleaning The whole Product Info Table
	SELECT
		prd_id AS ProductID,
		prd_key AS ProductKey,

		--Triming the product name
		TRIM(prd_nm) AS ProductName,

		--Replacing every null to zero on the cost column
		ISNULL(prd_cost, 0) AS ProductCost,

		--Changing the M,R,S,T name to Mountain, Road, Touring, Other sales Respectively
		 CASE
		WHEN UPPER(TRIM(prd_line)) = 'M' THEN 'Mountain'
		WHEN UPPER(TRIM(prd_line)) = 'R' THEN 'Road'
		WHEN UPPER(TRIM(prd_line)) = 'T' THEN 'Touring'
		WHEN UPPER(TRIM(prd_line)) = 'S' THEN 'Other Sales'
		ELSE 'Unknown'
	 END AS ProductLine,

	 --Casting the date column to date fomat
	 CAST(prd_start_dt as date) as StartDate,

	 --Clean date Column (End date is actually older than Sart date)
		CAST(
		  DATEADD(DAY, -1, LEAD(prd_start_dt) OVER(partition by prd_key ORDER BY prd_start_dt))
		 AS DATE) as EndDate
	FROM Bronze.prd_info) AS ProductInfo

--Removing the duplicates
WHERE EndDate IS NULL

Order By ProductID
--Create it as a table and save in the silver schema

--Inspecting The Customer location table
--Check for Null in customer id
SELECT 
	*
FROM Bronze.LOC_A101
WHERE CID IS NULL

--Check for customer key in different format
SELECT 
	CID
FROM Bronze.LOC_A101
WHERE CID NOT LIKE ('AW-%')

--Check distinct Countries
SELECT 
	DISTINCT CNTRY
FROM Bronze.LOC_A101

--Cleaning the Customer Location dataset
SELECT 
	*
INTO silver.CustomerLocation
FROM (
	SELECT
		--To make customer id appear in a fomat that matches other tables
		REPLACE(CID, '-', '') AS CustomerKey,

		--matching names of country and make it have just one version of name
		CASE
			WHEN TRIM(CNTRY) = 'DE' THEN 'Germany'
			WHEN TRIM(CNTRY) IN ('US', 'USA') THEN 'United States'
			WHEN TRIM(CNTRY) IS NULL THEN 'Unknown'
			ELSE TRIM(CNTRY)
		END AS Country
	FROM Bronze.LOC_A101) AS CustomerLocation
--Create it as a table and save in the silver schema

--Inspectiong Customer DOB table

--Check for null in Customer id and Birth date
SELECT 
	*
FROM Bronze.CUST_AZ12
WHERE CID IS NULL OR BDATE IS NULL

--Check for customer id in different format
SELECT 
	*
FROM Bronze.CUST_AZ12
WHERE CID NOT LIKE ('NAS%')

--Check distinct gender
SELECT 
	DISTINCT GEN
FROM Bronze.CUST_AZ12

--Cleaning the Customer DOB table
SELECT *
INTO Silver.CustomerDOB
FROM (
	SELECT 

		--Making every cell in the table have the same format while also matching format of other tables
		CASE
			WHEN CID LIKE ('NAS%') THEN SUBSTRING(CID, 4, LEN(CID))
			ELSE CID
		END AS CustomerKey,

		--Casting Birthdate as DATE just incase
		CAST(BDATE AS DATE) AS BirthDate,
	
		--Making column to follow the Male, Female, other format for gender
		CASE
			WHEN TRIM(GEN) = 'F' THEN 'Female'
			WHEN TRIM(GEN) = 'M' THEN 'Male'
			WHEN TRIM(GEN) IS NULL THEN 'Other'
			ELSE TRIM(GEN)
		END AS Gender
	FROM Bronze.CUST_AZ12) AS CustomerDOB
	

--Inspecting Product category table

-- Check for distinct Category, sub category and maintenance
SELECT 
	DISTINCT CAT
FROM Bronze.PX_CAT_G1V2

SELECT 
	DISTINCT SUBCAT
FROM Bronze.PX_CAT_G1V2

SELECT 
	DISTINCT MAINTENANCE
FROM Bronze.PX_CAT_G1V2

--Cleaning the product category Dataset
SELECT 
	* INTO Silver.Categories
FROM (
	SELECT 
		-- Making ID format alingn withe other tables
		REPLACE(ID, '_', '-') AS ProductKey,

		--Trim Category and sub category columns
		TRIM(CAT) AS Category,
		TRIM(SUBCAT) AS Subcategory,
	
		MAINTENANCE AS Maintenance
	FROM Bronze.PX_CAT_G1V2 AS PX) AS Categories

--Save cleaned dataset to silver schema


--Cleaning The sales details dataset
SELECT 
	* INTO Silver.SalesDetails
FROM (
	SELECT 
		sls_ord_num AS OrderNumber,
		sls_prd_key AS ProductKey,

		--Makeing customer id have same format with other tables
		CONCAT('AW000', sls_cust_id) AS CustomerKey,

		--casting all dates, just in case
		CAST(sls_order_dt AS DATE)  AS OrderDate,
		CAST(sls_ship_dt AS DATE) AS ShipDate,
		CAST(sls_due_dt AS DATE) AS DueDate,

	--Replace unit price with sales total based on the way the dataset is to recalculate
	CASE 
		WHEN COALESCE(sls_sales, 0) = 0 THEN sls_price
		ELSE sls_sales
	END AS UnitPrice,

	sls_quantity AS Quantity,

	-- If Total Sales is missing, derive it from Unit Price * Quantity
	 CASE 
        WHEN COALESCE(sls_sales, 0) = 0 THEN sls_price * sls_quantity
        ELSE sls_sales * sls_quantity
    END AS TotalPrice
	FROM bronze.sales_details) AS salesDetails

	SELECT * FROM Silver.CustomerInfo
	SELECT * FROM silver.ProductInfo
	SELECT * FROM Silver.CustomerDOB
	SELECT * FROM Silver.CustomerLocation
	SELECT * FROM Silver.Categories
	SELECT * FROM Silver.SalesDetails

	DROP TABLE Silver.SalesDetails