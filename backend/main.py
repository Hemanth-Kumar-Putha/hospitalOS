from fastapi import FastAPI, HTTPException, Query
from pydantic import BaseModel
from sqlalchemy import text
from passlib.context import CryptContext

from database import engine
from fastapi.middleware.cors import CORSMiddleware

from typing import Dict, Any, Optional, List
from fastapi import Body

from fastapi import UploadFile, File
import shutil
import os
import re
from datetime import datetime, timezone, timedelta
from fastapi.staticfiles import StaticFiles

app = FastAPI(
    title="HospitalOS API"
)


def _parse_utc(value: str) -> datetime:
    """Parse an ISO-8601 timestamp and normalize it to timezone-aware UTC."""
    normalized = value.strip()
    if normalized.endswith("Z"):
        normalized = normalized[:-1] + "+00:00"
    dt = datetime.fromisoformat(normalized)
    if dt.tzinfo is None:
        dt = dt.replace(tzinfo=timezone.utc)
    return dt.astimezone(timezone.utc)


def _to_utc_iso(dt: Optional[datetime]) -> Optional[str]:
    """Serialize a datetime to canonical UTC ISO-8601 string ending in Z."""
    if dt is None:
        return None
    if dt.tzinfo is None:
        dt = dt.replace(tzinfo=timezone.utc)
    return dt.astimezone(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def _normalize_email(email: Optional[str]) -> Optional[str]:
    if email is None:
        return None
    cleaned = email.strip().lower()
    return cleaned if cleaned else None


def _strip_doctor_prefix(name: Optional[str]) -> Optional[str]:
    if name is None:
        return None
    cleaned = re.sub(r"^\s*(?:dr\.?|doctor)\s+", "", name.strip(), flags=re.IGNORECASE)
    return cleaned.strip()


@app.on_event("startup")
def ensure_schedule_schema():
    """Ensure doctor schedule and walk-in appointment tables/columns exist."""
    with engine.connect() as conn:
        conn.execute(text("""
            CREATE TABLE IF NOT EXISTS doctor_schedule_blocks (
                id SERIAL PRIMARY KEY,
                doctor_id INTEGER NOT NULL,
                title VARCHAR(150) NOT NULL DEFAULT 'Available',
                block_type VARCHAR(30) NOT NULL DEFAULT 'available',
                start_utc TIMESTAMPTZ NOT NULL,
                end_utc TIMESTAMPTZ NOT NULL,
                slot_minutes INTEGER NOT NULL DEFAULT 30,
                notes TEXT DEFAULT '',
                created_at TIMESTAMPTZ DEFAULT NOW()
            )
        """))
        conn.execute(text("""
            CREATE TABLE IF NOT EXISTS appointments (
                id SERIAL PRIMARY KEY,
                patient_id INTEGER,
                doctor_id INTEGER NOT NULL,
                appointment_time TIMESTAMPTZ NOT NULL,
                end_time TIMESTAMPTZ,
                duration_minutes INTEGER DEFAULT 30,
                status VARCHAR(40) DEFAULT 'Scheduled',
                notes TEXT DEFAULT '',
                patient_name VARCHAR(150),
                patient_phone VARCHAR(40),
                is_walk_in BOOLEAN DEFAULT FALSE,
                booked_by VARCHAR(80)
            )
        """))
        conn.execute(text("ALTER TABLE appointments ALTER COLUMN patient_id DROP NOT NULL"))
        conn.execute(text("ALTER TABLE appointments ADD COLUMN IF NOT EXISTS end_time TIMESTAMPTZ"))
        conn.execute(text("ALTER TABLE appointments ADD COLUMN IF NOT EXISTS duration_minutes INTEGER DEFAULT 30"))
        conn.execute(text("ALTER TABLE appointments ADD COLUMN IF NOT EXISTS patient_name VARCHAR(150)"))
        conn.execute(text("ALTER TABLE appointments ADD COLUMN IF NOT EXISTS patient_phone VARCHAR(40)"))
        conn.execute(text("ALTER TABLE appointments ADD COLUMN IF NOT EXISTS is_walk_in BOOLEAN DEFAULT FALSE"))
        conn.execute(text("ALTER TABLE appointments ADD COLUMN IF NOT EXISTS booked_by VARCHAR(80)"))
        # Force existing emails to lowercase
        conn.execute(text("""
            UPDATE users
            SET email = LOWER(TRIM(email))
            WHERE email IS NOT NULL AND email <> LOWER(TRIM(email))
        """))
        # Strip any 'Dr.' or 'Doctor' prefix stored in doctor full_name
        doc_rows = conn.execute(text("""
            SELECT id, full_name
            FROM users
            WHERE (role = 'Doctor' OR primary_role = 'Doctor')
              AND full_name IS NOT NULL
        """)).fetchall()
        for r in doc_rows:
            cleaned = _strip_doctor_prefix(r.full_name)
            if cleaned and cleaned != r.full_name:
                conn.execute(
                    text("UPDATE users SET full_name = :n WHERE id = :id"),
                    {"n": cleaned, "id": r.id},
                )
        conn.commit()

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

    phone_number: Optional[str] = None
    email: Optional[str] = None
    employee_id: Optional[str] = None
    address: Optional[str] = None
    emergency_contact: Optional[str] = None

    blood_group: Optional[str] = None
    height_cm: Optional[float] = None
    weight_kg: Optional[float] = None

    # Doctor-specific fields (department & specialization required when role == 'Doctor')
    department: Optional[str] = None
    specialization: Optional[str] = None
    designation: Optional[str] = None
    experience_years: Optional[int] = None
    consultation_fee: Optional[float] = None
    education: Optional[str] = None
    bio: Optional[str] = None
    is_featured: Optional[bool] = False


@app.post("/users")
def create_user(data: CreateUserRequest):
    if not data.full_name.strip() or not data.username.strip() or not data.password.strip():
        raise HTTPException(status_code=400, detail="Full name, username, and password are required.")

    if data.role == "Doctor":
        if not (data.department and data.department.strip()):
            raise HTTPException(status_code=400, detail="Department is mandatory for Doctor accounts.")
        if not (data.specialization and data.specialization.strip()):
            raise HTTPException(status_code=400, detail="Specialization is mandatory for Doctor accounts.")

    password_hash = pwd.hash(data.password)
    primary_role = "Doctor" if data.role == "Doctor" else data.role
    clean_full_name = (
        _strip_doctor_prefix(data.full_name)
        if data.role == "Doctor"
        else data.full_name.strip()
    )
    clean_email = _normalize_email(data.email)

    with engine.connect() as conn:

        conn.execute(
            text("""
                INSERT INTO users
                (
                    full_name,
                    username,
                    password_hash,
                    role,
                    primary_role,
                    phone_number,
                    email,
                    employee_id,
                    address,
                    emergency_contact,
                    blood_group,
                    height_cm,
                    weight_kg,
                    department,
                    specialization,
                    designation,
                    experience_years,
                    consultation_fee,
                    education,
                    bio,
                    is_featured
                )
                VALUES
                (
                    :f,
                    :u,
                    :p,
                    :r,
                    :pr,
                    :phone,
                    :email,
                    :eid,
                    :addr,
                    :emg,
                    :blood,
                    :height,
                    :weight,
                    :dept,
                    :spec,
                    :desig,
                    :exp,
                    :fee,
                    :edu,
                    :bio,
                    :feat
                )
            """),
            {
                "f": clean_full_name,
                "u": data.username.strip(),
                "p": password_hash,
                "r": data.role,
                "pr": primary_role,
                "phone": data.phone_number,
                "email": clean_email,
                "eid": data.employee_id,
                "addr": data.address,
                "emg": data.emergency_contact,
                "blood": data.blood_group,
                "height": data.height_cm,
                "weight": data.weight_kg,
                "dept": data.department.strip() if data.department else None,
                "spec": data.specialization.strip() if data.specialization else None,
                "desig": data.designation.strip() if data.designation else None,
                "exp": data.experience_years,
                "fee": data.consultation_fee,
                "edu": data.education,
                "bio": data.bio,
                "feat": bool(data.is_featured),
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
    "full_name", "username", "role", "employee_id",
    "phone_number", "email", "address", "emergency_contact",
    "blood_group", "gender", "date_of_birth", "designation",
    "department", "specialization", "primary_role",
    "secondary_roles", "responsibilities", "account_status",
    "joining_date", "profile_photo", "height_cm", "weight_kg",
    "bio", "education", "consultation_fee", "experience_years",
    "is_featured",
}


@app.put("/users/{user_id}")
def update_user(user_id: int, data: Dict[str, Any] = Body(...)):

    fields = {
        k: v for k, v in data.items()
        if k in UPDATABLE_FIELDS
    }

    if "email" in fields:
        fields["email"] = _normalize_email(fields["email"])

    if "full_name" in fields and isinstance(fields["full_name"], str):
        is_doc = fields.get("role") == "Doctor" or fields.get("primary_role") == "Doctor"
        if not is_doc:
            with engine.connect() as conn:
                existing_role = conn.execute(
                    text("SELECT role, primary_role FROM users WHERE id = :id"),
                    {"id": user_id},
                ).fetchone()
                if existing_role and (existing_role.role == "Doctor" or existing_role.primary_role == "Doctor"):
                    is_doc = True
        fields["full_name"] = (
            _strip_doctor_prefix(fields["full_name"])
            if is_doc
            else fields["full_name"].strip()
        )

    new_password = data.get("password")
    if isinstance(new_password, str) and new_password.strip():
        fields["password_hash"] = pwd.hash(new_password.strip())

    if fields.get("role") == "Doctor" and "primary_role" not in fields:
        fields["primary_role"] = "Doctor"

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
                    COALESCE(p.full_name, a.patient_name, 'Walk-in Patient') AS patient_name,
                    d.full_name AS doctor_name,
                    a.appointment_time,
                    a.status,
                    a.notes,
                    a.is_walk_in,
                    a.patient_phone,
                    COALESCE(a.duration_minutes, 30) AS duration_minutes,
                    a.end_time,
                    a.doctor_id,
                    a.booked_by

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
            "appointment_time": _to_utc_iso(row[3]) if isinstance(row[3], datetime) else str(row[3]),
            "status": row[4],
            "notes": row[5] or "",
            "is_walk_in": bool(row[6]),
            "patient_phone": row[7] or "",
            "duration_minutes": row[8],
            "end_time": _to_utc_iso(row[9]) if isinstance(row[9], datetime) else (str(row[9]) if row[9] else None),
            "doctor_id": row[10],
            "booked_by": row[11] or "",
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
                    specialization,
                    profile_photo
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
            "profile_photo": row.profile_photo,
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
                    profile_photo,
                    bio
                FROM users
                WHERE (role = 'Doctor' OR primary_role = 'Doctor')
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
            "bio": row.bio or "",
        }
        for row in rows
    ]


