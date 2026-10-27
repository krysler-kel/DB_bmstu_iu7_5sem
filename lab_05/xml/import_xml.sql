DROP TABLE IF EXISTS xml_import CASCADE;
CREATE TEMP TABLE xml_import (data XML);

\copy xml_import(data) FROM 'C:/Users/hozyain/db_labs/lab_05/xml/drivers.xml' WITH (ENCODING 'UTF8')

INSERT INTO drivers_restored_x (driver_id, fio, number_vu, phone, email)
SELECT 
    driver_id, fio, vu, phone, email
FROM xml_import,
     XMLTABLE(
        '/drivers/driver'
        PASSING data
        COLUMNS
            driver_id INTEGER PATH 'id',
            fio TEXT PATH 'fio',
            vu TEXT PATH 'vu',
            phone TEXT PATH 'phone',
            email TEXT PATH 'email'
     );
