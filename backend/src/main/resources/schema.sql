-- ==============================
-- Food Delivery App Database Schema
-- PostgreSQL DDL
-- ==============================

-- ENUMS (safe re-run: skip if already exists)
DO $$ BEGIN
  CREATE TYPE user_role AS ENUM ('CUSTOMER', 'ADMIN', 'RESTAURANT_OWNER');
EXCEPTION WHEN duplicate_object THEN null; END $$;

DO $$ BEGIN
  CREATE TYPE order_status AS ENUM ('PLACED', 'CONFIRMED', 'PREPARING', 'OUT_FOR_DELIVERY', 'DELIVERED', 'CANCELLED');
EXCEPTION WHEN duplicate_object THEN null; END $$;

DO $$ BEGIN
  CREATE TYPE payment_method AS ENUM ('CASH_ON_DELIVERY', 'RAZORPAY');
EXCEPTION WHEN duplicate_object THEN null; END $$;

DO $$ BEGIN
  CREATE TYPE payment_status AS ENUM ('PENDING', 'SUCCESS', 'FAILED', 'REFUNDED');
EXCEPTION WHEN duplicate_object THEN null; END $$;

DO $$ BEGIN
  CREATE TYPE item_type AS ENUM ('VEG', 'NON_VEG', 'VEGAN');
EXCEPTION WHEN duplicate_object THEN null; END $$;

-- ==============================
-- USERS
-- ==============================
CREATE TABLE IF NOT EXISTS users (
    id          BIGSERIAL PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    email       VARCHAR(150) NOT NULL UNIQUE,
    password    VARCHAR(255) NOT NULL,
    phone       VARCHAR(15),
    profile_pic VARCHAR(500),
    role        user_role NOT NULL DEFAULT 'CUSTOMER',
    is_active   BOOLEAN NOT NULL DEFAULT TRUE,
    fcm_token   VARCHAR(500),
    created_at  TIMESTAMP DEFAULT NOW(),
    updated_at  TIMESTAMP DEFAULT NOW()
);

-- ==============================
-- ADDRESSES
-- ==============================
CREATE TABLE IF NOT EXISTS addresses (
    id           BIGSERIAL PRIMARY KEY,
    user_id      BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    label        VARCHAR(50) DEFAULT 'Home',
    address_line VARCHAR(255) NOT NULL,
    city         VARCHAR(100) NOT NULL,
    state        VARCHAR(100) NOT NULL,
    pincode      VARCHAR(10) NOT NULL,
    latitude     DECIMAL(10, 8),
    longitude    DECIMAL(11, 8),
    is_default   BOOLEAN DEFAULT FALSE,
    created_at   TIMESTAMP DEFAULT NOW()
);

-- ==============================
-- CATEGORIES
-- ==============================
CREATE TABLE IF NOT EXISTS categories (
    id         BIGSERIAL PRIMARY KEY,
    name       VARCHAR(100) NOT NULL UNIQUE,
    image_url  VARCHAR(500),
    is_active  BOOLEAN DEFAULT TRUE
);

-- ==============================
-- RESTAURANTS
-- ==============================
CREATE TABLE IF NOT EXISTS restaurants (
    id               BIGSERIAL PRIMARY KEY,
    name             VARCHAR(200) NOT NULL,
    description      TEXT,
    image_url        VARCHAR(500),
    cover_image_url  VARCHAR(500),
    phone            VARCHAR(15),
    email            VARCHAR(150),
    address_line     VARCHAR(255) NOT NULL,
    city             VARCHAR(100) NOT NULL,
    state            VARCHAR(100) NOT NULL,
    pincode          VARCHAR(10) NOT NULL,
    latitude         DECIMAL(10, 8),
    longitude        DECIMAL(11, 8),
    rating           DECIMAL(2, 1) DEFAULT 0.0,
    total_ratings    INT DEFAULT 0,
    min_order_amount DECIMAL(10, 2) DEFAULT 0,
    avg_delivery_time INT DEFAULT 30,
    delivery_charge  DECIMAL(10, 2) DEFAULT 30.00,
    is_veg_only      BOOLEAN DEFAULT FALSE,
    is_active        BOOLEAN DEFAULT TRUE,
    owner_id         BIGINT REFERENCES users(id),
    created_at       TIMESTAMP DEFAULT NOW(),
    updated_at       TIMESTAMP DEFAULT NOW()
);

