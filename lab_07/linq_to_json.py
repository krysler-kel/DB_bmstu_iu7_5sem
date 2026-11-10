import json
from py_linq import Enumerable
from db import DBManager
from printing import *


JSON_PATH = 'drivers.json'

def load_json() -> list:
    with open(JSON_PATH, 'r', encoding='utf-8') as f:
        return json.load(f)


def save_json(doc: list) -> None:
    with open(JSON_PATH, 'w', encoding='utf-8') as f:
        json.dump(doc, f, ensure_ascii=False, indent=2)


def op_read(doc: list) -> None:
    filtered = (
        Enumerable(doc)
        .where(lambda d: d['fio'].startswith('И'))
        .select(lambda d: {
            "fio": d['fio'],
            "phone": d['phone']
        })
        .to_list()
    )
    print_title("Водители с фамилией на И")
    print_result(filtered, 5)

def op_update(doc: list) -> None:
    if not doc:
        print("\n2. Обновление: документ пуст, нечего менять")
        return

    new_phone = input("Введите новый номер телефона первого водителя: ")
    doc[0]['phone'] = new_phone
    save_json(doc)

    filtered = (
        Enumerable(doc)
        .where(lambda d: d['driver_id'] == 1)
        .select(lambda d: {
            "fio": d['fio'],
            "phone": d['phone']
        })
        .to_list()
    )
    print_title('Проверка обновления')
    print_result(filtered)


def op_append(doc: list) -> None:
    new_id = max(
        (d['driver_id'] for d in doc),
        default=0
    ) + 1
    new_fio = input("Введите ФИО нового водителя: ")
    new_vu = input("Введите номер ВУ нового водителя: ")
    new_phone = input("Введите номер телефона нового водителя: ")
    new_email = input("Введите email нового водителя: ")
    new_driver = {
        "driver_id": new_id,
        "fio": new_fio,
        "number_vu": new_vu,
        "phone": new_phone,
        "email": new_email,
    }
    doc.append(new_driver)
    save_json(doc)

    filtered = (
        Enumerable(doc)
        .where(lambda d: d['driver_id'] == new_id)
        .select(lambda d: {
            "driver_id": d['driver_id'],
            "fio": d['fio'],
            "phone": d['phone'],
            "email": d['email'],
        })
        .to_list()
    )
    print_title('Проверка добавления')
    print_result(filtered)


def linq_to_json_handler(db: DBManager):
    with db.transaction() as dbm:
        rows = dbm.fetch_all("""
            SELECT json_agg(row_to_json(t)) AS data
            FROM (SELECT * FROM drivers) AS t
        """)
    json_data = rows[0]['data'] or []

    save_json(json_data)

    doc = load_json()

    while True:
        print(
            "\n1. Чтение водителей с фамилией на И из JSON документа.\n"
            "2. Обновление телефона первого водителя в JSON.\n"
            "3. Запись нового водителя в JSON.\n"
            "0. Возврат в главное меню"
        )
        choice = int(input("Выберите опцию: "))

        match choice:
            case 1:
                op_read(doc)

            case 2:
                op_update(doc)

            case 3:
                op_append(doc)

            case 0:
                print("Возврат в главное меню")
                break

            case _:
                print("Некорректный выбор")
