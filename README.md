# SQL Medallion Architecture

## 📌 Project Overview

This project demonstrates the implementation of a modern data warehouse using the Medallion Architecture (Bronze, Silver, and Gold) in Microsoft SQL Server.

The objective is to transform raw transactional data into clean, analytics-ready dimensional tables suitable for business intelligence and reporting.

---

## 🏗️ Architecture

The project follows the three-layer Medallion Architecture:

### 🥉 Bronze Layer
- Stores raw data as received from the source.
- No business transformations are applied.
- Acts as the landing zone for ingestion.

### 🥈 Silver Layer
- Cleans and standardizes the raw data.
- Removes duplicates.
- Corrects data types.
- Creates consistent datasets ready for modeling.

### 🥇 Gold Layer
- Contains analytics-ready tables.
- Implements dimensional modeling.
- Includes:
  - DimCustomer
  - DimProduct
  - FactSales

---

## 📂 Project Structure

```
SQL-Medallion-Architecture/
│
├── Bronze/
├── Silver/
├── Gold/
├── SQL Scripts/
├── Images/
└── README.md
```

---

## 🛠️ Technologies Used

- Microsoft SQL Server
- T-SQL
- SQL Server Management Studio (SSMS)

---

## 📊 Gold Layer Tables

### DimCustomer
Customer dimension containing cleaned customer information and surrogate keys.

### DimProduct
Product dimension containing product details and surrogate keys.

### FactSales
Fact table containing transactional sales records linked to customer and product dimensions.

---

## 🔄 ETL Process

### Bronze → Silver

- Data cleaning
- Data standardization
- Duplicate removal
- Data validation

### Silver → Gold

- Creation of dimension tables
- Creation of fact table
- Surrogate key implementation
- Star schema preparation

---

## 📷 Project Screenshots

Project screenshots can be found inside the **Images** folder.

Examples include:

- Bronze Tables
- Silver Tables
- Gold Tables
- DimCustomer
- DimProduct
- FactSales

---

## 📈 Skills Demonstrated

- SQL
- T-SQL
- ETL
- Data Cleaning
- Data Transformation
- Data Warehousing
- Medallion Architecture
- Dimensional Modeling
- Star Schema Design
- Surrogate Keys
- Joins
- Window Functions

---

## 🚀 Future Improvements

- Add stored procedures
- Automate ETL pipeline
- Integrate Power BI dashboards
- Implement incremental loading

---

## 👨‍💻 Author

David Ikejiaku

Aspiring Data Scientist | Data Engineer | Machine Learning Engineer
