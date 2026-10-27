import sys
from tabulate import tabulate

from db import DBManager
import queries


def print_header(title: str):
    print("\n" + "=" * 70)
    print(f"  {title}")
    print("=" * 70)


def print_result(rows):
    if not rows:
        print("Empty")
        return
    print(tabulate(rows, headers="keys", tablefmt="psql", showindex=False))
    print(f"\nВсего строк: {len(rows)}")



def task_1_scalar(db: DBManager):
    # print_header("1. Скалярный запрос: общая статистика")
    rows = db.fetch_all(queries.QUERY_SCALAR)
    print_result(rows)


def task_2_joins(db: DBManager):
    # print_header("2. Запрос с несколькими JOIN: последние 10 сессий")
    rows = db.fetch_all(queries.QUERY_JOINS)
    print_result(rows)


def task_3_cte_window(db: DBManager):
    # print_header("3. CTE + оконные функции: рейтинг марок машин")
    rows = db.fetch_all(queries.QUERY_CTE_WINDOW)
    print_result(rows)


def task_4_metadata(db: DBManager):
    # print_header("4. Метаданные: кол-во столбцов в таблице drivers")
    rows = db.fetch_all(queries.QUERY_METADATA) 
    print_result(rows)


def task_5_function(db: DBManager):
    # print_header("5. Скалярная функция avg_total_spots()")
    try:
        rows = db.fetch_all(queries.QUERY_FUNCTION)
        print_result(rows)
    except RuntimeError as e:
        print(f"Ошибка: {e}")

def task_6_function(db: DBManager):
    # print_header("6. Табличная функция get_driver_summary()")
    try:
        d_id_str = input("Введите ID водителя: ")
        d_id = int(d_id_str)

        # Передаем параметр (d_id,) в fetch_all вместо call_proc
        rows = db.fetch_all(queries.QUERY_MULTI_OPS_FUNCTION, (d_id,))
        print_result(rows)
    except ValueError:
        print("Ошибка: ID должен быть целым числом.")
    except RuntimeError as e:
        print(f"Ошибка БД: {e}")

def task_7_procedure(db: DBManager):
    # print_header("7. Хранимая процедура -- установка статуса \"Занято\" парковочному месту")
    try:
        spot_id_str = input("Введите ID парковочного места: ")
        spot_id = int(spot_id_str)
        
        db.call_proc(queries.QUERY_PROCEDURE, (spot_id,))
                
        check = db.fetch_all(f"SELECT spot_id, number, status FROM parking_spots WHERE spot_id = {spot_id}")
        print_result(check)
    except ValueError:
        print("Ошибка: ID должен быть целым числом.")
    except RuntimeError as e:
        print(f"Ошибка БД: {e}")


def task_8_system_function(db: DBManager):
    # print_header("8. Вызов системной функции")
    rows = db.fetch_all(queries.QUERY_SYSTEM_FUNCTION)
    print_result(rows)

def task_9_create_table(db: DBManager):
    # print_header("9. Создание таблицы parking_fines")
    try:
        db.execute(queries.QUERY_CREATE_TABLE)
        print("Таблица penalties создана (или уже существовала).")
    except RuntimeError as e:
        print(f"Ошибка: {e}")

def task_10_insert_data(db: DBManager):
    # print_header("10. Вставка данных в созданную таблицу")
    try:
        db.execute(queries.QUERY_INSERT_DATA)
        print("Данные добавлены.")
        
        rows = db.fetch_all("SELECT * FROM penalties ORDER BY p_id DESC LIMIT 7;")
        print_result(rows)
    except RuntimeError as e:
        print(f"Ошибка: {e}")

        
MENU = {
    "1": ("Скалярный запрос -- Общее количество водителей, машин, сессий", task_1_scalar),
    "2": ("JOIN -- последние 10 сессий",  task_2_joins),
    "3": ("CTE и оконная функция rank -- рейтинга брендов авто по количеству сессий", task_3_cte_window),
    "4": ("Метаданные -- кол-во столбцов в таблице drivers", task_4_metadata),
    "5": ("Скалярная функция -- среднее кол-во мест на парковке", task_5_function),
    "6": ("Многооператорная функция -- сводка по водителю", task_6_function),
    "7": ("Вызов хранимой процедуры set_spot_occupied()",   task_7_procedure),
    "8": ("Системная функция -- имя бд, занимаемый бд размер памяти на диске", task_8_system_function),
    "9": ("Создать таблицу штрафов", task_9_create_table),
    "10": ("Вставить данные в таблицу штрафов", task_10_insert_data),
    "0": ("Выход", None)
}


def print_menu():
    print("\n" + "=" * 70)
    print("МЕНЮ")
    print("=" * 70)
    for key, (label, _) in MENU.items():
        print(f"  ({key}) {label}")
    print("=" * 70)


def main():
    try:
        db = DBManager()
    except Exception:
        print("Ошибка: Не удалось подключиться к БД")
        sys.exit(1)

    try:
        while True:
            print_menu()
            choice = input("Выберите пункт: ").strip()

            if choice == "0":
                print("Выход из программы")
                break

            if choice not in MENU:
                print(f"Некорректный выбор: '{choice}'. Введите число в диапазоне 1-10 или 0.")
                continue

            label, handler = MENU[choice]
            try:
                handler(db)
            except RuntimeError as e:
                print(f"Ошибка выполнения запроса: {e}")
            except Exception as e:
                print(f"Непредвиденная ошибка: {e}")

    finally:
        db.close()


if __name__ == "__main__":
    main()