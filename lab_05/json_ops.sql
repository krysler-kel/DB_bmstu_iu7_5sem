-- ->  извлекает JSON-объект с кавычками
-- ->> извлекает текст без кавычек


-- 1. Извлечь JSON фрагмент из JSON документа
SELECT 
    jsonb_build_object(
        'brand', brand,
        'specs', car_info
    ) AS fragment
FROM vehicles
WHERE car_info ? 'engine'
LIMIT 3;


-- 2. Извлечь значения конкретных узлов или атрибутов JSON документа
SELECT 
    brand,
    license_plate,
    car_info->>'engine' AS engine,
    car_info->>'horsepower' AS hp,
    (car_info->>'horsepower')::int AS hp_int,
    car_info->>'fuel' AS fuel
FROM vehicles
WHERE car_info ?& array['engine', 'horsepower', 'fuel']
LIMIT 10;


-- 3. Выполнить проверку существования узла или атрибута
SELECT brand, license_plat,
	car_info->>'vin' as vin
FROM vehicles
WHERE car_info ? 'vin';

SELECT brand, COUNT(*) as quantity
FROM vehicles 
WHERE car_info->>'drive' = 'AWD'
GROUP BY brand;

-- ?| - есть ли любой из ключей
SELECT brand, car_info FROM vehicles 
WHERE car_info ?| array['vin', 'engine', 'horsepower'];

-- ?& - есть ли все ключи
SELECT brand, car_info FROM vehicles 
WHERE car_info ?& array['vin', 'engine', 'horsepower'];


-- 4. Изменить JSON документ

-- jsonb_set(target, path, new_value) — заменить/добавить значение:
UPDATE vehicles
SET car_info = jsonb_set(car_info, '{color_code}', '"#000000"')
WHERE brand = 'BMW' AND NOT car_info ? 'color_code';

-- Обновить лс
UPDATE vehicles
SET car_info = jsonb_set(car_info, '{horsepower}', '200')
WHERE brand = 'Volvo' AND license_plate = 'Т450ХТ070';

-- Добавить/перезаписать ключи
UPDATE vehicles
SET car_info = car_info || '{"country": "Germany"}'::jsonb
WHERE brand IN ('BMW', 'Mercedes-Benz', 'Audi');

-- Удалить ключ
UPDATE vehicles
SET car_info = car_info - 'color_code'
WHERE brand = 'BMW';


-- 5. Разделить JSON документ на несколько строк по узлам

-- ключ-значение  
SELECT v.brand,
    v.license_plate,
    kv.key AS key,
    kv.value AS value
FROM vehicles v,
     jsonb_each_text(v.car_info) AS kv
WHERE v.brand = 'BMW' AND kv.key <> 'seats'
LIMIT 10;


SELECT kv.key, kv.value
from jsonb_each_text(jsonb_build_object(
    'brand', 'Volvo',
    'volvo_count', (SELECT COUNT(*) FROM vehicles WHERE brand = 'Volvo'),
    'total_count', (SELECT COUNT(*) FROM vehicles),
    'percentage', ROUND(
        (SELECT COUNT(*) FROM vehicles WHERE brand = 'Volvo')::numeric 
        * 100.0 / 
        NULLIF((SELECT COUNT(*) FROM vehicles), 0), 
        2) 
     ) 
) as kv;




-- 1
SELECT brand,
       COUNT(*) as cars,
       ROUND(AVG((car_info->>'horsepower')::INT), 2) as avg_hp,
       ROUND(AVG((car_info->>'seats')::INT), 0) as avg_seats
FROM vehicles
WHERE car_info ?& array['horsepower', 'seats']
GROUP BY brand
ORDER BY avg_hp DESC;

select car_info->>'fuel' as fuel , count(*) as cnt,
				ROUND(AVG((car_info->>'horsepower')::INT), 2) as avg_hp,
				ROUND(AVG((car_info->>'seats')::INT), 0) as avg_seats
from vehicles
where car_info ?& array['fuel', 'horsepower', 'seats']
group by car_info->>'fuel'
order by cnt desc;

-- 2 добавить всем вольво страну и рейтинг безопасности
UPDATE vehicles
SET car_info = car_info || '{"country": "Sweden"}'::JSONB || '{"safety_rate": "5"}'::JSONB
WHERE brand = 'Volvo';

SELECT brand, car_info->>'country' as country, (car_info->>'safety_rate')::INT as safe_rate
FROM vehicles
WHERE brand = 'Volvo' and car_info ?& array['country', 'safety_rate']
ORDER BY safe_rate DESC

-- 3 
SELECT v.brand, v.license_plate, kv.key, kv.value
FROM vehicles v, jsonb_each_text(v.car_info) as kv
WHERE car_info ? 'vin' AND NOT car_info ? 'electric_range' AND kv.key <> 'vin'
LIMIT 10;

-- 4 проверка корректности вин номера
CREATE OR REPLACE FUNCTION check_vin(vid int)
RETURNS JSONB
AS $$
    import json
    
    # список словарей
    rows = plpy.execute("SELECT car_info->>'vin' as vin FROM vehicles WHERE vehicle_id = %d AND car_info ? 'vin'" % vid)

    if not rows:
        return json.dumps({'vehicle_id' : vid, 'vin': None, 'valid': False, 'msg': 'VIN not found'})

    vin = rows[0]['vin']

    if not vin:
        return json.dumps({'vehicle_id' : vid, 'vin': None, 'valid': False, 'msg': 'VIN is NULL'})

    if len(vin) != 17:
        return json.dumps({'vehicle_id' : vid, 'vin': vin, 'valid': False, 'msg': 'length vin is not 17'})

    if "I" in vin or "O" in vin or "Q" in vin:
        return json.dumps({'vehicle_id' : vid, 'vin': vin, 'valid': False, 'msg': 'invalid char in vin'})

    return json.dumps({'vehicle_id' : vid, 'vin': vin, 'valid': True, 'msg': 'OK'})
    
$$ LANGUAGE plpython3u;
CREATE OR REPLACE FUNCTION get_vehicle_drivers(vid int)
RETURNS JSONB
AS $$
    import json
    
    rows = plpy.execute("""
        SELECT DISTINCT d.driver_id, d.fio, d.phone, d.email
        FROM parking_sessions ps
        JOIN drivers d ON ps.driver_id = d.driver_id
        WHERE ps.vehicle_id = %d
        ORDER BY d.driver_id
    """ % vid)
    
    drivers = []
    for r in rows:
        drivers.append({
            "driver_id": r["driver_id"],

check_vin(13);



CREATE OR REPLACE FUNCTION find_drivers(vid int)
RETURNS JSONB
AS $$
    import json

    rows = plpy.execute("""
        SELECT d.driver_id, d.fio
        FROM parking_sessions ps
        JOIN drivers d ON ps.driver_id = d.driver_id
        WHERE ps.vehicle_id = %d
        ORDER BY d.driver_id
    """ % vid)

    drivers = []
    for r in rows:
        drivers.append(
            {"driver_id": r["driver_id"],
             "fio": r["fio"]})

    return json.dumps(
        {"vehicle_id": vid,
         "drivers_count": len(drivers),
         "drivers": drivers})

$$ LANGUAGE plpython3u;