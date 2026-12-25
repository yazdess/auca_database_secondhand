--Latest 20 active listings(WHERE, ORDER BY, LIMIT)
SELECT listing_id, title, price, created_at
FROM listings
WHERE status = 'active'
ORDER BY created_at DESC
LIMIT 20;

--Search by a word in the title(ILIKE is case-insensitive)
SELECT title, price
FROM listings
WHERE title ILIKE '%iphone%' AND status = 'active';

--Listings with a price between 50 and 200(BETWEEN)
SELECT title, price
FROM listings
WHERE price BETWEEN 50 AND 200 AND status = 'active'
ORDER BY price;

--Listings with the category name(JOIN)
SELECT l.title, c.name AS category, l.price
FROM listings l
JOIN categories c ON c.category_id = l.category_id
WHERE l.status = 'active'
ORDER BY c.name, l.price;

--Listings with the seller and the seller's city(JOIN of three tables)
SELECT l.title, u.username AS seller, ci.name AS city
FROM listings l
JOIN users u ON u.user_id = l.seller_id
LEFT JOIN cities ci ON ci.city_id = u.city_id
WHERE l.status = 'active'
ORDER BY ci.name, l.title;

--Users who have no listings(LEFT JOIN ... IS NULL)
SELECT u.user_id, u.username
FROM users u
LEFT JOIN listings l ON l.seller_id = u.user_id
WHERE l.listing_id IS NULL;

--Favorites of one user(JOIN through the junction table)
SELECT u.username, l.title, l.price
FROM favorites f
JOIN users u ON u.user_id = f.user_id
JOIN listings l ON l.listing_id = f.listing_id
WHERE u.username = 'aibek';

--Number of listings in each category(COUNT, GROUP BY)
SELECT c.name AS category, COUNT(l.listing_id) AS listings_count
FROM categories c
LEFT JOIN listings l ON l.category_id = c.category_id
GROUP BY c.name
ORDER BY listings_count DESC, c.name;

--Top 5 most expensive active listings
SELECT title, price
FROM listings
WHERE status = 'active'
ORDER BY price DESC
LIMIT 5;
