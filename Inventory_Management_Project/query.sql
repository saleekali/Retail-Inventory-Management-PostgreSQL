SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_type = 'BASE TABLE'
ORDER BY table_name;

SELECT 'categories' AS table_name, COUNT(*) AS total
FROM categories

UNION ALL

SELECT 'employees', COUNT(*) FROM employees

UNION ALL

SELECT 'inventory', COUNT(*) FROM inventory

UNION ALL

SELECT 'products', COUNT(*) FROM products

UNION ALL

SELECT 'purchase_order_lines', COUNT(*) FROM purchase_order_lines

UNION ALL

SELECT 'purchase_orders', COUNT(*) FROM purchase_orders

UNION ALL

SELECT 'sales_transaction_lines', COUNT(*)
FROM sales_transaction_lines

UNION ALL

SELECT 'sales_transactions', COUNT(*)
FROM sales_transactions

UNION ALL

SELECT 'store_branches', COUNT(*) FROM store_branches

UNION ALL

SELECT 'suppliers', COUNT(*) FROM suppliers

UNION ALL

SELECT 'warehouses', COUNT(*) FROM warehouses

ORDER BY table_name;

SELECT *
FROM product_stock_view;