# =========================================================
# UNIVERSAL TIME, DOCTOR SCHEDULES & WALK-IN APPOINTMENTS
# =========================================================

class ScheduleBlockPayload(BaseModel):
    title: str = "Available"
    block_type: str = "available"  # available | busy | break | surgery | rounds
    start_utc: str
    end_utc: str
    slot_minutes: int = 30
    notes: Optional[str] = ""


class BulkScheduleBlockPayload(BaseModel):
    title: str = "Consultation Hours"
    block_type: str = "available"
    start_date: str  # YYYY-MM-DD (UTC)
    end_date: str    # YYYY-MM-DD (UTC)
    start_hhmm: str  # HH:MM (UTC)
    end_hhmm: str    # HH:MM (UTC)
    slot_minutes: int = 30
    notes: Optional[str] = ""
    repeat_mode: str = "daily"  # single | daily | weekdays | except_sunday | alternate | custom
    weekdays: Optional[List[int]] = None  # 0=Mon .. 6=Sun


class BookAppointmentPayload(BaseModel):
    doctor_id: int
    start_utc: str
    duration_minutes: int = 30
    patient_id: Optional[int] = None
    patient_name: Optional[str] = None
    patient_phone: Optional[str] = ""
    is_walk_in: bool = True
    notes: Optional[str] = ""
    booked_by: Optional[str] = "Reception"


