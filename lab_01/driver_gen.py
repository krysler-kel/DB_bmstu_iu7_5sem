import csv
import random
from datetime import datetime, timedelta
from faker import Faker

fake = Faker('ru_RU')

NUM_RECORDS = 1000

OUTPUT_FILE = 'data/drivers.csv'

def generate_drivers(count):
    drivers = []
    
    for i in range(1, count + 1):
        driver = {
            'driver_id': i,
            'fio': fake.name_male() if random.choice([True, False]) else fake.name_female(),
            'number_vu': f"{random.randint(10, 99)}{random.randint(100, 999)}{random.randint(100000, 999999)}",
            'phone': fake.phone_number(),
            'email': fake.email()
        }
        drivers.append(driver)
    
    return drivers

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
    drivers = generate_drivers(NUM_RECORDS)
    save_to_csv(drivers, OUTPUT_FILE)