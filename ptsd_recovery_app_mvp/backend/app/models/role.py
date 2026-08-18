from enum import Enum


class UserRole(str, Enum):
    PATIENT = "patient"
    THERAPIST = "therapist"
    ATTENDANT = "attendant"
    ADMIN = "admin"