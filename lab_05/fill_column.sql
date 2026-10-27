ALTER TABLE vehicles ADD COLUMN car_info JSONB;

CREATE OR REPLACE PROCEDURE fill_car_info()
AS $$
    import random, json
    
    def gen_vin():
        chars = 'ABCDEFGHJKLMNPRSTUVWXYZ0123456789'
        return ''.join(random.choice(chars) for _ in range(17))
    
    def gen_info(brand):
        if brand in ('BMW', 'Mercedes-Benz', 'Audi', 'Porsche'):
            hp = random.randint(180, 400)
            fuel = random.choice(['petrol', 'diesel', 'hybrid'])
            drive = random.choice(['FWD', 'AWD'])
            seats = random.choice([2, 4, 5, 5])
        elif brand in ('Lada', 'UAZ'):
            hp = random.randint(75, 120)
            fuel = 'petrol'
            drive = random.choice(['FWD', 'RWD'])
            seats = random.choice([4, 5, 5, 5])
        else:
            hp = random.randint(100, 250)
            fuel = random.choice(['petrol', 'diesel'])
            drive = random.choice(['FWD', 'RWD', 'AWD'])
            seats = random.choice([4, 5, 5, 5])
        
        return json.dumps({
            'engine': random.choice(['1.6L', '2.0L', '2.5L', '3.0L']),
            'horsepower': hp,
            'fuel': fuel,
            'drive': drive,
            'seats': seats,
            'vin': gen_vin()
        }, ensure_ascii=False)
    
    vehicles = plpy.execute("SELECT vehicle_id, brand FROM vehicles")
    
    values = []
    for v in vehicles:
        info = gen_info(v['brand'])
        values.append("(%d, %s::jsonb)" % (v['vehicle_id'], plpy.quote_literal(info)))
    
    sql = """
        UPDATE vehicles v
        SET car_info = data.info
        FROM (VALUES %s) AS data(vid, info)
        WHERE v.vehicle_id = data.vid
    """ % ", ".join(values)
    
    plpy.execute(sql)
$$ LANGUAGE plpython3u;

CALL fill_car_info();
