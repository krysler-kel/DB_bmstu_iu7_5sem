
ALTER TABLE drivers ALTER COLUMN fio SET NOT NULL;
ALTER TABLE drivers ALTER COLUMN number_vu SET NOT NULL;
ALTER TABLE drivers ALTER COLUMN phone SET NOT NULL;
ALTER TABLE drivers ALTER COLUMN email SET NOT NULL;

ALTER TABLE drivers ADD CONSTRAINT uk_drivers_number_vu UNIQUE (number_vu);
ALTER TABLE drivers ADD CONSTRAINT uk_drivers_email UNIQUE (email);


ALTER TABLE vehicles ALTER COLUMN brand SET NOT NULL;
ALTER TABLE vehicles ALTER COLUMN color SET NOT NULL;
ALTER TABLE vehicles ALTER COLUMN license_plate SET NOT NULL;
ALTER TABLE vehicles ALTER COLUMN category SET NOT NULL;

ALTER TABLE vehicles ADD CONSTRAINT uk_vehicles_license_plate UNIQUE (license_plate);


ALTER TABLE parking_spots ALTER COLUMN number SET NOT NULL;
ALTER TABLE parking_spots ALTER COLUMN floor SET NOT NULL;
ALTER TABLE parking_spots ALTER COLUMN status SET NOT NULL;
ALTER TABLE parking_spots ALTER COLUMN category SET NOT NULL;


ALTER TABLE parking_slots ALTER COLUMN address SET NOT NULL;
ALTER TABLE parking_slots ALTER COLUMN total_spots SET NOT NULL;
ALTER TABLE parking_slots ALTER COLUMN total_floors SET NOT NULL;
ALTER TABLE parking_slots ALTER COLUMN opening_time SET NOT NULL;
ALTER TABLE parking_slots ALTER COLUMN closing_time SET NOT NULL;

ALTER TABLE parking_slots ADD CONSTRAINT chk_parking_lots_total_spots 
    CHECK (total_spots > 0);

ALTER TABLE parking_slots ADD CONSTRAINT chk_parking_lots_total_floors 
    CHECK (total_floors > 0);

ALTER TABLE parking_slots ADD CONSTRAINT chk_parking_lots_time 
    CHECK (opening_time < closing_time);


ALTER TABLE parking_sessions ALTER COLUMN vehicle_id SET NOT NULL;
ALTER TABLE parking_sessions ALTER COLUMN spot_id SET NOT NULL;
ALTER TABLE parking_sessions ALTER COLUMN driver_id SET NOT NULL;
ALTER TABLE parking_sessions ALTER COLUMN entry_time SET NOT NULL;

ALTER TABLE parking_sessions ADD CONSTRAINT chk_parking_sessions_time 
    CHECK (exit_time IS NULL OR exit_time > entry_time);

ALTER TABLE parking_sessions ADD CONSTRAINT fk_session_vehicle 
    FOREIGN KEY (vehicle_id) 
    REFERENCES vehicles(vehicle_id)
    ON DELETE CASCADE;

ALTER TABLE parking_sessions ADD CONSTRAINT fk_session_slot
    FOREIGN KEY (slot_id)
    REFERENCES parking_slots(slot_id)
    ON DELETE CASCADE;

ALTER TABLE parking_sessions ADD CONSTRAINT fk_session_spot 
    FOREIGN KEY (spot_id) 
    REFERENCES parking_spots(spot_id) 
    ON DELETE CASCADE;

ALTER TABLE parking_sessions ADD CONSTRAINT fk_session_driver 
    FOREIGN KEY (driver_id) 
    REFERENCES drivers(driver_id) 
    ON DELETE CASCADE;