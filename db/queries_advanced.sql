
--Average price per category, only categories with 3+ listings (GROUP BY, HAVING)
SELECT c.name AS category, COUNT(*) AS listings_count, ROUND(AVG(l.price), 2) AS avg_price
FROM listings l
JOIN categories c ON c.category_id = l.category_id
GROUP BY c.name
HAVING COUNT(*) >= 3
ORDER BY avg_price DESC;

--Listings that cost more than the average of their own category
WITH category_avg AS (
    SELECT category_id, AVG(price) AS avg_price
    FROM listings
    GROUP BY category_id
)
SELECT l.title, c.name AS category, l.price, ROUND(ca.avg_price, 2) AS category_avg
FROM listings l
JOIN categories c ON c.category_id = l.category_id
JOIN category_avg ca ON ca.category_id = l.category_id
WHERE l.price > ca.avg_price
ORDER BY c.name, l.price DESC;

--Seller rating: number of reviews and average rating
SELECT u.username AS seller, COUNT(r.review_id) AS reviews, ROUND(AVG(r.rating), 2) AS avg_rating
FROM users u
JOIN reviews r ON r.seller_id = u.user_id
GROUP BY u.username
ORDER BY avg_rating DESC, reviews DESC;

--Users who both sell and buy (INTERSECT)
SELECT u.username
FROM users u
WHERE u.user_id IN (
    SELECT seller_id FROM listings
    INTERSECT
    SELECT buyer_id FROM orders
)
ORDER BY u.username;

--Sellers who have not sold anything yet(EXCEPT)
SELECT u.username
FROM users u
WHERE u.user_id IN (
    SELECT seller_id FROM listings
    EXCEPT
    SELECT seller_id FROM listings WHERE status = 'sold'
)
ORDER BY u.username;

--Running total of daily sales(window function over an aggregate)
SELECT paid_at::date AS day,
       SUM(amount) AS daily_total,
       SUM(SUM(amount)) OVER (ORDER BY paid_at::date) AS running_total
FROM payments
WHERE status = 'completed'
GROUP BY paid_at::date
ORDER BY day;

--Custom sorting: active first, then reserved, then sold
SELECT title, status, price
FROM listings
ORDER BY
    CASE status
        WHEN 'active'   THEN 1
        WHEN 'reserved' THEN 2
        WHEN 'sold'     THEN 3
        ELSE 4
    END,
    price DESC;