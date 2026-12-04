# Retail Inventory Management System – PostgreSQL

## 1. Project Overview

This project implements a Retail Inventory Management System using PostgreSQL. It manages products, categories, suppliers, employees, store branches, warehouses, purchase orders, and sales transactions.

The project demonstrates relational database design, data integrity, inventory tracking, sales management, and SQL-based inventory analysis.

## 2. Database Information

| Detail | Description |
|---|---|
| Database Management System | PostgreSQL |
| Database Name | `inventory_management` |
| Project Type | Database Management System |

## 3. Database Components

The database includes tables for:

- Products
- Categories
- Suppliers
- Employees
- Store Branches
- Warehouses
- Inventory
- Purchase Orders
- Sales Transactions

## 4. Key Features

- Table definitions and relational database structure
- Primary keys and foreign key constraints
- Data validation constraints
- SQL queries for inventory analysis
- Database views
- Triggers and functions for automatic inventory updates after sales

## 5. Inventory Management

Product records include:

- Product names
- Prices
- Quantities
- Categories
- Units
- Reorder levels

## 6. Sales Management

Sales transactions record the store branch, employee, transaction date, products sold, quantities, and unit prices.

A database trigger updates inventory quantities when sales transaction lines are inserted.

## 7. Backup and Restore

The project includes:

- `inventory_management.backup` – PostgreSQL database backup
- `inventory_management.sql` – SQL project file

These files support database backup and restoration.

## 8. Project Structure

```text
Retail-Inventory-Management-PostgreSQL/
│
└── Inventory_Management_Project/
    ├── 01_SQL_Files/
    │   └── inventory_management.sql
    │
    ├── 02_Screenshots/
    │
    ├── 03_Documentation/
    │   └── INVENTORY_MANAGEMENT_DOCUMENTATION.docx
    │
    ├── query.sql
    └── README.md
```

## 9. Technologies Used

- PostgreSQL
- SQL
- Relational Database Management
- Database Triggers and Functions
- Database Views

## 10. Conclusion

This project demonstrates how PostgreSQL can be used to organize inventory records, manage sales transactions, maintain stock quantities, and perform inventory analysis through SQL queries.
