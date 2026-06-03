-- ============================================================
-- TOP CATEGORIES BY REVENUE  ->  top 10 product categories
-- ------------------------------------------------------------
-- Grain:    one row per category (NOT per product).
-- Revenue:  order_items.price summed across all items in a category.
-- Note:     INNER JOIN on the translation table drops products with no
--           English category mapping (intentional).
-- ============================================================

SELECT
    pcnt.product_category_name_english   AS category,
    ROUND(SUM(oi.price)::numeric, 2)     AS category_revenue
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN product_category_name_translation pcnt
    ON p.product_category_name = pcnt.product_category_name
GROUP BY pcnt.product_category_name_english
ORDER BY category_revenue DESC
LIMIT 10;
