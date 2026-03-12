import re
from django.core.exceptions import ValidationError

def validate_password(password):
    if len(password) < 4 or len(password) > 10:
        raise ValidationError("La contraseña debe tener entre 4 y 10 caracteres.")
    if not re.search(r'[A-Z]', password):
        raise ValidationError("La contraseña debe tener al menos una letra mayúscula.")
    if not re.search(r'[a-z]', password):
        raise ValidationError("La contraseña debe tener al menos una letra minúscula.")
    if not re.search(r'[0-9]', password):
        raise ValidationError("La contraseña debe tener al menos un número.")
    if not re.search(r'[!@#$%^&*(),.?":{}|<>]', password):
        raise ValidationError("La contraseña debe tener al menos un carácter especial.")
