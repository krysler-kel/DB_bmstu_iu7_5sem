-- chcp 65001   -- переключение консоли на utf-8 
-- set PGCLIENTENCODING=UTF8   -- psql в utf-8

-- копирование в json файл
-- psql -U postgres -d postgres
\copy (SELECT json_agg(row_to_json(t)) FROM (SELECT * FROM drivers) AS t) TO 'C:/users/hozyain/db_labs/lab_05/drivers.json' WITH (FORMAT text, ENCODING 'UTF8')
