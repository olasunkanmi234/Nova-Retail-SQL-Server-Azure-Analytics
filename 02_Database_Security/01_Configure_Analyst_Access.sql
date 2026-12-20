-- =====================================================
-- PROJECT: Nova Retail UK Ltd
-- SECTION 1: CREATE SQL SERVER ANALYST LOGIN
-- =====================================================

USE master;
GO

CREATE LOGIN Nova_Analyst_Login
WITH
    PASSWORD = '<USE_YOUR_OWN_PASSWORD>',
    DEFAULT_DATABASE = Nova_Retail_DB,
    CHECK_POLICY = ON,
    CHECK_EXPIRATION = OFF;

-- =====================================================
-- SECTION 2: CREATE DATABASE ANALYST USER
-- =====================================================

USE Nova_Retail_DB;
GO

CREATE USER Nova_Analyst
FOR LOGIN Nova_Analyst_Login
WITH DEFAULT_SCHEMA = Sales;
GO

-- =====================================================
-- SECTION 3: CREATE DATABASE ANALYST ROLE
-- =====================================================

CREATE ROLE Nova_Analyst_Role
AUTHORIZATION dbo;
GO

-- =====================================================
-- SECTION 4: ASSIGN ANALYST ROLE MEMBERSHIP
-- =====================================================

ALTER ROLE Nova_Analyst_Role
ADD MEMBER Nova_Analyst;
GO

-- =====================================================
-- SECTION 5: GRANT ANALYST READ PERMISSIONS
-- =====================================================

USE Nova_Retail_DB;
GO

GRANT SELECT ON SCHEMA::Sales
TO Nova_Analyst_Role;

GRANT SELECT ON SCHEMA::Inventory
TO Nova_Analyst_Role;
GO

-- =====================================================
-- SECTION 6: RESTRICT CONFIDENTIAL DATA ACCESS
-- =====================================================

DENY SELECT ON SCHEMA::HR
TO Nova_Analyst_Role;

DENY SELECT ON SCHEMA::Finance
TO Nova_Analyst_Role;
GO

-- =====================================================
-- SECTION 7: RESTRICT DATA MODIFICATION
-- =====================================================

DENY INSERT TO Nova_Analyst_Role;

DENY UPDATE TO Nova_Analyst_Role;

DENY DELETE TO Nova_Analyst_Role;
GO

-- =====================================================
-- SECTION 8: RESTRICT DATABASE STRUCTURAL CHANGES
-- =====================================================

DENY CREATE TABLE TO Nova_Analyst_Role;

DENY CREATE VIEW TO Nova_Analyst_Role;

DENY ALTER TO Nova_Analyst_Role;
GO


