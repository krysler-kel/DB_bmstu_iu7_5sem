import csv
import random

NUM_RECORDS = 1000

OUTPUT_FILE = 'data/parking_spots.csv'

def generate_parking_spots(count):
    spots = []
    
    statuses = ['свободно', 'занято', 'забронировано', 'неисправно']
    spot_categories = ['стандартное', 'для инвалидов', 'для электромобилей', 
                       'для грузовых', 'VIP', 'компактное']
    
    for i in range(1, count + 1):
        floor = random.randint(-2, 10)  # -2 - подземные этажи
        zone = random.choice(['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H'])
        
        spot = {
            'spot_id': i,
            'number': f"{zone}{random.randint(1, 99):02d}",
            'floor': floor,
            'status': random.choice(statuses),
            'category': random.choice(spot_categories)
        }
        spots.append(spot)
    
    return spots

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
    spots = generate_parking_spots(NUM_RECORDS)
    save_to_csv(spots, OUTPUT_FILE)