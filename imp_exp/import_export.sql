
DELETE FROM cities WHERE name IN ('Naryn', 'Batken');
DELETE FROM listings WHERE title IN
    ('Nintendo Switch', 'Road bike', 'Winter boots size 39', 'Bookshelf', 'Algorithms textbook', 'Smart watch');
DROP TABLE IF EXISTS listings_import;

--Export tables to CSV--
\copy cities TO 'data/cities_export.csv' WITH CSV HEADER

\copy (SELECT l.listing_id, l.title, l.price, c.name AS category, u.username AS seller FROM listings l JOIN categories c ON c.category_id = l.category_id JOIN users u ON u.user_id = l.seller_id WHERE l.status = 'active' ORDER BY l.listing_id) TO 'data/active_listings.csv' WITH CSV HEADER

\! head -5 data/cities_export.csv
\! head -5 data/active_listings.csv

-- 
\copy cities (name) FROM 'data/new_cities.csv' WITH CSV HEADER

SELECT * FROM cities ORDER BY city_id;   -- Naryn and Batken were added

CREATE TABLE listings_import (
    title VARCHAR(150),
    description TEXT,
    price NUMERIC(10,2),
    category_name VARCHAR(100),
    seller_username VARCHAR(50),
    condition_name VARCHAR(30)
);

\copy listings_import FROM 'data/new_listings.csv' WITH CSV HEADER

SELECT * FROM listings_import;

-- Validation:rows that cannot be matched ("Gadgets" is not a category)
SELECT i.title, i.category_name
FROM listings_import i
LEFT JOIN categories c ON c.name = i.category_name
WHERE c.category_id IS NULL;

-- Load only the valid rows
INSERT INTO listings (seller_id, category_id, condition_id, title, description, price)
SELECT u.user_id, c.category_id, co.condition_id, i.title, i.description, i.price
FROM listings_import i
JOIN users u ON u.username = i.seller_username
JOIN categories c ON c.name = i.category_name
JOIN conditions co ON co.name = i.condition_name;

SELECT listing_id, title, price, status FROM listings WHERE listing_id > 20 ORDER BY listing_id;


SELECT (SELECT COUNT(*) FROM listings_import) AS rows_in_csv,
       (SELECT COUNT(*) FROM listings WHERE listing_id > 20) AS rows_loaded;

DROP TABLE listings_import;