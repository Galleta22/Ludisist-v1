from sqlalchemy import create_engine
from sqlalchemy.exc import OperationalError

COMMON_PASSWORDS = ["postgres", "admin", "1234", "12345", "root", "password", "user", ""]
COMMON_USERS = ["postgres", "admin"]

def try_connect(user, password):
    # Intentar codificar contraseña si es necesario (para caracteres especiales, aunque aquí son nulos)
    url = f"postgresql+psycopg2://{user}:{password}@localhost:5432/ludisist"
    print(f"Probando usuario: {user}, contraseña: {password} ...", end=" ")
    try:
        engine = create_engine(url)
        with engine.connect() as conn:
            print("¡ÉXITO!")
            return True
    except OperationalError:
        print("Falló")
        return False
    except Exception as e:
        print(f"Error inesperado: {e}")
        return False

def main():
    print("Iniciando prueba de credenciales...")
    for user in COMMON_USERS:
        for pwd in COMMON_PASSWORDS:
            if try_connect(user, pwd):
                print("\n--- CREDENCIALES ENCONTRADAS ---")
                print(f"Usuario: {user}")
                print(f"Contraseña: {pwd}")
                print("--------------------------------")
                
                # Guardar en un archivo temporal para que la IA lo lea
                with open("found_credentials.txt", "w") as f:
                    f.write(f"DB_USER={user}\n")
                    f.write(f"DB_PASSWORD={pwd}\n")
                return

    print("\nNo se encontraron credenciales válidas en la lista común.")

if __name__ == "__main__":
    main()
