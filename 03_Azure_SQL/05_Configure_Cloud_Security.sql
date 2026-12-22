/*========================================================
  FILE: 03_Configure_Cloud_Security.sql

  PURPOSE:
  Configure role-based, read-only analyst access
  in Microsoft Azure SQL Database.

  DATABASE: Nova_Retail_DB
========================================================*/


-- SECTION 1: CREATE DATABASE ROLE

CREATE ROLE [Nova_Cloud_Analyst_Role];


-- SECTION 2: CREATE CONTAINED DATABASE USER

CREATE USER [Nova_Cloud_Analyst]
WITH PASSWORD = 'REPLACE_WITH_SECURE_PASSWORD';


-- SECTION 3: ASSIGN ROLE MEMBERSHIP

ALTER ROLE [Nova_Cloud_Analyst_Role]
ADD MEMBER [Nova_Cloud_Analyst];


-- SECTION 4: GRANT AUTHORISED READ ACCESS

GRANT SELECT ON SCHEMA::Sales
TO [Nova_Cloud_Analyst_Role];

GRANT SELECT ON SCHEMA::Inventory
TO [Nova_Cloud_Analyst_Role];


-- SECTION 5: RESTRICT SENSITIVE DATA ACCESS

DENY SELECT ON SCHEMA::HR
TO [Nova_Cloud_Analyst_Role];

DENY SELECT ON SCHEMA::Finance
TO [Nova_Cloud_Analyst_Role];


-- SECTION 6: RESTRICT DATA MODIFICATION

DENY INSERT, UPDATE, DELETE ON SCHEMA::Sales
TO [Nova_Cloud_Analyst_Role];

DENY INSERT, UPDATE, DELETE ON SCHEMA::Inventory
TO [Nova_Cloud_Analyst_Role];


-- END OF SECURITY CONFIGURATION