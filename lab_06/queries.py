# 1. Скалярный запрос
# Общее количество водителей, машин, сессий
QUERY_SCALAR = """
SELECT 
    (SELECT COUNT(*) FROM drivers) AS total_drivers,
    (SELECT COUNT(*) FROM vehicles) AS total_vehicles,
    (SELECT COUNT(*) FROM parking_sessions) AS total_sessions;
"""

# 2. Запрос с несколькими JOIN
# Водитель, марка машины, номер места
QUERY_JOINS = """
SELECT 
    d.fio AS driver,
    v.brand AS car_brand,
    ps2.number AS spot_number,
    ps.entry_time AS entry_time,
    ps.exit_time AS exit_time
FROM parking_sessions ps
JOIN drivers d ON ps.driver_id  = d.driver_id
JOIN vehicles v ON ps.vehicle_id = v.vehicle_id
JOIN parking_spots ps2 ON ps.spot_id = ps2.spot_id
ORDER BY ps.entry_time DESC
LIMIT 10;
"""

# 3. запрос с CTE и оконными функциями
# Рейтинг марок машин по количеству сессий парковки с долей от общего числа (в %)
QUERY_CTE_WINDOW = """
WITH brand_stats AS (
    SELECT 
        v.brand,
        COUNT(*) AS sessions_count
    FROM parking_sessions ps
    JOIN vehicles v ON ps.vehicle_id = v.vehicle_id
    GROUP BY v.brand
),
total AS (
    SELECT SUM(sessions_count) AS total_sessions FROM brand_stats
)
SELECT 
    brand,
    sessions_count,
    RANK() OVER (ORDER BY sessions_count DESC)              AS rank,
    ROUND(sessions_count::numeric * 100.0 / total.total_sessions, 2) AS share_pct,
    SUM(sessions_count) OVER ()                              AS total_all
FROM brand_stats, total
ORDER BY rank
LIMIT 10;
"""

# 4. Запрос к метаданным
# Все таблицы в схеме public и число столбцов в каждой
QUERY_METADATA = """
SELECT public.get_table_columns('drivers'::text) AS columns_count;
"""


# 5. Вызов скалярной функции
# среднее кол-во мест на парковке
QUERY_FUNCTION = """
SELECT avg_total_spots();
"""

# 6. Вызвать многооператорную или табличную функцию;
QUERY_MULTI_OPS_FUNCTION = """
SELECT * FROM get_driver_summary(%s);
"""

# 7. Вызвать хранимую процедуру
QUERY_PROCEDURE = """
call set_spot_occupied(%s);
"""

# 8. Вызвать системную функцию или процедуру;
QUERY_SYSTEM_FUNCTION = """
SELECT 
    current_database() AS db_name,
    pg_size_pretty(pg_database_size(current_database())) AS db_size;
"""

# 9. Создать таблицу в базе данных, соответствующую тематике БД;
QUERY_CREATE_TABLE = """
CREATE TABLE IF NOT EXISTS penalties (
    p_id SERIAL PRIMARY KEY,
    driver_id INT REFERENCES drivers(driver_id),
    vehicle_id INT REFERENCES vehicles(vehicle_id),
    amount NUMERIC(10, 2) NOT NULL,
    reason VARCHAR(255),
    issued_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
"""

# 10. Выполнить вставку данных в созданную таблицу с использованием инструкции INSERT или COPY.
QUERY_INSERT_DATA = """
INSERT INTO penalties (driver_id, vehicle_id, amount, reason)
SELECT 
    d.driver_id,
    v.vehicle_id,
    ROUND((500 + random() * 5000)::numeric, 2) AS amount,
    CASE (random() * 3)::int
        WHEN 0 THEN 'Превышение времени парковки'
        WHEN 1 THEN 'Парковка в неположенном месте'
        ELSE 'Неоплаченная парковка'
    END AS reason
FROM drivers d
JOIN vehicles v ON v.vehicle_id = d.driver_id
ORDER BY random()
LIMIT 10;
"""
