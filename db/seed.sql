TRUNCATE reviews, payments, order_items, orders, favorites, listing_images,
    listings, conditions, categories, user_profiles, users, cities
    RESTART IDENTITY CASCADE;


INSERT INTO cities (name) VALUES
('Bishkek'),    
('Osh'),         
('Jalal-Abad'),   
('Karakol'),      
('Tokmok');     

INSERT INTO conditions (name) VALUES
('New'),         
('Like new'),    
('Good'),         
('Fair');        

-- Top-level categories(IDs 1-5)
INSERT INTO categories (name, parent_category_id) VALUES
('Electronics', NULL),
('Clothing', NULL),
('Furniture', NULL),
('Books', NULL),
('Sports', NULL);

-- Sub-categories(IDs 6-13)
INSERT INTO categories (name, parent_category_id) VALUES
('Phones', 1),          
('Laptops', 1),          
('Mens Clothing', 2),    
('Womens Clothing', 2),   
('Sofas', 3),           
('Tables', 3),           
('Textbooks', 4),        
('Bicycles', 5);         

INSERT INTO users (username, email, phone, city_id, is_active) VALUES
('aibek',     'aibek@example.com',     '+996700100001', 1, TRUE),   
('ainura',    'ainura@example.com',    '+996700100002', 1, TRUE),   
('bakyt',     'bakyt@example.com',     '+996700100003', 2, TRUE),    
('gulzat',    'gulzat@example.com',    '+996700100004', 1, TRUE),    
('nursultan', 'nursultan@example.com', '+996700100005', 3, TRUE),   
('meerim',    'meerim@example.com',    '+996700100006', 1, TRUE),    
('samir',     'samir@auca.kg',         '+996700100007', 2, TRUE),    
('isa',       'isa@example.com',       '+996700100008', 4, TRUE),    
('adil',      'adil@example.com',      NULL,            1, TRUE),   
('azalea',    'azalea@example.com',    '+996700100010', 5, FALSE);   --no listings, inactive

INSERT INTO user_profiles (user_id, full_name, bio, avatar_url) VALUES
(1, 'Aibek Sharshenov',      'Tech lover, sells gadgets',      NULL),
(2, 'Ainura Toktomamatova',  'Moving out, selling my things',  NULL),
(3, 'Bakyt Mamatov',         'Clothes and furniture',          NULL),
(4, 'Gulzat Sultanova',      'Student, books and furniture',   NULL),
(5, 'Nursultan Isakov',      'Cyclist',                        NULL),
(6, 'Meerim Bekova',         'Fashion and phones',             NULL),
(7, 'Samir Sabirov',         'Laptops and sneakers',           NULL),
(8, 'Isa Satimbaev',         'Selling furniture',              NULL);

INSERT INTO listings (seller_id, category_id, condition_id, title, description, price, status, created_at) VALUES
(1,  6, 3, 'iPhone 12 128GB',            'Works perfectly, battery 85%',  350.00, 'active',   '2026-09-01 10:00'),  -- 1
(1,  7, 3, 'Lenovo ThinkPad T480',       'i5, 16GB RAM, 256GB SSD',       420.00, 'active',   '2026-09-05 12:30'),  -- 2
(2,  6, 2, 'Samsung Galaxy S21',         'Like new, with case',           300.00, 'sold',     '2026-08-20 09:15'),  -- 3
(2,  9, 2, 'Winter coat size M',         'Worn one season',                45.00, 'active',   '2026-10-02 14:00'),  -- 4
(3,  8, 3, 'Leather jacket L',           'Genuine leather',                80.00, 'active',   '2026-10-10 16:45'),  -- 5
(3, 10, 4, 'Corner sofa',                'Some scratches',                150.00, 'active',   '2026-10-12 11:20'),  -- 6
(4, 11, 3, 'Wooden dining table',        'Seats six',                      90.00, 'reserved', '2026-10-15 13:10'),  -- 7
(4, 12, 3, 'Database Systems textbook',  'Good condition',                 15.00, 'active',   '2026-10-18 18:00'),  -- 8
(5, 13, 3, 'Mountain bike 27.5',         'Recently serviced',             180.00, 'active',   '2026-09-20 08:30'),  -- 9
(5,  7, 2, 'MacBook Air M1',             '8GB / 256GB, battery 92%',      750.00, 'sold',     '2026-09-25 10:10'),  -- 10
(6,  6, 4, 'Xiaomi Redmi Note 10',       'Screen has small scratches',     90.00, 'active',   '2026-11-01 15:00'),  -- 11
(6,  9, 1, 'Dress, never worn',          'Tags attached',                  25.00, 'active',   '2026-11-03 17:30'),  -- 12
(1, 12, 3, 'Calculus textbook',          'Some notes in pencil',           12.00, 'sold',     '2026-09-08 12:00'),  -- 13
(2, 13, 4, 'Kids bike',                  'Needs new tires',                40.00, 'active',   '2026-11-05 10:00'),  -- 14
(7,  7, 3, 'HP Pavilion 15',             'i7, 12GB RAM',                  380.00, 'active',   '2026-11-08 09:00'),  -- 15
(7,  8, 2, 'Sneakers size 42',           'Worn twice',                     35.00, 'sold',     '2026-10-01 19:00'),  -- 16
(8, 10, 3, 'Two-seat sofa',              'Gray fabric',                   120.00, 'active',   '2026-11-10 12:00'),  -- 17
(8,  6, 3, 'iPhone 11',                  '64GB',                          250.00, 'removed',  '2026-10-22 20:00'),  -- 18
(9, 11, 2, 'Office desk',                'White, with drawers',            70.00, 'active',   '2026-11-12 14:30'),  -- 19
(9, 12, 3, 'Python programming book',    'Beginner level',                 18.00, 'active',   '2026-11-15 11:00');  -- 20

