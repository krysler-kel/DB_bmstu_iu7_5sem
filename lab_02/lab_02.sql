-- 1. Инструкция SELECT, использующая предикат сравнения.
SELECT ps.vehicle_id, vehicles.brand
FROM parking_sessions ps
JOIN vehicles ON ps.vehicle_id = vehicles.vehicle_id
WHERE vehicles.category <> 'Грузовой' AND entry_time >= '2026-08-24';


-- 2. предикат between
-- Начало сессии парковки с 19-08-2026 по 20-08-2026
SELECT drivers.fio, vehicles.brand, p_slots.address, entry_time, exit_time 
FROM parking_sessions ps
JOIN vehicles ON ps.vehicle_id = vehicles.vehicle_id
JOIN drivers ON ps.driver_id = drivers.driver_id 
JOIN parking_slots p_slots ON ps.spot_id = p_slots.slot_id
WHERE entry_time between '2026-08-19' AND '2026-08-20';


-- 3. предикат like
-- парковки Санкт-Петербурга на ул. Речной
SELECT address, opening_time, closing_time 
FROM parking_slots
WHERE address like '%Санкт-Петербург, ул. Речная%';


-- 4. предикат in с вложенным подзапросом
-- водители с машиной марки Suzuki
SELECT drivers.fio, vehicles.brand 
FROM parking_sessions ps
JOIN vehicles ON ps.vehicle_id = vehicles.vehicle_id
JOIN drivers ON ps.driver_id = drivers.driver_id 
WHERE ps.vehicle_id IN (
    SELECT v.vehicle_id
    FROM vehicles v
    WHERE v.brand LIKE 'Suzuki'
);


-- 5. предикат EXISTS с вложенным подзапросом
-- Водители, чьи парквовочные сессии не завершены
SELECT fio, phone
FROM drivers
WHERE EXISTS (SELECT driver_id
              FROM parking_sessions ps
              WHERE ps.driver_id = driver_id
              AND ps.exit_time IS NULL);


-- 6. Инструкция SELECT, использующая предикат сравнения с квантором.
-- парквовки, у которых не менее мест чем у все парковок с более чем 2 этажами
SELECT slot_id, address, total_spots
FROM parking_slots slots
WHERE total_spots >= ALL (SELECT total_spots
                          FROM parking_slots slots
                          WHERE total_floors > 2);


-- 7. Инструкция SELECT, использующая агрегатные функции в выражениях столбцов
-- все сессии, завершенные, активные. Минимальное и максимальное время начала сессии
SELECT 
    COUNT(*) AS total_sessions,
    COUNT(exit_time) AS completed_sessions,
    COUNT(*) - COUNT(exit_time) AS active_sessions,
    MIN(entry_time) AS first_entry,
    MAX(entry_time) AS last_entry
FROM parking_sessions;


-- 8. Инструкция SELECT, использующая скалярные подзапросы в выражениях столбцов
-- всего сессий у водителя и активных сессий в данный момент
SELECT drivers.fio AS driver_fio,
    (SELECT COUNT(*)
     FROM parking_sessions ps
     WHERE ps.driver_id = drivers.driver_id) AS total_sessions,
    (SELECT COUNT(*)
     FROM parking_sessions ps
     WHERE ps.driver_id = drivers.driver_id 
     AND ps.exit_time IS NOT NULL) AS active_sessions
FROM drivers
ORDER BY total_sessions DESC;


-- 9. Инструкция SELECT, использующая простое выражение CASE.
-- определение страны производителя марки автомобиля
SELECT 
    brand,
    CASE brand
        WHEN 'Toyota' THEN 'Япония'
        WHEN 'Honda' THEN 'Япония'
        WHEN 'BMW' THEN 'Германия'
        WHEN 'Mercedes-Benz' THEN 'Германия'
        WHEN 'Audi' THEN 'Германия'
        WHEN 'Lada' THEN 'Россия'
        WHEN 'UAZ' THEN 'Россия'
        WHEN 'GAZ' THEN 'Россия'
        WHEN 'Ford' THEN 'USA'
        WHEN 'Chevrolet' THEN 'USA'
        WHEN 'Kia' THEN 'Korea'
        WHEN 'Hyundai' THEN 'Korea'
        ELSE 'Другой'
    END AS country,
    COUNT(*) AS cars_count
FROM vehicles
GROUP BY brand
ORDER BY brand;


-- 10. Инструкция SELECT, использующая поисковое выражение CASE.
-- Классификация водителей по общему кол-ву сессий
SELECT 
    drivers.fio,
    COUNT(ps.ps_id) AS sessions_count,
    CASE 
        WHEN COUNT(ps.ps_id) = 0 THEN 'Неактивный'
        WHEN COUNT(ps.ps_id) BETWEEN 1 AND 2 THEN 'Новичок'
        WHEN COUNT(ps.ps_id) BETWEEN 3 AND 5 THEN 'Активный'
        WHEN COUNT(ps.ps_id) > 5 THEN 'Постоянный клиент'
    END AS driver_level
