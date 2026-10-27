-- SQL CLR - функции, написанные на языке программирования Python, которые могут быть использованы в PostgreSQL для выполнения пользовательских операций.
-- 1. Определяемая пользователем скалярная функция CLR
CREATE EXTENSION IF NOT EXISTS plpython3u;

-- классификация уровня водителей по числу сессий
CREATE OR REPLACE FUNCTION driver_level(sessions_count INTEGER)
RETURNS text AS $$
    if sessions_count is None:
        return 'неизвестно'
    if sessions_count == 0:
        return 'неактивный'
    if sessions_count <= 3:
        return 'новый'
    if sessions_count <= 10:
        return 'активный'
    return 'постоянный'
$$ LANGUAGE plpython3u IMMUTABLE;


SELECT
    d.fio,
    COUNT(ps.ps_id) AS sessions,
    driver_level(COUNT(ps.ps_id)::INTEGER) AS level
FROM drivers d
LEFT JOIN parking_sessions ps ON d.driver_id = ps.driver_id
GROUP BY d.driver_id, d.fio
ORDER BY sessions DESC;


-- 2. Пользовательская агрегатная функция CLR
-- считает кол-во уникальных машин марки v_brand в базе
CREATE OR REPLACE FUNCTION brandCount(v_brand varchar)
RETURNS INTEGER AS $$ 
	vehicles = plpy.execute("select * from vehicle")
	cnt = 0
	for elem in vehicles:
		if elem["brand"] == v_brand:
			cnt += 1	
	return cnt
$$ LANGUAGE plpython3u IMMUTABLE;
 

SELECT DISTINCT brand, brandCount(brand) AS cnt
FROM vehicles;

-- 3. Определяемая пользователем табличная функция CLR
-- кол-во сессий и уникальных машин для определенного водителя

CREATE OR REPLACE FUNCTION stat_driver(did int)
RETURNS TABLE (driver_id int, driver text, phone text, total_sessions integer, cars_used integer) AS $$
    drivers = plpy.execute("""
        SELECT 
            drivers.driver_id AS did,
            drivers.fio AS fio,
            drivers.phone,
            COUNT(ps.ps_id) AS total_sessions,
            COUNT(DISTINCT ps.vehicle_id) AS cars_used
        FROM drivers
        JOIN parking_sessions ps ON drivers.driver_id = ps.driver_id
        WHERE drivers.driver_id = %s
        GROUP BY drivers.driver_id, drivers.fio, drivers.phone
    """ % did)
    
    res = []
    for elem in drivers:
        res.append((
            elem["did"],
            elem["fio"],
            elem["phone"],
            elem["total_sessions"],
            elem["cars_used"]
        ))
    return res
$$ LANGUAGE plpython3u;

select * from stat_driver(1);


-- 4. Хранимая процедура CLR
-- процедура изменения статуса парковочного места на "свободно" по его id
CREATE OR REPLACE PROCEDURE unchaine_spot(sid int)
AS $$
	plpy.execute("""
        update parking_spots
        set status = 'свободно'
        where spot_id = %s
        """ %sid)
$$ LANGUAGE plpython3u;

CALL unchaine_spot(14);

SELECT *
FROM parking_spots 
WHERE spot_id = 14;


-- def

CREATE OR REPLACE PROCEDURE add_driver(cnt int)
AS $$
    from faker import Faker
    import random

    fake = Faker('ru_RU')
    for i in range(0, cnt):
        driver = {
            'fio': fake.name_male(),
            'number_vu': f"{random.randint(10, 99)}{random.randint(100, 999)}{random.randint(100000, 999999)}",
            'phone': fake.phone_number(),
            'email': fake.email()
        }
        plpy.execute(
        "INSERT INTO drivers(fio, number_vu, phone, email) "
        "VALUES(%s, %s, %s, %s)" % (
            plpy.quote_literal(driver_id),
            plpy.quote_literal(fio),
            plpy.quote_literal(number_vu),
            plpy.quote_literal(phone),
            plpy.quote_literal(email)
            )
        )
$$ LANGUAGE plpython3u;

CALL add_driver(10);

-- 5. Триггер CLR

CREATE TABLE IF NOT EXISTS drivers_log (
    log_id SERIAL PRIMARY KEY,
    driver_id INT NOT NULL,
    fio VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    number_vu VARCHAR(20) NOT NULL,
    email VARCHAR(100),
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE OR REPLACE FUNCTION log_drivers_insert()
RETURNS TRIGGER AS $$
    new_row = TD["new"]  -- trigger data содержит информацию о новой строке, вставляемой в таблицу drivers
    
    plpy.execute(
        "INSERT INTO drivers_log (driver_id, fio, phone, number_vu, email, created_at) "
        "VALUES (%s, %s, %s, %s, %s, NOW())" % (
            new_row["driver_id"],
            plpy.quote_literal(new_row["fio"]),  -- оборот в кавычки 
            plpy.quote_literal(new_row["phone"]),
            plpy.quote_literal(new_row["number_vu"]),
            plpy.quote_literal(new_row["email"])
        )
    )
    
    plpy.notice("Driver inserted: %s" % new_row["driver_id"])
    return "OK"
$$ LANGUAGE plpython3u;

CREATE OR REPLACE TRIGGER after_drivers_insert
AFTER INSERT ON drivers
FOR EACH ROW
EXECUTE FUNCTION log_drivers_insert();

INSERT INTO drivers (driver_id, fio, number_vu, phone, email)
VALUES (1007, 'Криштиану Рональдо', '777777888', '+7(977)-777-77-00', 'ronaldo@bmstu.ru');

-- 6. Определяемый пользователем тип данных CLR
-- тип - соответствие: водитель - машина
create type drivehicle as
(
	driver_fio varchar,
	vehicle_brand varchar
);

CREATE OR REPLACE FUNCTION get_driver_brand_info(did int)
RETURNS drivehicle AS $$
    dt = plpy.execute("""
        SELECT d.fio, v.brand
        FROM drivers d
        JOIN parking_sessions ps ON d.driver_id = ps.driver_id
        JOIN vehicles v ON ps.vehicle_id = v.vehicle_id
        WHERE d.driver_id = %s
    """ % did)

    if len(dt) == 0:
        return None
    
    return (dt[0]["fio"], dt[0]["brand"])
$$ LANGUAGE plpython3u;

select *
from get_driver_brand_info(14);

