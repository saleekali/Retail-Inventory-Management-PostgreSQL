INVENTORY MANAGEMENT SYSTEM
Database Project Documentation

1. PROJECT OVERVIEW
This project implements an Inventory Management System using PostgreSQL. It manages products, categories, suppliers, employees, store branches, warehouses, purchase orders, and sales transactions.

2. DATABASE
Database Management System: PostgreSQL
Database Name: inventory_management

3. DATABASE OBJECTS
The project includes tables for inventory, products, categories, employees, suppliers, warehouses, store branches, purchase orders, and sales transactions.

4. DATABASE FEATURES
- Table definitions and relationships
- Primary keys and foreign key constraints
- Data validation constraints
- SQL queries for inventory analysis
- Database views
- Trigger and function for updating inventory after sales

5. INVENTORY MANAGEMENT
Product records include product names, prices, quantities, categories, units, and reorder levels.

6. SALES MANAGEMENT
Sales transactions record the branch, employee, date, products sold, quantities, and unit prices. A trigger updates stock when sales transaction lines are inserted.

7. BACKUP AND RESTORE
A database backup file named inventory_management.backup has been created.
The SQL file inventory_management.sql is also included.

8. PROJECT FILES
01_table_definitions
02_constraints
03_triggers_functions
04_views
05_analysis_queries
06_data_validation
inventory_management.sql
inventory_management.backup
README.txt

9. CONCLUSION
This project demonstrates the use of PostgreSQL to organize inventory records, manage sales transactions, maintain stock quantities, and perform inventory analysis.