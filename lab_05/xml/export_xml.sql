-- SELECT 
--     xmlelement(name drivers,
--         xmlagg(
--             xmlelement(name driver,
--                 xmlelement(name id, driver_id),
--                 xmlelement(name fio, fio),
--                 xmlelement(name vu, number_vu),
--                 xmlelement(name phone, phone),
--                 xmlelement(name email, email)
--             )
--         )
--     ) AS xml_data
-- FROM drivers;

-- chcp 65001
-- set PGCLIENTENCODING=UTF8
\copy (SELECT xmlelement(name drivers, xmlagg(xmlelement(name driver, xmlelement(name id, driver_id), xmlelement(name fio, fio), xmlelement(name vu, number_vu), xmlelement(name phone, phone), xmlelement(name email, email)))) FROM drivers) TO 'C:/Users/hozyain/db_labs/lab_05/xml/drivers.xml' WITH (FORMAT text, ENCODING 'UTF8')`