FROM drivers
LEFT JOIN parking_sessions ps ON drivers.driver_id = ps.driver_id
GROUP BY drivers.driver_id, drivers.fio
ORDER BY sessions_count DESC;


-- 11. Создание новой временной локальной таблицы из результирующего набора данных инструкции.
-- статистика сессий по маркам авто
CREATE TEMP TABLE temp_brand_stats AS
SELECT 
    v.brand,
    COUNT(ps.ps_id) AS total_sessions,
    COUNT(DISTINCT ps.driver_id) AS unique_drivers,
    ROUND(AVG(EXTRACT(EPOCH FROM (ps.exit_time - ps.entry_time))/60), 1) AS avg_minutes
FROM vehicles v
LEFT JOIN parking_sessions ps ON v.vehilce_id = ps.vehicle_id
GROUP BY v.brand
ORDER BY total_sessions DESC;

-- SELECT * FROM temp_brand_stats WHERE total_sessions > 10;

-- 12. Инструкция SELECT, использующая вложенные коррелированные
-- подзапросы в качестве производных таблиц в предложении FROM
-- для каждого водителя последняя машина, на которой он парковался.
SELECT 
    drivers.fio,
    drivers.phone,
    recent.brand,
    recent.license_plate,
    recent.entry_time
FROM drivers
LEFT JOIN LATERAL (
    SELECT 
        v.brand,
        v.license_plate,
        ps.entry_time
    FROM parking_sessions ps
    JOIN vehicles v ON ps.vehicle_id = v.vehicle_id
    WHERE ps.driver_id = drivers.driver_id
    ORDER BY ps.entry_time DESC
    LIMIT 1
) AS recent ON TRUE;


-- 13. Инструкция SELECT, использующая вложенные подзапросы с уровнем вложенности 3.
-- водители, которые парковались на самых популярных местах
SELECT drivers.fio, drivers.phone
FROM drivers
WHERE drivers.driver_id IN (
    SELECT ps.driver_id
    FROM parking_sessions ps
    WHERE ps.spot_id IN (
        SELECT ps2.spot_id
        FROM parking_sessions ps2
        GROUP BY ps2.spot_id
        ORDER BY COUNT(*) DESC
        LIMIT 5
    )
);


-- 14. Инструкция SELECT, консолидирующая данные с помощью предложения GROUP BY, но без предложения HAVING.
-- водители, всего сессий, кол-во разных машин, кол-во разных мест
SELECT drivers.fio AS driver_name,
       drivers.phone,
       COUNT(ps.ps_id) AS total_sessions,
       COUNT(DISTINCT ps.vehicle_id) AS cars_used,
       COUNT(DISTINCT ps.spot_id) AS spots_used
FROM drivers
LEFT JOIN parking_sessions ps ON drivers.driver_id = ps.driver_id
GROUP BY drivers.driver_id, drivers.fio, drivers.phone
ORDER BY total_sessions DESC;


-- 15.Инструкция SELECT, консолидирующая данные с помощью предложения GROUP BY и предложения HAVING. 
-- водители с более чем 3 сессиями
SELECT drivers.fio AS driver_name,
       drivers.phone,
       COUNT(ps.ps_id) AS total_sessions,
       COUNT(DISTINCT ps.vehicle_id) AS cars_used
FROM drivers
JOIN parking_sessions ps ON drivers.driver_id = ps.driver_id
GROUP BY drivers.driver_id, drivers.fio, drivers.phone
HAVING COUNT(ps.ps_id) > 3
ORDER BY total_sessions DESC;


-- 16. Однострочная инструкция INSERT, выполняющая вставку в таблицу одной строки значений.
INSERT INTO drivers (driver_id, fio, number_vu, phone, email)
VALUES (1001, 'Zubenko Michael Petrovich', '32232232288', '+7977-777-97-79', 'zubenkomp@mail.ru');