INSERT INTO listing_images (listing_id, url, is_main) VALUES
(1,  'https://example.com/img/iphone12_1.jpg',  TRUE),
(1,  'https://example.com/img/iphone12_2.jpg',  FALSE),
(2,  'https://example.com/img/thinkpad_1.jpg',  TRUE),
(3,  'https://example.com/img/galaxy_1.jpg',    TRUE),
(4,  'https://example.com/img/coat_1.jpg',      TRUE),
(5,  'https://example.com/img/jacket_1.jpg',    TRUE),
(6,  'https://example.com/img/sofa_1.jpg',      TRUE),
(7,  'https://example.com/img/table_1.jpg',     TRUE),
(9,  'https://example.com/img/bike_1.jpg',      TRUE),
(10, 'https://example.com/img/macbook_1.jpg',   TRUE),
(10, 'https://example.com/img/macbook_2.jpg',   FALSE),
(11, 'https://example.com/img/redmi_1.jpg',     TRUE),
(12, 'https://example.com/img/dress_1.jpg',     TRUE),
(15, 'https://example.com/img/hp_1.jpg',        TRUE),
(17, 'https://example.com/img/sofa2_1.jpg',     TRUE),
(19, 'https://example.com/img/desk_1.jpg',      TRUE);

INSERT INTO favorites (user_id, listing_id) VALUES
(1, 9), (1, 15), (2, 1), (2, 10), (3, 1), (3, 6),
(4, 9), (5, 4), (6, 2), (7, 1), (8, 9), (9, 11);

INSERT INTO orders (buyer_id, order_date, total_amount, status) VALUES
(4, '2026-08-25 10:00', 300.00, 'paid'),        --listing 3
(6, '2026-10-05 12:00', 762.00, 'paid'),        --listings 10 and 13
(5, '2026-10-20 18:30',  35.00, 'paid'),        --listing 16
(3, '2026-11-02 09:00',  25.00, 'cancelled');   --listing 12

INSERT INTO order_items (order_id, listing_id, price_at_purchase) VALUES
(1, 3,  300.00),
(2, 10, 750.00),
(2, 13,  12.00),
(3, 16,  35.00),
(4, 12,  25.00);

INSERT INTO payments (order_id, method, amount, status, paid_at) VALUES
(1, 'card',     300.00, 'completed', '2026-08-25 10:05'),
(2, 'transfer', 762.00, 'completed', '2026-10-05 12:10'),
(3, 'cash',      35.00, 'completed', '2026-10-20 18:45'),
(4, 'card',      25.00, 'failed',    '2026-11-02 09:05');

INSERT INTO reviews (order_id, reviewer_id, seller_id, rating, comment, created_at) VALUES
(1, 4, 2, 5, 'Great phone, fast delivery', '2026-08-27 12:00'),
(2, 6, 5, 4, 'Laptop as described',        '2026-10-07 15:00'),
(3, 5, 7, 5, 'Nice sneakers',              '2026-10-22 10:00');

-- Check --
SELECT 'cities' AS table_name, COUNT(*) AS rows FROM cities
UNION ALL SELECT 'conditions', COUNT(*) FROM conditions
UNION ALL SELECT 'categories', COUNT(*) FROM categories
UNION ALL SELECT 'users', COUNT(*) FROM users
UNION ALL SELECT 'user_profiles', COUNT(*) FROM user_profiles
UNION ALL SELECT 'listings', COUNT(*) FROM listings
UNION ALL SELECT 'listing_images', COUNT(*) FROM listing_images
UNION ALL SELECT 'favorites', COUNT(*) FROM favorites
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'reviews', COUNT(*) FROM reviews;
