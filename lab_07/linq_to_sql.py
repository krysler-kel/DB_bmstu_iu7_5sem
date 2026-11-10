from db import DBManager
from printing import print_title, print_result
from py_linq_sql import SQLEnumerable


# Поиск водителя по id
def query_1(db: DBManager) -> list:
    try:
        did = int(input("Введите id водителя: "))
    except ValueError:
        print("Введите число")
        return []

    result = (
        SQLEnumerable(db.conn, "drivers")
        .where(lambda d: d.driver_id == did)
        .select(lambda d: {
            "driver_id": d.driver_id,
            "fio": d.fio,
            "phone": d.phone,
        })
        .take(5)
        .execute()
    )
    return result


# Водитель + сессия
def query_2(db: DBManager) -> list:
    sessions = SQLEnumerable(db.conn, "parking_sessions")

    return (
        SQLEnumerable(db.conn, "drivers")
        .join(
            sessions,
            outer_key=lambda d: d.driver_id,
            inner_key=lambda ps: ps.driver_id,
            result_function=lambda ps, d: (
                d.fio,
                ps.vehicle_id,
                ps.entry_time,
            ),
        )
        .execute()
    )


# 3. добавить водителя
def query_3(db: DBManager) -> int:
    try:
        driver_id = int(input("Введите уникальный driver_id: "))
    except ValueError:
        print("Введите число")
        return 0

    fio = input("ФИО: ")
    number_vu = input("Номер ВУ: ")
    phone = input("Телефон: ")
    email = input("Email: ")

    inserted = (
        SQLEnumerable(db.conn, "drivers")
        .simple_insert(
            driver_id=driver_id,
            fio=fio,
            number_vu=number_vu,
            phone=phone,
            email=email,
        )
        .execute()
    )
    db.conn.commit()
    return inserted


# 4. изменить телефон водителя
def query_4(db: DBManager) -> int:
    try:
        driver_id = int(input("Введите driver_id: "))
    except ValueError:
        print("Введите число")
        return 0

    new_phone = input("Новый телефон: ")

    updated = (
        SQLEnumerable(db.conn, "drivers")
        .where(lambda d: d.driver_id == driver_id)
        .update(lambda d: d.phone == new_phone)
        .execute()
    )
    db.conn.commit()

    checked = (
        SQLEnumerable(db.conn, "drivers")
        .where(lambda d: d.driver_id == driver_id)
        .select(
            lambda d: {
            "driver_id": d.driver_id,
            "fio": d.fio,
            "phone": d.phone,
        })
        .execute()
    )

    return checked

# удалить водителя
def query_5(db: DBManager) -> int:
    try:
        driver_id = int(input("Введите driver_id для удаления: "))
    except ValueError:
        print("Введите число")
        return 0

    deleted = (
        SQLEnumerable(db.conn, "drivers")
        .delete()
        .where(lambda d: d.driver_id == driver_id)
        .execute()
    )
    db.conn.commit()
    return deleted


# Вызов хранимой процедуры
def query_6(db: DBManager) -> None:
    try:
        spot_id = int(input("Введите id парковочного места: "))
    except ValueError:
        print("Введите число")
        return

    with db.conn.cursor() as cur:
        cur.execute("CALL set_spot_occupied(%s)", (spot_id,))
    db.conn.commit()
    print("Хранимая процедура выполнена.")


MENU = (
    "\nLINQ to SQL:\n"
    "1. Однотабличный запрос: поиск водителя по id\n"
    "2. Многотабличный запрос: водитель и парковочная сессия\n"
    "3. Добавление водителя\n"
    "4. Изменение телефона водителя\n"
    "5. Удаление водителя\n"
    "6. Вызов хранимой процедуры\n"
    "0. Возврат в главное меню"
)

HANDLERS = {
    1: query_1,
    2: query_2,
    3: query_3,
    4: query_4,
    5: query_5,
    6: query_6,
}


def linq_to_sql_handler(db: DBManager):
    while True:
        print(MENU)
        try:
            choice = int(input("Выберите опцию: "))
        except ValueError:
            print("Введите число")
            continue

        if choice == 0:
            print("Возврат в главное меню.")
            break

        handler = HANDLERS.get(choice)
        if handler is None:
            print("Некорректный выбор.")
            continue

        try:
            result = handler(db)
            if result is None:
                continue
            if isinstance(result, int):
                print_result([{"изменено/добавлено": result}])
            else:
                print_result(result, 5)
        except Exception as exc:
            db.conn.rollback()
            print(f"Ошибка выполнения операции: {exc}")