-- 17. Многострочная инструкция INSERT, выполняющая вставку в таблицу результирующего 
-- набора данных вложенного подзапроса.
CREATE TABLE IF NOT EXISTS active_sessions_archive (
    archive_id SERIAL PRIMARY KEY,
    session_id INTEGER,
    driver_name VARCHAR(100),
    car_brand VARCHAR(50),
    spot_number VARCHAR(10),
    entry_time TIMESTAMP,
    archived_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO active_sessions_archive 
    (session_id, driver_name, car_brand, spot_number, entry_time)
SELECT 
    ps.ps_id,
    d.fio,
    v.brand,
    sp.number,
    ps.entry_time
FROM parking_sessions ps
JOIN drivers d ON ps.driver_id = d.driver_id
JOIN vehicles v ON ps.vehicle_id = v.vehicle_id
JOIN parking_spots sp ON ps.spot_id = sp.spot_id
WHERE ps.exit_time IS NULL;


-- 18. Простая инструкция UPDATE.
UPDATE drivers
SET number_vu = '00000000001'
WHERE driver_id = 35;


-- 19. Инструкция UPDATE со скалярным подзапросом в предложении SET.
-- взять самую часто встречающуюся категорию среди нижних этажей и присвоить её месту C13.
UPDATE parking_spots
SET category = (
    SELECT category
    FROM parking_spots
    WHERE floor <= 2
    GROUP BY category
    ORDER BY COUNT(*) DESC
    LIMIT 1
)
WHERE number = 'C13';


-- 20. Простая инструкция DELETE
DELETE FROM drivers
WHERE phone is NULL;


-- 21. Инструкция DELETE с вложенным коррелированным подзапросом в предложении WHERE
-- водители без сессий
DELETE FROM drivers
WHERE NOT EXISTS (
    SELECT 1
    FROM parking_sessions ps
    WHERE ps.driver_id = drivers.driver_id
);


-- 22. Инструкция SELECT, использующая простое обобщенное табличное выражение
    WITH suzuki_sessions AS (
        SELECT ps.ps_id AS ps_id, ps.vehicle_id, v.brand AS brand, ps.entry_time, ps.exit_time 
        FROM parking_sessions ps
        JOIN vehicles v ON ps.vehicle_id = v.vehicle_id
        WHERE v.brand = 'Suzuki'
    )
    SELECT ps_id, brand, entry_time, exit_time
    FROM suzuki_sessions
    WHERE entry_time > '2026-08-25';


-- 23. Инструкция SELECT, использующая рекурсивное обобщенное табличное выражение.
CREATE TABLE IF NOT EXISTS park_hierarchy (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    node_type VARCHAR(20) NOT NULL 
        CHECK (node_type IN ('lot', 'floor', 'zone', 'spot')),
    parent_id INTEGER REFERENCES park_hierarchy(id) ON DELETE CASCADE,
    capacity INTEGER
);

SELECT * FROM park_hierarchy;

WITH RECURSIVE hierarchy_tree AS (
    SELECT id, name, node_type, parent_id, capacity, 1 AS level, LPAD('', 0) || name AS path
    FROM park_hierarchy
    WHERE parent_id IS NULL
    UNION ALL
    SELECT h.id, h.name, h.node_type, h.parent_id, h.capacity, t.level + 1, t.path || '-' || h.name
    FROM park_hierarchy h
    JOIN hierarchy_tree t ON h.parent_id = t.id
    WHERE t.level < 5
)
SELECT id, name, node_type, level, path
FROM hierarchy_tree
ORDER BY level;



-- 24. Оконные функции. Использование конструкций MIN/MAX/AVG OVER()
-- средняя, min/max продолжительность сессий по бренду авто + всего сессий
SELECT v.brand AS car_brand,
       ROUND(AVG(EXTRACT(EPOCH FROM (ps.exit_time - ps.entry_time))/60) 
          OVER (PARTITION BY v.brand), 1) AS avg_minutes_by_brand,
       ROUND(MIN(EXTRACT(EPOCH FROM (ps.exit_time - ps.entry_time))/60) 
          OVER (PARTITION BY v.brand), 1) AS min_minutes_by_brand,
  	   ROUND(MAX(EXTRACT(EPOCH FROM (ps.exit_time - ps.entry_time))/60) 
          OVER (PARTITION BY v.brand), 1) AS max_minutes_by_brand,
       COUNT(*) OVER (PARTITION BY v.brand) AS sessions_of_brand
FROM parking_sessions ps
JOIN vehicles v ON ps.vehicle_id = v.vehicle_id
WHERE ps.exit_time IS NOT NULL
ORDER BY v.brand, ps.entry_time;

-- 25. Оконные фнкции для устранения дублей

INSERT INTO parking_sessions (ps_id, vehicle_id, spot_id, driver_id, entry_time, exit_time)
SELECT 
    (SELECT MAX(ps_id) FROM parking_sessions) + ROW_NUMBER() OVER (),
    vehicle_id, spot_id, driver_id, entry_time, exit_time
FROM parking_sessions
WHERE exit_time IS NOT NULL
LIMIT 100;

SELECT 
    ps_id, vehicle_id, spot_id, driver_id, entry_time, rn
FROM (
    SELECT 
        ps_id,
        vehicle_id,
        spot_id,
        driver_id,
        entry_time,
        ROW_NUMBER() OVER (
            PARTITION BY vehicle_id, spot_id, driver_id, entry_time, exit_time
            ORDER BY id
        ) AS rn
    FROM parking_sessions
) AS numbered
WHERE rn > 1;

DELETE FROM parking_sessions
WHERE ps_id IN (
    SELECT ps_id
    FROM (
        SELECT 
            ps_id,
            ROW_NUMBER() OVER (
                PARTITION BY vehicle_id, spot_id, driver_id, entry_time, exit_time
                ORDER BY ps_id
            ) AS rn
        FROM parking_sessions
    ) AS numbered
    WHERE rn > 1
);
