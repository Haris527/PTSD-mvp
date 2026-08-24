import smtplib
from email.mime.text import MIMEText

from app.core.config import SMTP_APP_PASSWORD, SMTP_EMAIL


def send_reset_code_email(
    to_email: str,
    code: str,
) -> None:
    subject = "PTSD Recovery App - Password Reset Code"

    body = (
        f"Your password reset code is: {code}\n\n"
        f"This code will expire in 15 minutes.\n\n"
        f"If you did not request a password reset, please ignore this email."
    )

    message = MIMEText(body)
    message["Subject"] = subject
    message["From"] = SMTP_EMAIL
    message["To"] = to_email

    with smtplib.SMTP("smtp.gmail.com", 587) as server:
        server.starttls()
        server.login(SMTP_EMAIL, SMTP_APP_PASSWORD)
        server.sendmail(
            SMTP_EMAIL,
            to_email,
            message.as_string(),
        )

def send_attendant_invite_email(
    to_email: str,
    code: str,
    patient_name: str,
) -> None:
    subject = "PTSD Recovery App - You've Been Invited"

    body = (
        f"{patient_name} has invited you to be their attendant on the "
        f"PTSD Recovery App.\n\n"
        f"As an attendant, you'll be able to see how they're doing with "
        f"their recovery activities and be there for extra support.\n\n"
        f"To join, open the app, go to \"Join as Attendant\", and enter "
        f"this code:\n\n"
        f"{code}\n\n"
        f"This code expires in 7 days.\n\n"
        f"If you weren't expecting this invitation, you can safely "
        f"ignore this email."
    )

    message = MIMEText(body)
    message["Subject"] = subject
    message["From"] = SMTP_EMAIL
    message["To"] = to_email

    with smtplib.SMTP("smtp.gmail.com", 587) as server:
        server.starttls()
        server.login(SMTP_EMAIL, SMTP_APP_PASSWORD)
        server.sendmail(
            SMTP_EMAIL,
            to_email,
            message.as_string(),
        )