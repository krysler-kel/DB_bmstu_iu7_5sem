import csv
import random
from faker import Faker

fake = Faker('ru_RU')

NUM_RECORDS = 1000

OUTPUT_FILE = 'data/vehicles.csv'

def generate_vehicles(count):
    vehicles = []
    
    brands = ['Toyota', 'Honda', 'BMW', 'Mercedes-Benz', 'Audi', 'Volkswagen', 
              'Renault', 'Skoda', 'Hyundai', 'Kia', 'Nissan', 'Mazda', 
              'Subaru', 'Lexus', 'Porsche', 'Volvo', 'Ford', 'Chevrolet',
              'Lada', 'UAZ', 'GAZ', 'Mitsubishi', 'Suzuki']
    
    colors = ['Белый', 'Черный', 'Серый', 'Синий', 'Красный', 'Зеленый', 
              'Желтый', 'Оранжевый', 'Фиолетовый', 'Коричневый', 
              'Серебристый', 'Бежевый', 'Голубой']
    
    categories = ['Легковой', 'Внедорожник', 'Грузовой', 'Микроавтобус', 'Спортивный']
    
    for i in range(1, count + 1):
        # Генерация российского госномера
        letters = ['А','В','Е','К','М','Н','О','Р','С','Т','У','Х']
        region_code = random.randint(1, 199)
        
        license_plate = (f"{random.choice(letters)}"
                        f"{random.randint(100, 999)}"
                        f"{random.choice(letters)}"
                        f"{random.choice(letters)}"
                        f"{region_code:03d}")
        
        vehicle = {
            'vehicle_id': i,
            'brand': random.choice(brands),
            'color': random.choice(colors),
            'license_plate': license_plate,
            'category': random.choice(categories)
        }
        vehicles.append(vehicle)
    
    return vehicles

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
    vehicles = generate_vehicles(NUM_RECORDS)
    save_to_csv(vehicles, OUTPUT_FILE)