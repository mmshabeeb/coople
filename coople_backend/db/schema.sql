-- ============================================================================
-- COOPLE DATABASE SCHEMA (SQLite / Postgres Compatible)
-- "Meet First, Match Later" - Proximity-driven Dating & Social Platform
-- ============================================================================

PRAGMA foreign_keys = ON;

-- 1. PARTNER VENUES (GPS Macro-Anchor & BLE Beacon Beacons)
CREATE TABLE IF NOT EXISTS venues (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    category TEXT NOT NULL, -- cafe, beach, cinema, scenic, bar
    address TEXT NOT NULL,
    latitude REAL NOT NULL,
    longitude REAL NOT NULL,
    geofence_radius_m REAL DEFAULT 150.0,
    ble_beacon_uuid TEXT,
    ble_major INTEGER DEFAULT 1,
    ble_minor INTEGER DEFAULT 1,
    is_active INTEGER DEFAULT 1,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 2. USERS (Core Identity & Dating Profile)
CREATE TABLE IF NOT EXISTS users (
    id TEXT PRIMARY KEY,
    phone TEXT UNIQUE,
    email TEXT UNIQUE,
    display_name TEXT NOT NULL,
    dob DATE NOT NULL, -- YYYY-MM-DD
    gender TEXT NOT NULL, -- Man, Woman, Non-binary
    interested_in TEXT NOT NULL, -- Women, Men, Everyone
    bio TEXT,
    occupation TEXT,
    education TEXT,
    current_lat REAL,
    current_lng REAL,
    display_location TEXT DEFAULT 'Calicut, Kerala',
    verification_status TEXT DEFAULT 'verified', -- unverified, pending, verified
    shadowban_status INTEGER DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    last_active DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 3. USER MEDIA GALLERY
CREATE TABLE IF NOT EXISTS user_media (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    media_url TEXT NOT NULL,
    is_primary INTEGER DEFAULT 0,
    order_index INTEGER DEFAULT 0,
    caption TEXT,
    FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 4. USER DATING PROMPTS
CREATE TABLE IF NOT EXISTS user_prompts (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    question TEXT NOT NULL,
    answer TEXT NOT NULL,
    FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 5. USER LIFESTYLE & PERSONALITY ATTRIBUTES
CREATE TABLE IF NOT EXISTS user_lifestyle (
    user_id TEXT PRIMARY KEY,
    height_cm INTEGER,
    zodiac_sign TEXT,
    drinking TEXT DEFAULT 'Socially',
    smoking TEXT DEFAULT 'Never',
    workout TEXT DEFAULT 'Active',
    pets TEXT DEFAULT 'Dog Lover',
    languages TEXT DEFAULT 'English, Malayalam',
    FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 6. USER DISCOVERY SETTINGS
CREATE TABLE IF NOT EXISTS user_discovery (
    user_id TEXT PRIMARY KEY,
    min_age INTEGER DEFAULT 20,
    max_age INTEGER DEFAULT 35,
    max_distance_km INTEGER DEFAULT 25,
    incognito_mode INTEGER DEFAULT 0,
    FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 7. MEETS (Physical Gatherings with Strict Gender Quota Constraints)
CREATE TABLE IF NOT EXISTS meets (
    id TEXT PRIMARY KEY,
    creator_id TEXT NOT NULL,
    title TEXT NOT NULL,
    category TEXT NOT NULL, -- Coffee, Walk, Movie, Drive, Dining
    format TEXT NOT NULL, -- 1on1, 2m2f, equalGroup
    venue_id TEXT NOT NULL,
    spot_name TEXT NOT NULL,
    scheduled_at DATETIME NOT NULL,
    status TEXT DEFAULT 'open', -- open, locked, active, completed, cancelled
    max_attendees INTEGER NOT NULL,
    male_count INTEGER DEFAULT 0,
    female_count INTEGER DEFAULT 0,
    notes TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(creator_id) REFERENCES users(id),
    FOREIGN KEY(venue_id) REFERENCES venues(id)
);

-- 8. MEET ATTENDEES (Roster with Arrival & Handshake Verification)
CREATE TABLE IF NOT EXISTS meet_attendees (
    id TEXT PRIMARY KEY,
    meet_id TEXT NOT NULL,
    user_id TEXT NOT NULL,
    role TEXT DEFAULT 'attendee', -- host, attendee
    arrival_status TEXT DEFAULT 'pending', -- pending, geofence_arrived, ble_verified
    joined_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(meet_id) REFERENCES meets(id) ON DELETE CASCADE,
    FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE(meet_id, user_id)
);

-- 9. BLE PROXIMITY HANDSHAKES (Sub-3m Physical Verification)
CREATE TABLE IF NOT EXISTS ble_handshakes (
    id TEXT PRIMARY KEY,
    meet_id TEXT NOT NULL,
    user1_id TEXT NOT NULL,
    user2_id TEXT NOT NULL,
    rssi_dbm INTEGER NOT NULL,
    estimated_distance_m REAL NOT NULL,
    verified_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(meet_id) REFERENCES meets(id) ON DELETE CASCADE,
    FOREIGN KEY(user1_id) REFERENCES users(id),
    FOREIGN KEY(user2_id) REFERENCES users(id)
);
