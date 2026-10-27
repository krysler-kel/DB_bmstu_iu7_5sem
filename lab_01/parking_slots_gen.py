import csv
import random
from faker import Faker

fake = Faker('ru_RU')

NUM_RECORDS = 1000

OUTPUT_FILE = 'data/parking_slots.csv'

def generate_parking_lots(count):
    lots = []
    
    streets = ['Ленина', 'Пушкина', 'Гагарина', 'Советская', 'Мира', 
               'Победы', 'Героев', 'Юбилейная', 'Центральная', 'Молодежная',
               'Садовая', 'Лесная', 'Полевая', 'Речная', 'Озерная']
    
    cities = ['Москва', 'Санкт-Петербург', 'Новосибирск', 'Екатеринбург', 
              'Казань', 'Нижний Новгород', 'Челябинск', 'Самара', 'Омск', 
              'Ростов-на-Дону', 'Уфа', 'Красноярск', 'Пермь', 'Воронеж']
    
    for i in range(1, count + 1):
        opening_hour = random.randint(6, 10)
        opening_minute = random.choice([0, 15, 30, 45])
        closing_hour = random.randint(20, 23)
        closing_minute = random.choice([0, 15, 30, 45])
        
        lot = {
            'slot_id': i,
            'address': f"г. {random.choice(cities)}, ул. {random.choice(streets)}, д. {random.randint(1, 100)}",
            'total_spots': random.randint(50, 500),
            'total_floors': random.randint(1, 7),
            'opening_time': f"{opening_hour:02d}:{opening_minute:02d}:00",
            'closing_time': f"{closing_hour:02d}:{closing_minute:02d}:00"
        }
        lots.append(lot)
    
    return lots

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
    lots = generate_parking_lots(NUM_RECORDS)
    save_to_csv(lots, OUTPUT_FILE)