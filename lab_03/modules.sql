-- 1 Скалярная функция
-- среднее кол-во мест на парковке
CREATE OR REPLACE FUNCTION avg_total_spots()
RETURNS NUMERIC
LANGUAGE plpgsql
AS $$
DECLARE
    avg_spots NUMERIC;
BEGIN
    SELECT ROUND(AVG(total_spots), 2)
    INTO avg_spots
    FROM parking_slots
    WHERE total_spots IS NOT NULL;
    
    RETURN COALESCE(avg_spots, 0);
END;
$$;

SELECT avg_total_spots();

-- 2 Подставляемая табличная функция
-- выбрать первых n водителей по активности

DROP FUNCTION get_top_drivers(int4);

CREATE OR REPLACE FUNCTION get_top_drivers(p_limit integer DEFAULT 10)
RETURNS TABLE(driver_id integer, fio varchar, phone varchar, total_sessions bigint, unique_cars bigint, last_visit timestamp without time zone)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT 
        d.driver_id,
        d.fio,
        d.phone,
        COUNT(ps.ps_id),
        COUNT(DISTINCT ps.vehicle_id),
        MAX(ps.entry_time)
    FROM drivers d
    LEFT JOIN parking_sessions ps ON d.driver_id = ps.driver_id
    GROUP BY d.driver_id, d.fio, d.phone
    ORDER BY COUNT(ps.ps_id) DESC
    LIMIT p_limit;
END;
$$;

select * from get_top_drivers(5);

-- 3 Многооператорная табличная функция
-- сводка по водителю

-- DROP FUNCTION get_driver_summary(int4);

CREATE OR REPLACE FUNCTION get_driver_summary(p_driver_id integer)
RETURNS TABLE(category varchar, metric varchar, value numeric)
LANGUAGE plpgsql
AS $$
DECLARE
    v_sessions INTEGER;
    v_avg NUMERIC;
BEGIN
    SELECT COUNT(*), COALESCE(ROUND(AVG(EXTRACT(EPOCH FROM (exit_time - entry_time))/60), 1), 0)
    INTO v_sessions, v_avg
    FROM parking_sessions
    WHERE driver_id = p_driver_id AND exit_time IS NOT NULL;

    RETURN QUERY
    SELECT 'Общее'::VARCHAR, 'Сессий'::VARCHAR, v_sessions::NUMERIC
    UNION ALL
    SELECT 'Общее', 'Среднее время (мин)', v_avg;

    RETURN QUERY
    SELECT 'По маркам'::VARCHAR, v.brand::VARCHAR, COUNT(*)::NUMERIC
    FROM parking_sessions ps
    JOIN vehicles v ON ps.vehicle_id = v.vehicle_id
    WHERE ps.driver_id = p_driver_id
    GROUP BY v.brand
    ORDER BY COUNT(*) DESC;
END;
$$;

SELECT * FROM get_driver_summary(8);


-- 4 Рекурсивная функция или функция с рекурсивным ОТВ
-- количество зон на парковке
CREATE OR REPLACE FUNCTION cnt_zones_on_parking(parking_id int)
RETURNS INT
LANGUAGE plpgsql
AS $$
DECLARE
    v_count INT := 0;
    v_child INT;
    v_type text;
BEGIN
    FOR v_child, v_type IN
        SELECT id, node_type
        FROM park_hierarchy
        WHERE parent_id = parking_id
    LOOP
        IF v_type = 'zone' THEN
            v_count := v_count + 1;
        END IF;

        v_count := v_count + cnt_zones_on_parking(v_child);
    END LOOP;

    RETURN v_count;
END;
$$;

select cnt_zones_on_parking(1);


-- 5 Хранимая процедура без параметров или с параметрами
-- DROP PROCEDURE set_spot_occupied(int4);

CREATE OR REPLACE PROCEDURE set_spot_occupied(ps_id integer)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE parking_spots ps
    SET status = 'занято'
    WHERE spot_id = ps_id;
END;
$$
;

call set_spot_occupied(12);

-- 6 Рекурсивная хранимая процедура или хранимая процедура с рекурсивным ОТВ
-- обновляет дату создания всем местам указанной парковки
CREATE OR REPLACE PROCEDURE upd_spots_created_at(parking_id int)
LANGUAGE plpgsql
AS $$
DECLARE
    v_child int;
BEGIN
    UPDATE park_hierarchy
    SET created_at = NOW()
    WHERE parent_id = parking_id
      AND node_type = 'spot';

    FOR v_child IN
        SELECT id
        FROM park_hierarchy
        WHERE parent_id = parking_id
    LOOP
        CALL upd_spots_created_at(v_child);
    END LOOP;
END;
$$;

CALL upd_spots_created_at(1);

-- 7 Хранимая процедура с курсором
-- Среднее время парковки за август. 
DROP PROCEDURE IF EXISTS avg_session_duration();