-- ==============================
-- RESTAURANT_CATEGORIES (Many-to-Many)
-- ==============================
CREATE TABLE IF NOT EXISTS restaurant_categories (
    restaurant_id BIGINT REFERENCES restaurants(id) ON DELETE CASCADE,
    category_id   BIGINT REFERENCES categories(id) ON DELETE CASCADE,
    PRIMARY KEY (restaurant_id, category_id)
);

-- ==============================
-- MENU_ITEMS
-- ==============================
CREATE TABLE IF NOT EXISTS menu_items (
    id            BIGSERIAL PRIMARY KEY,
    restaurant_id BIGINT NOT NULL REFERENCES restaurants(id) ON DELETE CASCADE,
    category_id   BIGINT REFERENCES categories(id),
    name          VARCHAR(200) NOT NULL,
    description   TEXT,
    price         DECIMAL(10, 2) NOT NULL,
    image_url     VARCHAR(500),
    item_type     item_type NOT NULL DEFAULT 'VEG',
    is_available  BOOLEAN DEFAULT TRUE,
    is_featured   BOOLEAN DEFAULT FALSE,
    rating        DECIMAL(2, 1) DEFAULT 0.0,
    created_at    TIMESTAMP DEFAULT NOW(),
    updated_at    TIMESTAMP DEFAULT NOW()
);

-- ==============================
-- CARTS
-- ==============================
CREATE TABLE IF NOT EXISTS carts (
    id            BIGSERIAL PRIMARY KEY,
    user_id       BIGINT NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
    restaurant_id BIGINT REFERENCES restaurants(id),
    created_at    TIMESTAMP DEFAULT NOW(),
    updated_at    TIMESTAMP DEFAULT NOW()
);

-- ==============================
-- CART_ITEMS
-- ==============================
CREATE TABLE IF NOT EXISTS cart_items (
    id           BIGSERIAL PRIMARY KEY,
    cart_id      BIGINT NOT NULL REFERENCES carts(id) ON DELETE CASCADE,
    menu_item_id BIGINT NOT NULL REFERENCES menu_items(id) ON DELETE CASCADE,
    quantity     INT NOT NULL DEFAULT 1,
    unit_price   DECIMAL(10, 2) NOT NULL,
    created_at   TIMESTAMP DEFAULT NOW(),
    UNIQUE (cart_id, menu_item_id)
);

-- ==============================
-- OFFERS / COUPONS
-- ==============================
CREATE TABLE IF NOT EXISTS offers (
    id                BIGSERIAL PRIMARY KEY,
    code              VARCHAR(50) NOT NULL UNIQUE,
    description       VARCHAR(255),
    discount_percent  DECIMAL(5, 2),
    discount_amount   DECIMAL(10, 2),
    min_order_amount  DECIMAL(10, 2) DEFAULT 0,
    max_discount      DECIMAL(10, 2),
    restaurant_id     BIGINT REFERENCES restaurants(id),
    is_active         BOOLEAN DEFAULT TRUE,
    valid_from        TIMESTAMP,
    valid_until       TIMESTAMP,
    usage_limit       INT,
    usage_count       INT DEFAULT 0,
    created_at        TIMESTAMP DEFAULT NOW()
);

-- ==============================
-- ORDERS
-- ==============================
CREATE TABLE IF NOT EXISTS orders (
    id                  BIGSERIAL PRIMARY KEY,
    order_number        VARCHAR(20) NOT NULL UNIQUE,
    user_id             BIGINT NOT NULL REFERENCES users(id),
    restaurant_id       BIGINT NOT NULL REFERENCES restaurants(id),
    delivery_address_id BIGINT NOT NULL REFERENCES addresses(id),
    status              order_status NOT NULL DEFAULT 'PLACED',
    subtotal            DECIMAL(10, 2) NOT NULL,
    gst_amount          DECIMAL(10, 2) NOT NULL DEFAULT 0,
    delivery_charge     DECIMAL(10, 2) NOT NULL DEFAULT 0,
    discount_amount     DECIMAL(10, 2) DEFAULT 0,
    grand_total         DECIMAL(10, 2) NOT NULL,
    coupon_code         VARCHAR(50),
    payment_method      payment_method NOT NULL,
    estimated_delivery  TIMESTAMP,
    special_instructions TEXT,
    created_at          TIMESTAMP DEFAULT NOW(),
    updated_at          TIMESTAMP DEFAULT NOW()
);

