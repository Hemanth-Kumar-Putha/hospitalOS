from sqlalchemy import create_engine

DATABASE_URL = (
    "postgresql://hospital_admin:"
    "hospital123@localhost/hospitalos"
)

engine = create_engine(DATABASE_URL)