import subprocess
import sys
import os

def run_script(script_name):
    print()
    print(f" Запуск {script_name}")
    print()
    
    try:
        result = subprocess.run([sys.executable, script_name], 
                              capture_output=True, 
                              text=True,
                              encoding='utf-8')
        
        print(result.stdout)
        if result.stderr:
            print(f"⚠️ Ошибки:\n{result.stderr}")
        
        return result.returncode == 0
    except Exception as e:
        print(f"❌ Ошибка при запуске {script_name}: {e}")
        return False

def main():
    
    scripts = [
        'driver_gen.py',
        'vehicles_gen.py',
        'parking_spots_gen.py',
        'parking_slots_gen.py',
        'sessions_gen.py'
    ]
    
    print("Начало генерации данных для парковочной БД")
    
    for script in scripts:
        if not os.path.exists(script):
            print(f"❌ Файл {script} не найден!")
            continue
        
        success = run_script(script)
        if not success:
            print(f"❌ Ошибка при выполнении {script}")
            continue
    
    print()
    print("Генерация данных завершена!")

if __name__ == '__main__':
    main()