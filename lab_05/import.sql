DROP TABLE IF EXISTS drivers_restored CASCADE;
CREATE TABLE drivers_restored (
    driver_id SERIAL PRIMARY KEY,
    fio VARCHAR(100),
    number_vu VARCHAR(20),
    phone VARCHAR(20),
    email VARCHAR(100)
);

DROP TABLE IF EXISTS json_import CASCADE;
CREATE TEMP TABLE json_import (data JSONB);

\copy json_import(data) FROM 'C:/users/hozyain/db_labs/lab_05/drivers.json' WITH (ENCODING 'UTF8')

INSERT INTO drivers_restored (driver_id, fio, number_vu, phone, email)
SELECT 
    (elem->>'driver_id')::INTEGER,
    elem->>'fio',
    elem->>'number_vu',
    elem->>'phone',
    elem->>'email'
FROM json_import,
     jsonb_array_elements(data) AS elem;

-- check
SELECT * FROM drivers EXCEPT SELECT * FROM drivers_restored;
