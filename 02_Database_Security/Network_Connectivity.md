# SQL Server Network Connectivity

## Overview

Configured and validated TCP/IP connectivity for Microsoft SQL Server to simulate enterprise database access over a network.

## Network Configuration

| Setting | Configuration |
|---|---|
| Database | Nova_Retail_DB |
| Network protocol | TCP/IP |
| TCP port | 1433 |
| Dynamic ports | Disabled |
| Listen All | Enabled |
| Authentication | Windows and SQL Server Authentication |

## Connection Methods

Successfully tested three connection methods:

- TCP localhost connection.
- Computer hostname connection.
- Private IPv4 address connection.

PowerShell was used to verify TCP port availability, while SQL Server Management Studio was used to establish and validate database connections.

## Analyst Network Access

Established a TCP/IP connection using the dedicated analyst account and verified:

- Read-only access to Sales and Inventory.
- Restricted access to HR and Finance.
- Restricted data modification and structural changes.
- No administrator privileges.
- Correct database role membership.

## Validation Results

| Validation | Result |
|---|---|
| TCP connectivity | Passed |
| Connection methods | 3 |
| Authorised tables | 5 |
| Accessible business records | 1,862 |
| Allowed permission checks | 2 |
| Restricted permission checks | 8 |
| Business KPI reconciliation | Passed |

## Business Value

Network-based database connectivity enables authorised analysts to retrieve business data, execute SQL queries and develop reports without requiring direct access to the database server.

## Environment and Limitations

This project uses a single-computer training environment to simulate remote database connectivity. Connections were tested using TCP/IP, hostname and private IPv4 addresses on the same computer.

Connectivity from a separate remote computer was not tested.

Certificate trust was enabled for local training purposes. Production environments should use trusted server certificates and approved network security configurations.

Actual credentials, hostnames and IP addresses are excluded from the published documentation.

## Project Script

[Network Connectivity Verification](./03_Verify_Network_Connection.sql)