class AppointmentStatusPayload(BaseModel):
    status: str


def _fetch_doctor_schedule_data(conn, doctor_id: int, range_start: datetime, range_end: datetime):
    blocks = conn.execute(
        text("""
            SELECT id, doctor_id, title, block_type, start_utc, end_utc, slot_minutes, notes
            FROM doctor_schedule_blocks
            WHERE doctor_id = :doc_id
              AND end_utc > :r_start
              AND start_utc < :r_end
            ORDER BY start_utc ASC
        """),
        {"doc_id": doctor_id, "r_start": range_start, "r_end": range_end},
    ).fetchall()

    appts = conn.execute(
        text("""
            SELECT
                a.id,
                a.doctor_id,
                d.full_name AS doctor_name,
                a.patient_id,
                COALESCE(p.full_name, a.patient_name, 'Walk-in Patient') AS patient_name,
                COALESCE(a.patient_phone, '') AS patient_phone,
                COALESCE(a.is_walk_in, FALSE) AS is_walk_in,
                a.appointment_time,
                COALESCE(a.duration_minutes, 30) AS duration_minutes,
                COALESCE(a.end_time, a.appointment_time + (COALESCE(a.duration_minutes, 30) * INTERVAL '1 minute')) AS end_time,
                COALESCE(a.status, 'Scheduled') AS status,
                COALESCE(a.notes, '') AS notes,
                COALESCE(a.booked_by, '') AS booked_by
            FROM appointments a
            LEFT JOIN users p ON a.patient_id = p.id
            LEFT JOIN users d ON a.doctor_id = d.id
            WHERE a.doctor_id = :doc_id
              AND COALESCE(a.status, 'Scheduled') != 'Cancelled'
              AND COALESCE(a.end_time, a.appointment_time + (COALESCE(a.duration_minutes, 30) * INTERVAL '1 minute')) > :r_start
              AND a.appointment_time < :r_end
            ORDER BY a.appointment_time ASC
        """),
        {"doc_id": doctor_id, "r_start": range_start, "r_end": range_end},
    ).fetchall()

    return {
        "blocks": [
            {
                "id": b.id,
                "doctor_id": b.doctor_id,
                "title": b.title,
                "block_type": b.block_type,
                "start_utc": _to_utc_iso(b.start_utc),
                "end_utc": _to_utc_iso(b.end_utc),
                "slot_minutes": b.slot_minutes,
                "notes": b.notes or "",
            }
            for b in blocks
        ],
        "appointments": [
            {
                "id": a.id,
                "doctor_id": a.doctor_id,
                "doctor_name": a.doctor_name or "",
                "patient_id": a.patient_id,
                "patient_name": a.patient_name,
                "patient_phone": a.patient_phone,
                "is_walk_in": bool(a.is_walk_in),
                "start_utc": _to_utc_iso(a.appointment_time),
                "end_utc": _to_utc_iso(a.end_time),
                "duration_minutes": a.duration_minutes,
                "status": a.status,
                "notes": a.notes,
                "booked_by": a.booked_by,
            }
            for a in appts
        ],
    }


