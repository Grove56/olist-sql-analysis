-- ============================================================
-- CLEAN ORDERS FEEDER  ->  one row per order, ready for Power BI
-- ------------------------------------------------------------
-- Grain:    EXACTLY one row per order_id. No fan-out, no inflation.
-- Revenue:  order_items.price  (matches portfolio Q1; payments ignored
--           on purpose so the order_items x order_payments fan-out
--           can't happen -- the 2133 -> 1806 bug you already caught)
-- Feeds:    KPI strip, revenue-over-time, revenue-by-state,
--           delivery performance, lateness-vs-review (panels 1,2,4,5,6)
-- ============================================================

WITH order_revenue AS (
    -- order_items has MANY rows per order (one per item).
    -- Collapse to one row per order BEFORE joining, or revenue fans out.
    SELECT
        order_id,
        SUM(price) AS order_revenue
    FROM order_items
    GROUP BY order_id
),

order_review AS (
    -- A few orders carry MORE THAN ONE review.
    -- AVG collapses them to a single score per order so the join stays 1:1.
    -- (If you'd rather keep the *latest* single review instead of averaging,
    --  that's a ROW_NUMBER job -- save it for when you pick up window functions.)
    SELECT
        order_id,
        ROUND(AVG(review_score), 2) AS review_score
    FROM order_reviews
    GROUP BY order_id
)

SELECT
    o.order_id,

    -- DATE_TRUNC keeps this a real DATE (first of the month), which is what
    -- Power BI wants on a time axis -- don't hand it a 'YYYY-MM' string.
    DATE_TRUNC('month', o.order_purchase_timestamp)::date          AS order_month,

    c.customer_state,

    -- COALESCE so an order with no item rows reads 0, not NULL,
    -- and Power BI sums it cleanly.
    COALESCE(rev.order_revenue, 0)                                 AS order_revenue,

    -- NULL check FIRST: a NULL delivered date never compares TRUE, so it must
    -- be caught before the on-time / late tests (your Session 3 Q8 lesson).
    CASE
        WHEN o.order_delivered_customer_date IS NULL
            THEN 'not delivered'
        WHEN o.order_delivered_customer_date <= o.order_estimated_delivery_date
            THEN 'on time'
        ELSE 'late'
    END                                                            AS delivery_status,

    -- date - date = integer number of days. NULL when not yet delivered (correct).
    (o.order_delivered_customer_date::date
        - o.order_purchase_timestamp::date)                        AS delivery_days,

    rv.review_score

FROM orders o
INNER JOIN customers     c   ON o.customer_id = c.customer_id   -- every order has a customer
LEFT  JOIN order_revenue rev ON o.order_id    = rev.order_id    -- keep order even if no items
LEFT  JOIN order_review  rv  ON o.order_id    = rv.order_id;    -- keep order even if no review
