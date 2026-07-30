--Create schema
CREATE SCHEMA Gold;

SELECT * FROM Silver.CustomerInfo
SELECT * FROM silver.ProductInfo
SELECT * FROM Silver.CustomerDOB
SELECT * FROM Silver.CustomerLocation
SELECT * FROM Silver.Categories
SELECT * FROM Silver.SalesDetails


--Put all customer relating table into one single table
SELECT
	ROW_NUMBER() OVER(ORDER BY CustomerID) AS CustomerSK,
	*
INTO Gold.DimCustomer 
FROM (
	SELECT
		CI.CustomerID,
		CI.CustomerKey,
		CI.FullName,
		CI.MaritalStatus,
		CI.Gender,
		CI.DateCreated,
		CD.BirthDate,
		CL.Country
	FROM Silver.CustomerInfo AS CI
	LEFT JOIN Silver.CustomerDOB AS CD
		ON CD.CustomerKey   = CI.CustomerKey
	LEFT JOIN Silver.CustomerLocation AS CL
		ON CL.CustomerKey = CI.CustomerKey
) AS DimCust
ORDER BY CustomerID

----Put all customer relating table into one single table
SELECT
	IDENTITY(INT, 1001, 1) AS ProductSK,
	*
INTO Gold.DimProduct
FROM (
	SELECT
		P.ProductID,
		P.ProductKey,
		P.ProductName,
		P.ProductCost,
		P.ProductLine,
		P.StartDate,
		P.EndDate,
		Category,
		Subcategory,
		Maintenance
	FROM Silver.ProductInfo AS P
	LEFT JOIN Silver.Categories AS C
		ON C.ProductKey = SUBSTRING(P.ProductKey, 1, 5) --The productkey in product info table uses a different format to the one of categories
) AS DimProd
ORDER BY ProductID




SELECT 
	*
INTO Gold.FactSales
FROM (
	SELECT 
		OrderNumber,
		ProductSK,
		CustomerSK,
		OrderDate,
		StartDate,
		EndDate,
		UnitPrice,
		Quantity,
		TotalPrice
	FROM Silver.SalesDetails AS S
	LEFT JOIN Gold.DimProduct AS P
		ON S.ProductKey = SUBSTRING(P.ProductKey, 7, LEN(P.ProductKey))
	LEFT JOIN Gold.DimCustomer AS C
		ON S.CustomerKEY = C.CustomerKEY
) AS FactSales