def _resolve_utc_range(date: Optional[str], start_utc: Optional[str], end_utc: Optional[str]):
    if start_utc and end_utc:
        return _parse_utc(start_utc), _parse_utc(end_utc)
    if date:
        day_start = datetime.strptime(date, "%Y-%m-%d").replace(tzinfo=timezone.utc)
        return day_start, day_start + timedelta(days=1)
    now = datetime.now(timezone.utc)
    day_start = now.replace(hour=0, minute=0, second=0, microsecond=0)
    return day_start, day_start + timedelta(days=1)


@app.get("/universal-time")
def get_universal_time():
    return {"utc_now": _to_utc_iso(datetime.now(timezone.utc))}


@app.get("/doctors/{doctor_id}/schedule")
def get_doctor_schedule(
    doctor_id: int,
    date: Optional[str] = Query(None, description="UTC date YYYY-MM-DD"),
    start_utc: Optional[str] = Query(None),
    end_utc: Optional[str] = Query(None),
):
    range_start, range_end = _resolve_utc_range(date, start_utc, end_utc)
    with engine.connect() as conn:
        data = _fetch_doctor_schedule_data(conn, doctor_id, range_start, range_end)
    return {
        "doctor_id": doctor_id,
        "range_start_utc": _to_utc_iso(range_start),
        "range_end_utc": _to_utc_iso(range_end),
        **data,
    }


