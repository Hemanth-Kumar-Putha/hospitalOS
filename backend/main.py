from fastapi import FastAPI
from pydantic import BaseModel
from sqlalchemy import text
from passlib.context import CryptContext

from database import engine
from fastapi.middleware.cors import CORSMiddleware

from typing import Dict, Any
from fastapi import Body

from fastapi import UploadFile, File
import shutil
import os
from fastapi.staticfiles import StaticFiles

app = FastAPI(
    title="HospitalOS API"
)

app.mount(
    "/uploads",
    StaticFiles(directory="uploads"),
    name="uploads",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

pwd = CryptContext(
    schemes=["bcrypt"],
    deprecated="auto"
)


class LoginRequest(BaseModel):
    username: str
    password: str
    portal: str


@app.get("/")
def home():

    with engine.connect() as conn:

        version = conn.execute(
            text("SELECT version();")
        ).scalar()

    return {
        "status": "running",
        "database": version
    }


@app.post("/login")
def login(data: LoginRequest):

    with engine.connect() as conn:

        result = conn.execute(
            text("""
                SELECT id,
                       username,
                       password_hash,
                       role
                FROM users
                WHERE username = :u
            """),
            {"u": data.username}
        ).fetchone()

    if result is None:
        return {
            "success": False,
            "message": "User not found"
        }

    if not pwd.verify(
        data.password,
        result.password_hash
    ):
        return {
            "success": False,
            "message": "Invalid password"
        }

    if result.role != data.portal:
        return {
            "success": False,
            "message":
                "This account does not belong to this portal"
        }

    return {
        "success": True,
        "id": result.id,
        "username": result.username,
        "role": result.role
    }
@app.get("/users")
def get_users():

    with engine.connect() as conn:

        rows = conn.execute(
            text("""
                SELECT
                    id,
                    full_name,
                    username,
                    role,
                    phone_number,
                    email,
                    employee_id
                FROM users
            """)
        ).fetchall()

    return [
    {
        "id": row.id,
        "full_name": row.full_name,
        "username": row.username,
        "role": row.role,
        "phone_number": row.phone_number,
        "email": row.email,
        "employee_id": row.employee_id,
    }
    for row in rows
]

class CreateUserRequest(BaseModel):
    full_name: str
    username: str
    password: str
    role: str

    phone_number: str | None = None
    email: str | None = None

    employee_id: str | None = None

    blood_group: str | None = None
    height_cm: float | None = None
    weight_kg: float | None = None


@app.post("/users")
def create_user(data: CreateUserRequest):

    password_hash = pwd.hash(data.password)

    with engine.connect() as conn:

        conn.execute(
            text("""
                INSERT INTO users
                (
                full_name,
                username,
                password_hash,
                role,
                phone_number,
                email,
                employee_id,
                blood_group,
                height_cm,
                weight_kg
                )
                VALUES
                (
                :f,
                :u,
                :p,
                :r,
                :phone,
                :email,
                :eid,
                :blood,
                :height,
                :weight
                )
            """),
            {
                "f": data.full_name,
                "u": data.username,
                "p": password_hash,
                "r": data.role,
                "phone": data.phone_number,
                "email": data.email,
                "eid": data.employee_id,
                "blood": data.blood_group,
                "height": data.height_cm,
                "weight": data.weight_kg
            }
        )

        conn.commit()

    return {
        "success": True
    }

@app.delete("/users/{user_id}")
def delete_user(user_id: int):

    with engine.connect() as conn:

        conn.execute(
            text("""
                DELETE FROM users
                WHERE id = :id
            """),
            {"id": user_id}
        )

        conn.commit()

    return {
        "success": True
    }


@app.get("/users/{user_id}")
def get_user(user_id: int):

    with engine.connect() as conn:

        row = conn.execute(
            text("""
                SELECT *
                FROM users
                WHERE id = :id
            """),
            {"id": user_id}
        ).fetchone()

    if row is None:
        return {
            "success": False
        }

    return dict(row._mapping)

@app.get("/users/{user_id}")
def get_user(user_id: int):

    with engine.connect() as conn:

        row = conn.execute(
            text("""
                SELECT *
                FROM users
                WHERE id = :id
            """),
            {"id": user_id}
        ).fetchone()

    if row is None:
        return {
            "success": False
        }

    return dict(row._mapping)

@app.get("/users/{user_id}")
def get_user(user_id: int):

    with engine.connect() as conn:

        row = conn.execute(
            text("""
                SELECT *
                FROM users
                WHERE id = :id
            """),
            {"id": user_id}
        ).fetchone()

    if not row:
        return {
            "success": False,
            "message": "User not found"
        }

    return dict(row._mapping)
@app.get("/users/{user_id}")
def get_user(user_id: int):

    with engine.connect() as conn:

        row = conn.execute(
            text("""
                SELECT *
                FROM users
                WHERE id = :id
            """),
            {"id": user_id}
        ).fetchone()

    if row is None:
        return {
            "success": False
        }

    return dict(row._mapping)

UPDATABLE_FIELDS = {
    "phone_number", "email", "address", "emergency_contact",
    "blood_group", "gender", "date_of_birth", "designation",
    "department", "specialization", "primary_role",
    "secondary_roles", "responsibilities", "account_status",
    "joining_date", "profile_photo", "height_cm", "weight_kg",
    "bio", "education", "consultation_fee",
}


@app.put("/users/{user_id}")
def update_user(user_id: int, data: Dict[str, Any] = Body(...)):

    fields = {
        k: v for k, v in data.items()
        if k in UPDATABLE_FIELDS
    }

    if not fields:
        return {
            "success": False,
            "message": "No valid fields to update"
        }

    set_clause = ", ".join(
        f"{col} = :{col}" for col in fields.keys()
    )

    with engine.connect() as conn:

        conn.execute(
            text(f"UPDATE users SET {set_clause} WHERE id = :id"),
            {**fields, "id": user_id}
        )

        conn.commit()

    return {"success": True}

@app.get("/dashboard/stats")
def dashboard_stats():

    with engine.connect() as conn:

        total_users = conn.execute(
            text("""
                SELECT COUNT(*)
                FROM users
            """)
        ).scalar()

        total_doctors = conn.execute(
            text("""
                SELECT COUNT(*)
                FROM users
                WHERE role='Doctor'
            """)
        ).scalar()

        total_patients = conn.execute(
            text("""
                SELECT COUNT(*)
                FROM users
                WHERE role='Patient'
            """)
        ).scalar()

    return {
        "users": total_users,
        "doctors": total_doctors,
        "patients": total_patients,
    }

@app.get("/appointments")
def get_appointments():

    with engine.connect() as conn:

        rows = conn.execute(
            text("""
                SELECT
                    a.id,
                    p.full_name,
                    d.full_name,
                    a.appointment_time,
                    a.status,
                    a.notes

                FROM appointments a

                LEFT JOIN users p
                    ON a.patient_id = p.id

                LEFT JOIN users d
                    ON a.doctor_id = d.id

                ORDER BY a.appointment_time DESC
            """)
        ).fetchall()

    return [
        {
            "id": row[0],
            "patient_name": row[1],
            "doctor_name": row[2],
            "appointment_time": str(row[3]),
            "status": row[4],
            "notes": row[5],
        }
        for row in rows
    ]
@app.get("/doctor-availability/{doctor_id}")
def get_doctor_availability(
    doctor_id: int
):
    with engine.connect() as conn:

        rows = conn.execute(
            text("""
                SELECT *
                FROM doctor_availability
                WHERE doctor_id = :id
            """),
            {"id": doctor_id}
        ).fetchall()

    return [
        dict(row._mapping)
        for row in rows
    ]

@app.get("/doctor/{doctor_id}")
def get_doctor_profile(doctor_id: int):

    with engine.connect() as conn:

        row = conn.execute(
            text("""
                SELECT
                    id,
                    full_name,
                    specialization,
                    department,
                    experience_years,
                    consultation_fee,
                    bio,
                    education,
                    profile_photo,
                    banner_photo
                FROM users
                WHERE id = :id
            """),
            {"id": doctor_id}
        ).fetchone()

    if not row:
        return {
            "success": False
        }

    return dict(row._mapping)

@app.get("/doctors")
def get_doctors():

    with engine.connect() as conn:

        rows = conn.execute(
            text("""
                SELECT
                    id,
                    full_name,
                    designation,
                    department,
                    specialization
                FROM users
                WHERE
                    primary_role = 'Doctor'
                    OR role = 'Doctor'
            """)
        ).fetchall()

    return [
        {
            "id": row.id,
            "full_name": row.full_name,
            "designation": row.designation,
            "department": row.department,
            "specialization": row.specialization,
        }
        for row in rows
    ]

@app.post("/users/{user_id}/profile-photo")
async def upload_profile_photo_generic(
    user_id: int,
    file: UploadFile = File(...)
):
    path = f"uploads/profile_photos/{user_id}.jpg"

    with open(path, "wb") as buffer:
        shutil.copyfileobj(file.file, buffer)

    with engine.connect() as conn:
        conn.execute(
            text("""
                UPDATE users
                SET profile_photo = :path
                WHERE id = :id
            """),
            {"path": f"uploads/profile_photos/{user_id}.jpg", "id": user_id}
        )
        conn.commit()

    return {"success": True}


@app.post("/doctor/{doctor_id}/profile-photo")
async def upload_doctor_profile_photo(
    doctor_id: int,
    file: UploadFile = File(...)
):
    path = f"uploads/doctors/profile_photos/{doctor_id}.jpg"

    with open(path, "wb") as buffer:
        shutil.copyfileobj(file.file, buffer)

    with engine.connect() as conn:
        conn.execute(
            text("""
                UPDATE users
                SET profile_photo = :path
                WHERE id = :id
            """),
            {"path": f"uploads/doctors/profile_photos/{doctor_id}.jpg", "id": doctor_id}
        )
        conn.commit()

    return {"success": True}


@app.post("/doctor/{doctor_id}/banner-photo")
async def upload_doctor_banner_photo(
    doctor_id: int,
    file: UploadFile = File(...)
):
    path = f"uploads/doctors/banner_photos/{doctor_id}.jpg"

    with open(path, "wb") as buffer:
        shutil.copyfileobj(file.file, buffer)

    with engine.connect() as conn:
        conn.execute(
            text("""
                UPDATE users
                SET banner_photo = :path
                WHERE id = :id
            """),
            {"path": f"uploads/doctors/banner_photos/{doctor_id}.jpg", "id": doctor_id}
        )
        conn.commit()

    return {"success": True}

@app.get("/featured-doctors")
def get_featured_doctors():

    with engine.connect() as conn:

        rows = conn.execute(
            text("""
                SELECT
                    id,
                    full_name,
                    specialization,
                    department,
                    designation,
                    profile_photo
                FROM users
                WHERE role = 'Doctor'
                AND is_featured = TRUE
            """)
        ).fetchall()

    return [
        {
            "id": row.id,
            "full_name": row.full_name,
            "specialization": row.specialization,
            "department": row.department,
            "designation": row.designation,
            "profile_photo": row.profile_photo,
        }
        for row in rows
    ]