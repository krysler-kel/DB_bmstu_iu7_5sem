\copy drivers (driver_id, fio, number_vu, phone, email) FROM 'C:\Users\hozyain\db_labs\lab_01\data\drivers.csv' DELIMITER ';' CSV HEADER ENCODING 'UTF8' NULL '';

\copy vehicles (vehicle_id, brand, color, license_plate, category) FROM 'C:\Users\hozyain\db_labs\lab_01\data\vehicles.csv' DELIMITER ';' CSV HEADER ENCODING 'UTF8' NULL '';

\copy parking_spots (spot_id, number, floor, status, category) FROM 'C:\Users\hozyain\db_labs\lab_01\data\parking_spots.csv' DELIMITER ';' CSV HEADER ENCODING 'UTF8' NULL '';

\copy parking_slots (slot_id, address, total_spots, total_floors, opening_time, closing_time) FROM 'C:\Users\hozyain\db_labs\lab_01\data\parking_slots.csv' DELIMITER ';' CSV HEADER ENCODING 'UTF8' NULL '';

\copy parking_sessions (ps_id, vehicle_id, slot_id, spot_id, driver_id, entry_time, exit_time) FROM 'C:\Users\hozyain\db_labs\lab_01\data\parking_sessions.csv' DELIMITER ';' CSV HEADER ENCODING 'UTF8' NULL '';