@app.post("/doctors/{doctor_id}/schedule")
def create_schedule_block(doctor_id: int, payload: ScheduleBlockPayload):
    start_dt = _parse_utc(payload.start_utc)
    end_dt = _parse_utc(payload.end_utc)
    if end_dt <= start_dt:
        raise HTTPException(status_code=400, detail="end_utc must be after start_utc")
    if payload.slot_minutes < 1 or payload.slot_minutes > 480:
        raise HTTPException(status_code=400, detail="slot_minutes must be between 1 and 480")

    with engine.connect() as conn:
        row = conn.execute(
            text("""
                INSERT INTO doctor_schedule_blocks
                    (doctor_id, title, block_type, start_utc, end_utc, slot_minutes, notes)
                VALUES
                    (:doc_id, :title, :block_type, :start_utc, :end_utc, :slot_minutes, :notes)
                RETURNING id, doctor_id, title, block_type, start_utc, end_utc, slot_minutes, notes
            """),
            {
                "doc_id": doctor_id,
                "title": payload.title.strip() or "Available",
                "block_type": payload.block_type.strip().lower(),
                "start_utc": start_dt,
                "end_utc": end_dt,
                "slot_minutes": payload.slot_minutes,
                "notes": payload.notes or "",
            },
        ).fetchone()
        conn.commit()

    return {
        "id": row.id,
        "doctor_id": row.doctor_id,
        "title": row.title,
        "block_type": row.block_type,
        "start_utc": _to_utc_iso(row.start_utc),
        "end_utc": _to_utc_iso(row.end_utc),
        "slot_minutes": row.slot_minutes,
        "notes": row.notes or "",
    }


@app.put("/doctors/schedule/{block_id}")
def update_schedule_block(block_id: int, payload: ScheduleBlockPayload):
    start_dt = _parse_utc(payload.start_utc)
    end_dt = _parse_utc(payload.end_utc)
    if end_dt <= start_dt:
        raise HTTPException(status_code=400, detail="end_utc must be after start_utc")

    with engine.connect() as conn:
        row = conn.execute(
            text("""
                UPDATE doctor_schedule_blocks
                SET title = :title,
                    block_type = :block_type,
                    start_utc = :start_utc,
                    end_utc = :end_utc,
                    slot_minutes = :slot_minutes,
                    notes = :notes
                WHERE id = :id
                RETURNING id, doctor_id, title, block_type, start_utc, end_utc, slot_minutes, notes
            """),
            {
                "id": block_id,
                "title": payload.title.strip() or "Available",
                "block_type": payload.block_type.strip().lower(),
                "start_utc": start_dt,
                "end_utc": end_dt,
                "slot_minutes": payload.slot_minutes,
                "notes": payload.notes or "",
            },
        ).fetchone()
        conn.commit()

    if not row:
        raise HTTPException(status_code=404, detail="Schedule block not found")

    return {
        "id": row.id,
        "doctor_id": row.doctor_id,
        "title": row.title,
        "block_type": row.block_type,
        "start_utc": _to_utc_iso(row.start_utc),
        "end_utc": _to_utc_iso(row.end_utc),
        "slot_minutes": row.slot_minutes,
        "notes": row.notes or "",
    }


@app.delete("/doctors/schedule/{block_id}")
def delete_schedule_block(block_id: int):
    with engine.connect() as conn:
        result = conn.execute(
            text("DELETE FROM doctor_schedule_blocks WHERE id = :id"),
            {"id": block_id},
        )
        conn.commit()
    if result.rowcount == 0:
        raise HTTPException(status_code=404, detail="Schedule block not found")
    return {"success": True}


