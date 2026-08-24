from app.core.base import Base
from app.core.database import engine
from app.models.assessment_input import AssessmentInput
from app.models.assigned_activity import AssignedActivity
from app.models.attendant import Attendant
from app.models.attendant_invite import AttendantInvite
from app.models.cluster_severity_score import ClusterSeverityScore
from app.models.content_cluster_target import ContentClusterTarget
from app.models.content_dismissal import ContentDismissal
from app.models.content_interaction import ContentInteraction
from app.models.content_trigger_tag import ContentTriggerTag
from app.models.daily_activity_selection import DailyActivitySelection
from app.models.guidance_dismissal import GuidanceDismissal
from app.models.patient import Patient
from app.models.patient_attendant import PatientAttendant
from app.models.patient_therapist import PatientTherapist
from app.models.ptsd_assessment import PTSDAssessment
from app.models.ptsd_cluster import PTSDCluster
from app.models.recovery_content import RecoveryContent
from app.models.therapist import Therapist
from app.models.trigger_profile import TriggerProfile
from app.models.user import User


Base.metadata.create_all(bind=engine)

print("Database tables created successfully.")