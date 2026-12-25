BEGIN;

INSERT INTO listings (seller_id, category_id, condition_id, title, description, price)
VALUES (10, 6, 3, 'Nokia 3310', 'Classic phone, works', 20.00);

SELECT listing_id, title, price, status FROM listings ORDER BY listing_id DESC LIMIT 3;

--UPDATE:
UPDATE listings
SET price = 330.00
WHERE title = 'iPhone 12 128GB';

--10% discount for all active sofas and tables
UPDATE listings
SET price = ROUND(price * 0.90, 2)
WHERE category_id IN (10, 11) AND status = 'active';

SELECT title, price FROM listings WHERE category_id IN (10, 11) ORDER BY listing_id;

--DELETE
DELETE FROM favorites WHERE user_id = 10 AND listing_id = 2;

ROLLBACK;   --undo everything

SELECT (SELECT COUNT(*) FROM listings) AS listings,
       (SELECT COUNT(*) FROM favorites) AS favorites;