@app.post("/doctors/{doctor_id}/schedule/bulk")
def create_bulk_schedule_blocks(doctor_id: int, payload: BulkScheduleBlockPayload):
    if payload.slot_minutes < 1 or payload.slot_minutes > 480:
        raise HTTPException(status_code=400, detail="slot_minutes must be between 1 and 480")

    try:
        s_date = datetime.strptime(payload.start_date, "%Y-%m-%d").date()
        e_date = datetime.strptime(payload.end_date, "%Y-%m-%d").date()
        sh, sm = map(int, payload.start_hhmm.split(":"))
        eh, em = map(int, payload.end_hhmm.split(":"))
    except ValueError:
        raise HTTPException(status_code=400, detail="Invalid date or time format")

    if e_date < s_date:
        raise HTTPException(status_code=400, detail="end_date must be on or after start_date")
    if (e_date - s_date).days > 365:
        raise HTTPException(status_code=400, detail="Maximum repeat span is 365 days")
    if (eh, em) <= (sh, sm):
        raise HTTPException(status_code=400, detail="end_hhmm must be after start_hhmm")

    mode = payload.repeat_mode.strip().lower()
    custom_days = set(payload.weekdays or [])

    target_dates = []
    cur = s_date
    day_index = 0
    while cur <= e_date:
        wd = cur.weekday()  # 0=Mon .. 6=Sun
        include = False
        if mode == "single":
            include = (day_index == 0)
        elif mode == "daily":
            include = True
        elif mode == "weekdays":
            include = wd < 5
        elif mode == "except_sunday":
            include = wd != 6
        elif mode == "alternate":
            include = (day_index % 2 == 0)
        elif mode == "custom":
            include = wd in custom_days
        if include:
            target_dates.append(cur)
        cur += timedelta(days=1)
        day_index += 1

    if not target_dates:
        raise HTTPException(status_code=400, detail="No dates matched the selected repeat pattern")

    created = []
    with engine.connect() as conn:
        for d in target_dates:
            start_dt = datetime(d.year, d.month, d.day, sh, sm, tzinfo=timezone.utc)
            end_dt = datetime(d.year, d.month, d.day, eh, em, tzinfo=timezone.utc)
            row = conn.execute(
                text("""
                    INSERT INTO doctor_schedule_blocks
                        (doctor_id, title, block_type, start_utc, end_utc, slot_minutes, notes)
                    VALUES
                        (:doc_id, :title, :block_type, :start_utc, :end_utc, :slot_minutes, :notes)
                    RETURNING id, doctor_id, title, block_type, start_utc, end_utc, slot_minutes, notes
                """),
                {
                    "doc_id": doctor_id,
                    "title": payload.title.strip() or "Consultation Hours",
                    "block_type": payload.block_type.strip().lower(),
                    "start_utc": start_dt,
                    "end_utc": end_dt,
                    "slot_minutes": payload.slot_minutes,
                    "notes": payload.notes or "",
                },
            ).fetchone()
            created.append({
                "id": row.id,
                "doctor_id": row.doctor_id,
                "title": row.title,
                "block_type": row.block_type,
                "start_utc": _to_utc_iso(row.start_utc),
                "end_utc": _to_utc_iso(row.end_utc),
                "slot_minutes": row.slot_minutes,
                "notes": row.notes or "",
            })
        conn.commit()

    return {"created_count": len(created), "blocks": created}


@app.get("/doctors/{doctor_id}/public-schedule")
def get_doctor_public_schedule(doctor_id: int):
    """Public-safe consultation timings only (block_type = 'available') with doctor notes."""
    now_utc = datetime.now(timezone.utc)
    day_floor = now_utc.replace(hour=0, minute=0, second=0, microsecond=0)
    with engine.connect() as conn:
        rows = conn.execute(
            text("""
                SELECT id, doctor_id, title, block_type, start_utc, end_utc, slot_minutes, notes
                FROM doctor_schedule_blocks
                WHERE doctor_id = :doc_id
                  AND block_type = 'available'
                  AND end_utc >= :day_floor
                ORDER BY start_utc ASC
                LIMIT 100
            """),
            {"doc_id": doctor_id, "day_floor": day_floor},
        ).fetchall()

    return [
        {
            "id": r.id,
            "doctor_id": r.doctor_id,
            "title": r.title,
            "block_type": r.block_type,
            "start_utc": _to_utc_iso(r.start_utc),
            "end_utc": _to_utc_iso(r.end_utc),
            "slot_minutes": r.slot_minutes,
            "notes": r.notes or "",
        }
        for r in rows
    ]


@app.get("/reception/availability")
def get_reception_availability(
    date: Optional[str] = Query(None, description="UTC date YYYY-MM-DD"),
    doctor_id: Optional[int] = Query(None),
):
    range_start, range_end = _resolve_utc_range(date, None, None)

    with engine.connect() as conn:
        doc_query = """
            SELECT id, full_name, designation, department, specialization
            FROM users
            WHERE (primary_role = 'Doctor' OR role = 'Doctor')
        """
        params: Dict[str, Any] = {}
        if doctor_id is not None:
            doc_query += " AND id = :doc_id"
            params["doc_id"] = doctor_id
        doc_query += " ORDER BY full_name ASC"

        doctors = conn.execute(text(doc_query), params).fetchall()
        results = []
        for doc in doctors:
            schedule = _fetch_doctor_schedule_data(conn, doc.id, range_start, range_end)
            results.append({
                "doctor_id": doc.id,
                "full_name": doc.full_name or "",
                "designation": doc.designation or "",
                "department": doc.department or "",
                "specialization": doc.specialization or "",
                **schedule,
            })

    return {
        "utc_now": _to_utc_iso(datetime.now(timezone.utc)),
        "date": range_start.strftime("%Y-%m-%d"),
        "doctors": results,
    }


