import csv
import random
from datetime import datetime, timedelta
from faker import Faker

fake = Faker('ru_RU')

NUM_RECORDS = 1000

VEHICLES_FILE = 'data/vehicles.csv'
SLOTS_FILE = 'data/parking_slots.csv'
SPOTS_FILE = 'data/parking_spots.csv'
DRIVERS_FILE = 'data/drivers.csv'
OUTPUT_FILE = 'data/parking_sessions.csv'

def load_ids_from_csv(filename, id_field):
    ids = []
    try:
        with open(filename, 'r', encoding='utf-8') as f:
            reader = csv.DictReader(f, delimiter=';')
            for row in reader:
                ids.append(int(row[id_field]))
    except FileNotFoundError:
        print(f"⚠️ Файл {filename} не найден. Генерация случайных ID...")
        ids = list(range(1, 1001))
    return ids

def generate_sessions(count, vehicle_ids, slot_ids, spot_ids, driver_ids):
    sessions = []
    
    for i in range(1, count + 1):
        entry_time = fake.date_time_between(start_date='-30d', end_date='now')
        
        exit_time = None
        if random.choice([True, False]):  # 50% сессий завершены
            exit_time = entry_time + timedelta(minutes=random.randint(15, 480))
        
        session = {
            'ps_id': i,
            'vehicle_id': random.choice(vehicle_ids),
            'slot_id' : random.choice(slot_ids),
            'spot_id': random.choice(spot_ids),
            'driver_id': random.choice(driver_ids),
            'entry_time': entry_time.strftime('%Y-%m-%d %H:%M:%S'),
            'exit_time': exit_time.strftime('%Y-%m-%d %H:%M:%S') if exit_time else ''
        }
        sessions.append(session)
    
    return sessions

def save_to_csv(data, filename):
    if not data:
        return
    
    keys = data[0].keys()
    
    with open(filename, 'w', newline='', encoding='utf-8') as f:
        writer = csv.DictWriter(f, fieldnames=keys, delimiter=';')
        writer.writeheader()
        writer.writerows(data)
    
    print(f"Данные сохранены в {filename} (записей: {len(data)})")

if __name__ == '__main__':

    vehicle_ids = load_ids_from_csv(VEHICLES_FILE, 'vehicle_id')
    slot_ids = load_ids_from_csv(SLOTS_FILE, 'slot_id')
    spot_ids = load_ids_from_csv(SPOTS_FILE, 'spot_id')
    driver_ids = load_ids_from_csv(DRIVERS_FILE, 'driver_id')
    
    print(f"\t- Загружено {len(vehicle_ids)} ID автомобилей")
    print(f"\t- Загружено {len(spot_ids)} ID парковочных мест")
    print(f"\t- Загружено {len(driver_ids)} ID водителей")
    
    sessions = generate_sessions(NUM_RECORDS, vehicle_ids, slot_ids, spot_ids, driver_ids)
    save_to_csv(sessions, OUTPUT_FILE)