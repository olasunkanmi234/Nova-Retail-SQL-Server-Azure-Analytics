# Database Security and Analyst Access

## Overview

Implemented role-based access control (RBAC) in Microsoft SQL Server to provide secure, read-only access to authorised business data.

## Security Configuration

- SQL Server Authentication using Mixed Mode.
- Dedicated analyst login: `Nova_Analyst_Login`.
- Database user: `Nova_Analyst`.
- Custom database role: `Nova_Analyst_Role`.
- Schema-level access permissions.
- Principle of least privilege.

## Access Permissions

| Permission | Access |
|---|---|
| Sales SELECT | Granted |
| Inventory SELECT | Granted |
| HR SELECT | Denied |
| Finance SELECT | Denied |
| INSERT | Denied |
| UPDATE | Denied |
| DELETE | Denied |
| CREATE TABLE | Denied |
| CREATE VIEW | Denied |
| ALTER | Denied |

## Security Validation

- Established a separate analyst connection.
- Verified login-to-user mapping and role membership.
- Confirmed the analyst has no administrator privileges.
- Tested authorised and restricted data access.
- Checked effective read-only permissions.
- Reconciled analyst business KPIs against administrator results.

## Business Value

The security configuration enables analysts to perform business reporting and data analysis while protecting confidential information and preventing unauthorised changes to business records.

## Project Files

- [Analyst Access Configuration](./01_Configure_Analyst_Access.sql)
- [Analyst Permission Verification](./02_Verify_Analyst_Permissions.sql)

## Security Note

Actual passwords and personal credentials have been excluded from this repository. The project uses synthetic business data in a local training environment.