@app.post("/appointments/book")
def book_appointment(payload: BookAppointmentPayload):
    if payload.duration_minutes < 1 or payload.duration_minutes > 480:
        raise HTTPException(status_code=400, detail="duration_minutes must be between 1 and 480")
    if payload.patient_id is None and not (payload.patient_name and payload.patient_name.strip()):
        raise HTTPException(status_code=400, detail="Provide either patient_id or patient_name for walk-in")

    start_dt = _parse_utc(payload.start_utc)
    end_dt = start_dt + timedelta(minutes=payload.duration_minutes)

    with engine.connect() as conn:
        # Check overlapping active appointments for this doctor
        appt_conflict = conn.execute(
            text("""
                SELECT id, appointment_time,
                       COALESCE(end_time, appointment_time + (COALESCE(duration_minutes, 30) * INTERVAL '1 minute')) AS end_time
                FROM appointments
                WHERE doctor_id = :doc_id
                  AND COALESCE(status, 'Scheduled') != 'Cancelled'
                  AND COALESCE(end_time, appointment_time + (COALESCE(duration_minutes, 30) * INTERVAL '1 minute')) > :start_dt
                  AND appointment_time < :end_dt
                LIMIT 1
            """),
            {"doc_id": payload.doctor_id, "start_dt": start_dt, "end_dt": end_dt},
        ).fetchone()
        if appt_conflict:
            raise HTTPException(
                status_code=409,
                detail="Doctor already has an overlapping appointment during this universal time slot.",
            )

        # Check overlapping busy/break/surgery/rounds blocks
        busy_conflict = conn.execute(
            text("""
                SELECT title, block_type
                FROM doctor_schedule_blocks
                WHERE doctor_id = :doc_id
                  AND block_type != 'available'
                  AND end_utc > :start_dt
                  AND start_utc < :end_dt
                LIMIT 1
            """),
            {"doc_id": payload.doctor_id, "start_dt": start_dt, "end_dt": end_dt},
        ).fetchone()
        if busy_conflict:
            raise HTTPException(
                status_code=409,
                detail=f"Doctor is marked '{busy_conflict.title}' ({busy_conflict.block_type}) during this time.",
            )

        row = conn.execute(
            text("""
                INSERT INTO appointments
                    (patient_id, doctor_id, appointment_time, end_time, duration_minutes,
                     status, notes, patient_name, patient_phone, is_walk_in, booked_by)
                VALUES
                    (:patient_id, :doctor_id, :start_dt, :end_dt, :duration_minutes,
                     'Scheduled', :notes, :patient_name, :patient_phone, :is_walk_in, :booked_by)
                RETURNING id
            """),
            {
                "patient_id": payload.patient_id,
                "doctor_id": payload.doctor_id,
                "start_dt": start_dt,
                "end_dt": end_dt,
                "duration_minutes": payload.duration_minutes,
                "notes": payload.notes or "",
                "patient_name": payload.patient_name.strip() if payload.patient_name else None,
                "patient_phone": (payload.patient_phone or "").strip(),
                "is_walk_in": payload.is_walk_in,
                "booked_by": payload.booked_by or "Reception",
            },
        ).fetchone()
        conn.commit()

    return {
        "success": True,
        "id": row.id,
        "doctor_id": payload.doctor_id,
        "start_utc": _to_utc_iso(start_dt),
        "end_utc": _to_utc_iso(end_dt),
        "duration_minutes": payload.duration_minutes,
    }


@app.patch("/appointments/{appointment_id}/status")
def update_appointment_status(appointment_id: int, payload: AppointmentStatusPayload):
    with engine.connect() as conn:
        result = conn.execute(
            text("UPDATE appointments SET status = :status WHERE id = :id"),
            {"id": appointment_id, "status": payload.status},
        )
        conn.commit()
    if result.rowcount == 0:
        raise HTTPException(status_code=404, detail="Appointment not found")
    return {"success": True, "status": payload.status}