-- ==============================
-- ORDER_ITEMS
-- ==============================
CREATE TABLE IF NOT EXISTS order_items (
    id           BIGSERIAL PRIMARY KEY,
    order_id     BIGINT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    menu_item_id BIGINT NOT NULL REFERENCES menu_items(id),
    name         VARCHAR(200) NOT NULL,
    quantity     INT NOT NULL,
    unit_price   DECIMAL(10, 2) NOT NULL,
    total_price  DECIMAL(10, 2) NOT NULL
);

-- ==============================
-- PAYMENTS
-- ==============================
CREATE TABLE IF NOT EXISTS payments (
    id                  BIGSERIAL PRIMARY KEY,
    order_id            BIGINT NOT NULL UNIQUE REFERENCES orders(id),
    razorpay_order_id   VARCHAR(100),
    razorpay_payment_id VARCHAR(100),
    razorpay_signature  VARCHAR(300),
    amount              DECIMAL(10, 2) NOT NULL,
    currency            VARCHAR(5) DEFAULT 'INR',
    status              payment_status NOT NULL DEFAULT 'PENDING',
    method              payment_method NOT NULL,
    created_at          TIMESTAMP DEFAULT NOW(),
    updated_at          TIMESTAMP DEFAULT NOW()
);

-- ==============================
-- ORDER STATUS HISTORY
-- ==============================
CREATE TABLE IF NOT EXISTS order_status_history (
    id         BIGSERIAL PRIMARY KEY,
    order_id   BIGINT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    status     order_status NOT NULL,
    note       VARCHAR(255),
    created_at TIMESTAMP DEFAULT NOW()
);

-- ==============================
-- INDEXES
-- ==============================
CREATE INDEX IF NOT EXISTS idx_orders_user_id ON orders(user_id);
CREATE INDEX IF NOT EXISTS idx_orders_restaurant_id ON orders(restaurant_id);
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(status);
CREATE INDEX IF NOT EXISTS idx_menu_items_restaurant_id ON menu_items(restaurant_id);
CREATE INDEX IF NOT EXISTS idx_cart_items_cart_id ON cart_items(cart_id);
CREATE INDEX IF NOT EXISTS idx_restaurants_city ON restaurants(city);
CREATE INDEX IF NOT EXISTS idx_addresses_user_id ON addresses(user_id);

-- ==============================
-- SEED DATA
-- ==============================
INSERT INTO categories (name, image_url) VALUES
    ('Fast Food', 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=200'),
    ('Pizza', 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=200'),
    ('Biryani', 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=200'),
    ('Chinese', 'https://images.unsplash.com/photo-1563245372-f21724e3856d?w=200'),
    ('Desserts', 'https://images.unsplash.com/photo-1587314168485-3236d6710814?w=200'),
    ('South Indian', 'https://images.unsplash.com/photo-1630383249896-483b43fcb0e5?w=200'),
    ('North Indian', 'https://images.unsplash.com/photo-1585937421612-70a008356fbe?w=200'),
    ('Healthy', 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=200')
ON CONFLICT (name) DO NOTHING;

-- Admin user (password: Admin@123 - bcrypt encoded)
INSERT INTO users (name, email, password, phone, role) VALUES
    ('Admin', 'admin@foodapp.com', '$2a$10$N8jWCJKL7rkajBIVjJy0Pu.xYpYv5hBtJWS6GMm4/Ib8LS3H0Yne6', '9999999999', 'ADMIN')
ON CONFLICT (email) DO NOTHING;
