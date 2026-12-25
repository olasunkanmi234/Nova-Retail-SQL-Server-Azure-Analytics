# Nova Retail UK | SQL Server, Azure SQL & Power BI

## Project Overview

A business analytics project simulating a UK retail company's data infrastructure, from relational database development and cloud migration to interactive business intelligence reporting using synthetic data.

## Technologies

![SQL Server](https://img.shields.io/badge/SQL_Server-CC2927?style=for-the-badge&logo=microsoftsqlserver&logoColor=white)
![T-SQL](https://img.shields.io/badge/T--SQL-475569?style=for-the-badge)
![SSMS](https://img.shields.io/badge/SSMS-2563EB?style=for-the-badge)
![Azure SQL](https://img.shields.io/badge/Azure_SQL-0078D4?style=for-the-badge)
![Power BI](https://img.shields.io/badge/Power_BI-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)
![Power Query](https://img.shields.io/badge/Power_Query-107C41?style=for-the-badge)
![GitHub](https://img.shields.io/badge/GitHub-181717?style=for-the-badge&logo=github&logoColor=white)

## Project Architecture

```mermaid
flowchart TD
    A["Microsoft SQL Server<br/>Database Development"] --> B["SQL Business Analysis<br/>Queries and KPI Validation"]
    B --> C["Database Security<br/>Role-Based Access and TCP/IP Testing"]
    C --> D["Azure SQL Database<br/>Cloud Migration and Security"]
    D --> E["Cloud SQL Analysis"]
    D --> F["Power BI Desktop<br/>Import Mode"]
    F --> G["Power Query<br/>Data Preparation"]
    G --> H["Data Modelling<br/>Data Analysis Expressions"]
    H --> I["Business Intelligence Dashboards"]
    I --> J["Executive Overview"]
    I --> K["Sales and Customer Analysis"]
    I --> L["Inventory Analysis"]

    style A fill:#CC2927,color:#fff
    style B fill:#334155,color:#fff
    style C fill:#475569,color:#fff
    style D fill:#0078D4,color:#fff
    style E fill:#2563EB,color:#fff
    style F fill:#F2C811,color:#000
    style G fill:#F2C811,color:#000
    style H fill:#F2C811,color:#000
    style I fill:#142D4E,color:#fff
    style J fill:#0F766E,color:#fff
    style K fill:#0F766E,color:#fff
    style L fill:#0F766E,color:#fff
```

## Database Architecture

The relational database consists of four business schemas, eight tables, 2,589 records, eight primary keys and seven foreign keys.

```mermaid
flowchart TD
    A["Nova Retail Database"] --> B["Sales"]
    A --> C["Inventory"]
    A --> D["HR"]
    A --> E["Finance"]

    B --> B1["Customers"]
    B --> B2["Orders"]
    B --> B3["OrderDetails"]

    C --> C1["Categories"]
    C --> C2["Products"]

    D --> D1["Departments"]
    D --> D2["Employees"]

    E --> E1["Payments"]

    style A fill:#142D4E,color:#fff
    style B fill:#2563EB,color:#fff
    style C fill:#0F766E,color:#fff
    style D fill:#7C3AED,color:#fff
    style E fill:#B45309,color:#fff
```

### Entity Relationship Diagram (ERD)

![Database ERD](05_Documentation/Database_ERD.png)

## Key Business Results

| Key Performance Indicator | Result |
|---|---:|
| Net Sales Revenue | £268,872.20 |
| Gross Profit | £122,056.20 |
| Gross Profit Margin | 45.40% |
| Delivered Orders | 420 |
| Inventory Value | £40,640.00 |
| Order Cancellation Rate | 10% |

## Power BI Dashboards

### 1. Executive Overview

Sales performance, profitability, monthly revenue trends and product category analysis.

![Executive Overview](06_Power_BI/Executive_Overview.png)

### 2. Sales & Customer Analysis

Customer segmentation, regional revenue, order performance and top-selling products.

![Sales and Customer Analysis](06_Power_BI/Sales_Customer_Analysis.png)

### 3. Inventory Analysis

Stock distribution, inventory valuation and products requiring restocking.

![Inventory Analysis](06_Power_BI/Inventory_Analysis.png)

[View Power BI documentation and report files](06_Power_BI)

## Repository Structure

```text
Nova-Retail-SQL-Server-Azure-Analytics/
│
├── 01_Database_Development/
├── 02_Database_Security/
├── 03_Azure_SQL/
├── 04_Business_Analysis/
├── 05_Documentation/
├── 06_Power_BI/
│   ├── Executive_Overview.png
│   ├── Sales_Customer_Analysis.png
│   ├── Inventory_Analysis.png
│   ├── Nova_Retail_Business_Analysis.pbix
│   ├── 01_Validate_Inventory_KPIs.sql
│   └── README.md
│
├── README.md
└── LICENSE
```

## Data Validation

Business KPIs were cross-checked against SQL Server. Power BI uses imported Azure SQL data, and inventory figures represent a stock snapshot.

## Author

**Olasunkanmi David Adisa**

MSc Big Data Analytics

Data Analyst | SQL | Python | Power BI | Excel | Azure

[GitHub Profile](https://github.com/olasunkanmi234)

## License

This project is licensed under the MIT License and uses synthetic data for educational and professional portfolio purposes.