CREATE OR REPLACE PROCEDURE avg_session_duration()
LANGUAGE plpgsql
AS $$
DECLARE
    session_cursor CURSOR FOR 
        SELECT ps_id, EXTRACT(EPOCH FROM (exit_time - entry_time))/60 AS minutes
        FROM parking_sessions
        WHERE exit_time IS NOT NULL
          AND entry_time BETWEEN '2026-08-01' AND '2026-08-31';
    
    v_id INTEGER;
    v_minutes NUMERIC;
    v_sum NUMERIC := 0;
    v_count INTEGER := 0;
    v_avg NUMERIC;
BEGIN
    OPEN session_cursor;
    
    LOOP
        FETCH session_cursor INTO v_id, v_minutes;
        EXIT WHEN NOT FOUND;
        
        v_sum := v_sum + v_minutes;
        v_count := v_count + 1;
    END LOOP;
    
    CLOSE session_cursor;
    
    IF v_count = 0 THEN
        RAISE NOTICE 'Нет завершённых сессий за август 2026';
        RETURN;
    END IF;
    
    v_avg := v_sum / v_count;
    RAISE NOTICE 'Среднее время парковки за август 2026: % мин. (всего сессий: %)', 
                 ROUND(v_avg, 2), v_count;
END;
$$;

CALL avg_session_duration();

-- 8 Хранимая процедура доступа к метаданным
-- кол-во атрибутов в таблице
CREATE OR REPLACE PROCEDURE get_table_columns(p_table_name text)
LANGUAGE plpgsql
AS $$
DECLARE
    columns int;
BEGIN
    SELECT COUNT(*)
    INTO columns
    FROM information_schema.columns
    WHERE table_name = p_table_name;

    RAISE NOTICE 'Кол-во столбцов в таблице %: %', p_table_name, columns;
END;
$$;

CALL get_table_columns('drivers');


-- 9 • Триггер AFTER
CREATE TABLE IF NOT EXISTS park_sessions_log (
    log_id SERIAL PRIMARY KEY,
    ps_id INT NOT NULL,
    driver_id INT NOT NULL,
    vehicle_id INT NOT NULL,
    spot_id INT NOT NULL,
    entry_time TIMESTAMP NOT NULL,
    exit_time TIMESTAMP,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE OR REPLACE FUNCTION log_park_sessions_insert()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO park_sessions_log (ps_id, driver_id, vehicle_id, spot_id, entry_time, exit_time, created_at)
    VALUES (NEW.ps_id, NEW.driver_id, NEW.vehicle_id, NEW.spot_id, NEW.entry_time, NEW.exit_time, NOW());
    RETURN NEW;
END;
$$;

CREATE TRIGGER after_park_sessions_insert
AFTER INSERT ON parking_sessions
FOR EACH ROW
EXECUTE FUNCTION log_park_sessions_insert();

INSERT INTO parking_sessions (driver_id, vehicle_id, spot_id, entry_time, exit_time)
VALUES (121, 42, 25, '2026-08-15 10:00:00', NULL);

-- 10 • Триггер INSTEAD OF
CREATE VIEW drivers_view AS
SELECT d.driver_id, d.fio, d.number_vu, d.phone, d.email, v.vehicle_id, v.brand, v.color, v.license_plate, v.category
FROM parking_sessions ps
JOIN drivers d ON ps.driver_id = d.driver_id
JOIN vehicles v ON ps.vehicle_id = v.vehicle_id; 

CREATE OR REPLACE FUNCTION ins_drivers_insert()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO drivers (fio, number_vu, phone, email)
    VALUES (NEW.fio, NEW.number_vu, NEW.phone, NEW.email);

    INSERT INTO vehicles (brand, color, license_plate, category)
    VALUES (NEW.brand, NEW.color, NEW.license_plate, NEW.category);
    RETURN NEW;
END;
$$;

CREATE TRIGGER instead_of_trg_ins_drivers_view
INSTEAD OF INSERT ON drivers_view
FOR EACH ROW
EXECUTE FUNCTION ins_drivers_insert();

INSERT INTO drivers_view (fio, number_vu, phone, email, brand, color, license_plate, category)
VALUES ('Иванов Петр Петрович', '123-45-67', '8-800-555-35-35', 'ivanovpp@email.com', 'Toyota', 'blue', 'А777МР777', 'VIP');



CREATE OR REPLACE FUNCTION find_sessions_after_close()
RETURNS TABLE(ps_id integer, driver_id integer, entry_time timestamp without time zone, exit_time timestamp without time zone, open_time time without time zone, close_time time without time zone)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT
        ps.ps_id, ps.driver_id,
        ps.entry_time, ps.exit_time,
        pl.opening_time, pl.closing_time
    FROM parking_sessions ps
    JOIN parking_slots pl ON pl.slot_id = ps.slot_id
    WHERE ps.exit_time IS NOT NULL
      AND (ps.exit_time::time > pl.closing_time
         OR ps.exit_time::time < pl.opening_time
      );
END;
$$
;