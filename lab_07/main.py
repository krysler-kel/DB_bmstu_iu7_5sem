from db import DBManager
from linq_to_object import *
from linq_to_json import *
from linq_to_sql import *

def print_menu():
    print("\nГлавное меню:\n"\
                "1. LINQ to Object\n"\
                "2. LINQ to JSON\n"\
                "3. LINQ to SQL\n"\
                "0. Выход из программы")

if __name__ == "__main__":
    db = DBManager()

    try:
        while True:
            print_menu()
            choice = int(input("Выберите опцию: "))

            if (choice == 1):
                linq_to_objects_handler(db)

            elif (choice == 2):
                linq_to_json_handler(db)

            elif (choice == 3):
                linq_to_sql_handler(db)

            elif (choice == 0):
                break

            else:
                print("Некорректный выбор")
                
    finally:
        db.close()  
    print("Выход из программы")
