from py_linq import Enumerable
from dataclasses import dataclass
from datetime import datetime
from db import DBManager
from printing import *


@dataclass
class Driver:
    driver_id: int
    fio: str
    number_vu: str
    phone: str
    email: str


@dataclass
class Vehicle:
    vehicle_id: int
    brand: str
    color: str
    license_plate: str
    category: str


@dataclass
class ParkingSession:
    ps_id: int
    vehicle_id: int
    slot_id: int
    spot_id: int
    driver_id: int
    entry_time: datetime
    exit_time: datetime | None


# Водители на А
def query_1(drivers_enum: Enumerable):
    return (
        drivers_enum
        .where(lambda d: d.fio.startswith("А"))
        .order_by(lambda d: d.fio)
        .select(lambda d: {"fio": d.fio, "phone": d.phone})
    )


# Водители с номером ВУ > 11
def query_2(drivers_enum: Enumerable):
    return (
        drivers_enum
        .select(lambda d: {"driver": d, "vu_len": len(d.number_vu)})
        .where(lambda x: x["vu_len"] > 11)
        .select(lambda x: f"{x['driver'].fio} ({x['driver'].number_vu})")
    )


# Группировка по домену почты + сортировка
def query_3(drivers_enum: Enumerable):
    return (
        drivers_enum
        .group_by(key_names=["domain"], key=lambda d: d.email.split("@")[-1])
        .select(lambda g: {"domain": g.key.domain, "count": len(g)})
        .order_by_descending(lambda x: x["count"])
    )


# Водители BMW
def query_4(drivers_enum: Enumerable, vehicles_enum: Enumerable, ps_enum: Enumerable):
    bmw_vehicles = vehicles_enum.where(lambda v: v.brand.upper() == "BMW")

    bmw_sessions = ps_enum.join(
        bmw_vehicles,
        outer_key=lambda ps: ps.vehicle_id,
        inner_key=lambda v: v.vehicle_id,
        result_func=lambda pair: pair[0].driver_id,
    )

    bmw_driver_ids = set(bmw_sessions)

    return (
        drivers_enum
        .where(lambda d: d.driver_id in bmw_driver_ids)
        .select(lambda d: {"fio": d.fio, "brand": "BMW"})
    )


# Склейка фио и почты
def query_5(drivers_enum: Enumerable):
    return (
        drivers_enum
        .select(lambda d: {"fio": d.fio, "email": d.email})
        .where(lambda x: x["email"].endswith(".com"))
        .order_by(lambda x: x["fio"])
        .select(lambda x: x["fio"] + " -> " + x["email"])
    )



def linq_to_objects_handler(db: DBManager):
    with db.transaction() as dbm:
        drivers_rows = dbm.fetch_all("SELECT * FROM drivers")
        vehicles_rows = dbm.fetch_all("SELECT * from vehicles")
        ps_rows = dbm.fetch_all("SELECT * FROM parking_sessions")
        
    drivers = [Driver(**row) for row in drivers_rows]
    vehicles = [Vehicle(**row) for row in vehicles_rows]      
    ps = [ParkingSession(**row) for row in ps_rows]

    drivers_enum = Enumerable(drivers)
    vehicles_enum = Enumerable(vehicles)
    ps_enum = Enumerable(ps)

    while True:
        print(
            "\n1. Вывести водителей с фамилией на букву А\n"
            "2. Вывести водителей с ВУ длиной более 11 символов\n"
            "3. Группировка по домену email, сортировка групп по убыванию количества\n"
            "4. Вывести водителей BMW\n"
            "5. Вывести пользователей с почтой *.com\n"
            "0. Возврат в главное меню"
        )
        choice = int(input("Выберите опцию: "))

        match choice:
            case 1:
                print_title("1. Водители с фамилией на 'А'")
                print_result(query_1(drivers_enum), 5)

            case 2:
                print_title("2. Водители с номером ВУ (> 11 символов)")
                print_result(query_2(drivers_enum), 5)

            case 3:
                print_title("3. Группировка по домену email")
                print_result(query_3(drivers_enum), 5)

            case 4:
                print_title("4. Водители BMW")
                print_result(query_4(drivers_enum, vehicles_enum, ps_enum), 5)

            case 5:
                print_title("5. фио + почты (.com адреса)")
                print_result(query_5(drivers_enum), 5)

            case 0:
                print("Возврат в главное меню")
                break

            case _:
                print("Некорректный выбор")
