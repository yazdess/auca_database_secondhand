\timing on

DROP INDEX IF EXISTS idx_listings_seller_id;
DROP INDEX IF EXISTS idx_listings_category_price;
DROP INDEX IF EXISTS idx_listings_active_price;
DROP INDEX IF EXISTS idx_order_items_listing_id;
DELETE FROM listings WHERE title LIKE 'Generated item %';

INSERT INTO listings (seller_id, category_id, condition_id, title, description, price, status, created_at)
SELECT 1 + (random() * 9)::int,
       6 + (random() * 7)::int,
       1 + (random() * 3)::int,
       'Generated item ' || g,
       'Generated listing for index tests',
       ROUND((random() * 1000 + 1)::numeric, 2),
       (ARRAY['active', 'active', 'active', 'sold', 'removed'])[1 + (random() * 4)::int],
       NOW() - (random() * 365) * INTERVAL '1 day'
FROM generate_series(1, 100000) AS g;

ANALYZE listings;   --update statistics so the planner makes good decisions
SELECT COUNT(*) AS total_listings FROM listings;


--BEFORE: no indexes (only the primary key)--
--Query A: active listings of one category, cheapest first
EXPLAIN ANALYZE
SELECT listing_id, title, price
FROM listings
WHERE category_id = 7 AND status = 'active'
ORDER BY price
LIMIT 20;
--Query B: all listings of one seller
EXPLAIN ANALYZE
SELECT listing_id, title, price
FROM listings
WHERE seller_id = 3;
--Query C: the 10 cheapest active listings
EXPLAIN ANALYZE
SELECT listing_id, title, price
FROM listings
WHERE status = 'active'
ORDER BY price
LIMIT 10;


--Create indexes--
CREATE INDEX idx_listings_seller_id ON listings (seller_id);
CREATE INDEX idx_listings_category_price ON listings (category_id, price);
CREATE INDEX idx_listings_active_price ON listings (price) WHERE status = 'active';
CREATE INDEX idx_order_items_listing_id ON order_items (listing_id);

ANALYZE listings;


--AFTER: the same queries--
EXPLAIN ANALYZE
SELECT listing_id, title, price
FROM listings
WHERE category_id = 7 AND status = 'active'
ORDER BY price
LIMIT 20;

EXPLAIN ANALYZE
SELECT listing_id, title, price
FROM listings
WHERE seller_id = 3;

EXPLAIN ANALYZE
SELECT listing_id, title, price
FROM listings
WHERE status = 'active'
ORDER BY price
LIMIT 10;


\di
\d listings


DELETE FROM listings WHERE title LIKE 'Generated item %';
ANALYZE listings;
SELECT COUNT(*) AS listings_after_cleanup FROM listings;   -- back to 20 (or 25 if you ran 08_import_export.sql)

\timing off
