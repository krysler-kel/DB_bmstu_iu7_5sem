CREATE TABLE IF NOT EXISTS drivers (
    driver_id SERIAL PRIMARY KEY,
    fio VARCHAR(100),
    number_vu VARCHAR(20),
    phone VARCHAR(20),
    email VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS vehicles (
    vehicle_id SERIAL PRIMARY KEY,
    brand VARCHAR(50),
    color VARCHAR(30),
    license_plate VARCHAR(15),
    category VARCHAR(30)   
);

CREATE TABLE IF NOT EXISTS parking_spots (
    spot_id SERIAL PRIMARY KEY,
    number VARCHAR(10),
    floor INTEGER,
    status VARCHAR(20) DEFAULT 'свободно',
    category VARCHAR(30) DEFAULT 'стандартное'
);

CREATE TABLE IF NOT EXISTS parking_slots (
    slot_id SERIAL PRIMARY KEY,
    address VARCHAR(200),
    total_spots INTEGER,
    total_floors INTEGER,
    opening_time TIME,
    closing_time TIME
);

CREATE TABLE IF NOT EXISTS parking_sessions (
    ps_id SERIAL PRIMARY KEY,
    vehicle_id INTEGER,
    slot_id INTEGER,
    spot_id INTEGER,
    driver_id INTEGER,
    entry_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    exit_time TIMESTAMP NULL
);
