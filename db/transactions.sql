-- 1. Successful purchase: COMMIT --
-- User 4(gulzat) buys listing 1(iPhone 12) for 350.
-- 4 operations need to succeed together: order, order item, listing status, payment.
BEGIN;

-- lock so nobody else can buy it at the same moment
SELECT listing_id, title, status FROM listings WHERE listing_id = 1 FOR UPDATE;

INSERT INTO orders (buyer_id, total_amount, status) VALUES (4, 350.00, 'paid');
INSERT INTO order_items (order_id, listing_id, price_at_purchase)
VALUES (currval('orders_order_id_seq'), 1, 350.00);
UPDATE listings SET status = 'sold' WHERE listing_id = 1;
INSERT INTO payments (order_id, method, amount, status)
VALUES (currval('orders_order_id_seq'), 'card', 350.00, 'completed');

COMMIT;

SELECT l.title, l.status, o.order_id, o.status AS order_status, p.amount, p.status AS payment_status
FROM listings l
JOIN order_items oi ON oi.listing_id = l.listing_id
JOIN orders o ON o.order_id = oi.order_id
JOIN payments p ON p.order_id = o.order_id
WHERE l.listing_id = 1;


-- 2. Failed purchase: ROLLBACK (atomicity) --
-- The payment has a negative amount, so the CHECK constraint fails.
BEGIN;

INSERT INTO orders (buyer_id, total_amount, status) VALUES (6, 420.00, 'paid');
INSERT INTO order_items (order_id, listing_id, price_at_purchase)
VALUES (currval('orders_order_id_seq'), 2, 420.00);
UPDATE listings SET status = 'sold' WHERE listing_id = 2;
INSERT INTO payments (order_id, method, amount, status)
VALUES (currval('orders_order_id_seq'), 'card', -420.00, 'completed');

ROLLBACK;   --transaction is failed, so this undoes the order and the status change

SELECT listing_id, title, status FROM listings WHERE listing_id = 2;   
SELECT COUNT(*) AS orders_count FROM orders;                       


-- 3. SAVEPOINT: an order with several items --
-- User 8 (isa) buys listings 4 and 6. Adding listing 5 fails (price 0),
-- so we roll back to the savepoint and continue with listing 6.
BEGIN;

INSERT INTO orders (buyer_id, total_amount, status) VALUES (8, 195.00, 'paid');

INSERT INTO order_items (order_id, listing_id, price_at_purchase)
VALUES (currval('orders_order_id_seq'), 4, 45.00);
UPDATE listings SET status = 'sold' WHERE listing_id = 4;

SAVEPOINT after_item_4;

INSERT INTO order_items (order_id, listing_id, price_at_purchase)
VALUES (currval('orders_order_id_seq'), 5, 0.00);                  

ROLLBACK TO SAVEPOINT after_item_4;   --only the failed item is undone, item 4 stays

INSERT INTO order_items (order_id, listing_id, price_at_purchase)
VALUES (currval('orders_order_id_seq'), 6, 150.00);
UPDATE listings SET status = 'sold' WHERE listing_id = 6;

INSERT INTO payments (order_id, method, amount, status)
VALUES (currval('orders_order_id_seq'), 'transfer', 195.00, 'completed');

COMMIT;

SELECT oi.order_id, l.listing_id, l.title, l.status, oi.price_at_purchase
FROM order_items oi
JOIN listings l ON l.listing_id = oi.listing_id
WHERE oi.order_id = (SELECT MAX(order_id) FROM orders)
ORDER BY l.listing_id;   --listings 4 and 6; listing 5 is not in the order and stays 'active'


-- 4. Consistency: the foreign key protects the data --
INSERT INTO orders (buyer_id, total_amount) VALUES (999, 10.00);   --user 999 does not exist

-- 5. Isolation levels --
SHOW transaction_isolation;

BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT COUNT(*) AS active_listings FROM listings WHERE status = 'active';
SELECT COUNT(*) AS active_listings FROM listings WHERE status = 'active';  
COMMIT;

BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SELECT COUNT(*) AS sold_listings FROM listings WHERE status = 'sold';
COMMIT;

--6. Atomic error handling in a DO block --
-- Buy listing 11 only if it is still active. If not, the error cancels everything.
DO $$
BEGIN
    IF (SELECT status FROM listings WHERE listing_id = 11) <> 'active' THEN
        RAISE EXCEPTION 'Listing 11 is not available';
    END IF;

    INSERT INTO orders (buyer_id, total_amount, status) VALUES (9, 90.00, 'paid');
    INSERT INTO order_items (order_id, listing_id, price_at_purchase)
    VALUES (currval('orders_order_id_seq'), 11, 90.00);
    UPDATE listings SET status = 'sold' WHERE listing_id = 11;
    INSERT INTO payments (order_id, method, amount, status)
    VALUES (currval('orders_order_id_seq'), 'cash', 90.00, 'completed');
END $$;

SELECT listing_id, title, status FROM listings WHERE listing_id = 11;   --'sold'

--Run the same block again: now listing 11 is sold, so it raises an error
--(expected error) and changes nothing.
DO $$
BEGIN
    IF (SELECT status FROM listings WHERE listing_id = 11) <> 'active' THEN
        RAISE EXCEPTION 'Listing 11 is not available';
    END IF;
    INSERT INTO orders (buyer_id, total_amount, status) VALUES (9, 90.00, 'paid');
END $$;

SELECT COUNT(*) AS orders_count FROM orders;
