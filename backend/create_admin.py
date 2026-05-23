from app.database.base import SessionLocal
from app.models import User
from app.core.security import get_password_hash

def create_admin():
    db = SessionLocal()

    user = db.query(User).filter(User.username == "admin").first()
    if user:
        print("El usuario 'admin' ya existe.")
        db.close()
        return

    admin_user = User(
        username="admin",
        password=get_password_hash("admin123"),
        email="admin@example.com",
        role="admin"
    )

    db.add(admin_user)
    db.commit()
    print("Usuario 'admin' creado exitosamente con contraseña 'admin123'")
    db.close()

if __name__ == "__main__":
    create_admin()
