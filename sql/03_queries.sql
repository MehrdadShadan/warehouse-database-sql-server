-- 12 questions a warehouse manager could ask.
-- The data ends on 31 March 2026, so that date is used as "today".

USE WarehouseDemo;
GO

-- 1. How much stock do we have of each product?
SELECT p.sku, p.name, COALESCE(SUM(pa.quantity), 0) AS in_stock
FROM products AS p
LEFT JOIN pallets AS pa ON pa.product_id = p.product_id
GROUP BY p.sku, p.name
ORDER BY in_stock DESC, p.sku;

-- 2. Which products are below their minimum?
SELECT p.sku, p.min_stock, COALESCE(SUM(pa.quantity), 0) AS in_stock
FROM products AS p
LEFT JOIN pallets AS pa ON pa.product_id = p.product_id
GROUP BY p.sku, p.min_stock
HAVING COALESCE(SUM(pa.quantity), 0) < p.min_stock
ORDER BY p.sku;

-- 3. Which locations are free?
SELECT l.code
FROM locations AS l
WHERE NOT EXISTS (SELECT 1 FROM pallets AS pa WHERE pa.location_id = l.location_id)
ORDER BY l.code;

-- 4. Where can I find packing tape?
SELECT pa.label, l.code AS location, pa.quantity
FROM pallets AS pa
JOIN products  AS p ON p.product_id  = pa.product_id
JOIN locations AS l ON l.location_id = pa.location_id
WHERE p.sku = 'TAPE'
ORDER BY l.code;

-- 5. Which 3 products did we ship the most?
SELECT TOP (3) p.sku, SUM(m.quantity) AS shipped
FROM movements AS m
JOIN pallets  AS pa ON pa.pallet_id = m.pallet_id
JOIN products AS p  ON p.product_id = pa.product_id
WHERE m.movement_type = 'OUT'
GROUP BY p.sku
ORDER BY shipped DESC, p.sku;

-- 6. How many items did we ship each month?
SELECT MONTH(moved_at) AS month_number, COUNT(*) AS shipments, SUM(quantity) AS items
FROM movements
WHERE movement_type = 'OUT' AND YEAR(moved_at) = 2026
GROUP BY MONTH(moved_at)
ORDER BY month_number;

-- 7. Who handled the most movements? (window function)
SELECT e.full_name,
       COUNT(m.movement_id) AS movements,
       RANK() OVER (ORDER BY COUNT(m.movement_id) DESC) AS place
FROM employees AS e
LEFT JOIN movements AS m ON m.employee_id = e.employee_id
GROUP BY e.full_name
ORDER BY place, e.full_name;

-- 8. Which hours are the busiest?
SELECT TOP (3) DATEPART(HOUR, moved_at) AS hour_of_day, COUNT(*) AS movements
FROM movements
GROUP BY DATEPART(HOUR, moved_at)
ORDER BY movements DESC, hour_of_day;

-- 9. Which pallets has nobody touched for more than 30 days? (CTE)
WITH last_touch AS (
    SELECT pallet_id, MAX(moved_at) AS last_moved
    FROM movements
    GROUP BY pallet_id
)
SELECT pa.label, DATEDIFF(DAY, lt.last_moved, '2026-03-31') AS days_ago
FROM last_touch AS lt
JOIN pallets AS pa ON pa.pallet_id = lt.pallet_id
WHERE DATEDIFF(DAY, lt.last_moved, '2026-03-31') > 30
ORDER BY days_ago DESC, pa.label;

-- 10. What is our stock worth in each category?
SELECT p.category, SUM(pa.quantity * p.unit_price) AS stock_value
FROM pallets AS pa
JOIN products AS p ON p.product_id = pa.product_id
GROUP BY p.category
ORDER BY stock_value DESC;

-- 11. How did the stock on pallet PAL-001 change over time? (running total)
SELECT m.moved_at, m.movement_type, m.quantity,
       SUM(CASE m.movement_type WHEN 'IN'  THEN  m.quantity
                                WHEN 'OUT' THEN -m.quantity
                                ELSE 0 END)
           OVER (ORDER BY m.moved_at, m.movement_id ROWS UNBOUNDED PRECEDING) AS left_on_pallet
FROM movements AS m
JOIN pallets AS pa ON pa.pallet_id = m.pallet_id
WHERE pa.label = 'PAL-001'
ORDER BY m.moved_at, m.movement_id;

-- 12. Does every pallet match its history? An empty result means yes.
SELECT pa.label, pa.quantity
FROM pallets AS pa
JOIN movements AS m ON m.pallet_id = pa.pallet_id
GROUP BY pa.label, pa.quantity
HAVING pa.quantity <> SUM(CASE m.movement_type WHEN 'IN'  THEN  m.quantity
                                               WHEN 'OUT' THEN -m.quantity
                                               ELSE 0 END)
ORDER BY pa.label;
GO
