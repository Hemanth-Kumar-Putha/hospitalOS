from passlib.context import CryptContext
from sqlalchemy import text
from database import engine

pwd = CryptContext(
    schemes=["bcrypt"],
    deprecated="auto",
)

password = pwd.hash("admin123")

with engine.connect() as conn:
    conn.execute(
        text("""
        INSERT INTO users
        (username,password_hash,role)
        VALUES
        (:u,:p,:r)
        """),
        {
            "u": "admin",
            "p": password,
            "r": "Admin"
        }
    )
    conn.commit()

print("Admin created")