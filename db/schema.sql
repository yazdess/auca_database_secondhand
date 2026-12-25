DROP TABLE IF EXISTS listings_import, reviews, payments, order_items, orders,
    favorites, listing_images, listings, conditions, categories,
    user_profiles, users, cities CASCADE;


CREATE TABLE cities (
    city_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE conditions (
    condition_id SERIAL PRIMARY KEY,
    name VARCHAR(30) NOT NULL UNIQUE          -- New, Like new, Good, Fair
);

CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    parent_category_id INTEGER REFERENCES categories (category_id) ON DELETE SET NULL
);

-- Users --
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20),
    city_id INTEGER REFERENCES cities (city_id) ON UPDATE CASCADE ON DELETE SET NULL,
    registered_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_users_phone CHECK (phone IS NULL OR phone ~ '^\+[0-9]{9,15}$')
);

CREATE TABLE user_profiles (
    user_id INTEGER PRIMARY KEY REFERENCES users (user_id) ON DELETE CASCADE,
    full_name VARCHAR(100),
    bio TEXT,
    avatar_url VARCHAR(255)
);

-- Listings --
CREATE TABLE listings (
    listing_id SERIAL PRIMARY KEY,
    seller_id INTEGER NOT NULL REFERENCES users (user_id) ON DELETE RESTRICT,
    category_id INTEGER NOT NULL REFERENCES categories (category_id),
    condition_id INTEGER NOT NULL REFERENCES conditions (condition_id),
    title VARCHAR(150) NOT NULL,
    description TEXT,
    views_count INTEGER NOT NULL DEFAULT 0,
    price NUMERIC(10,2) NOT NULL CHECK (price > 0),
    status VARCHAR(20) NOT NULL DEFAULT 'active'
        CHECK (status IN ('active', 'reserved', 'sold', 'removed')),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE listing_images (
    image_id SERIAL PRIMARY KEY,
    listing_id INTEGER NOT NULL REFERENCES listings (listing_id) ON DELETE CASCADE,
    url VARCHAR(255) NOT NULL,
    is_main BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE favorites (
    user_id INTEGER REFERENCES users (user_id) ON DELETE CASCADE,
    listing_id INTEGER REFERENCES listings (listing_id) ON DELETE CASCADE,
    added_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, listing_id)
);

-- Orders and payments --
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    buyer_id INTEGER NOT NULL REFERENCES users (user_id),
    order_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_amount NUMERIC(10,2) NOT NULL CHECK (total_amount >= 0),
    status VARCHAR(20) NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'paid', 'cancelled'))
);

CREATE TABLE order_items (
    order_id INTEGER REFERENCES orders (order_id) ON DELETE CASCADE,
    listing_id INTEGER REFERENCES listings (listing_id),
    price_at_purchase NUMERIC(10,2) NOT NULL CHECK (price_at_purchase > 0),
    PRIMARY KEY (order_id, listing_id)
);

CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders (order_id),
    method VARCHAR(20) NOT NULL CHECK (method IN ('card', 'cash', 'transfer')),
    amount NUMERIC(10,2) NOT NULL CHECK (amount > 0),
    status VARCHAR(20) NOT NULL DEFAULT 'completed'
        CHECK (status IN ('pending', 'completed', 'failed')),
    paid_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

--One review per order(UNIQUE makes it one-to-one with orders)
CREATE TABLE reviews (
    review_id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL UNIQUE REFERENCES orders (order_id),
    reviewer_id INTEGER NOT NULL REFERENCES users (user_id),
    seller_id INTEGER NOT NULL REFERENCES users (user_id),
    rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (reviewer_id <> seller_id)
);
