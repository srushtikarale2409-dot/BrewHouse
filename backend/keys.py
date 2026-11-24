import os
from datetime import datetime, timedelta, timezone

from dotenv import load_dotenv
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from jose import JWTError, jwt
from passlib.context import CryptContext
from sqlalchemy.orm import Session
from jwcrypto import jwe, jwk

import models
from database import get_db


load_dotenv()


# JWT Configuration
SECRET_KEY = os.getenv("SECRET_KEY", "srushti")
ALGORITHM = os.getenv("ALGORITHM", "HS256")

ACCESS_TOKEN_EXPIRE_MINUTES = int(
    os.getenv("ACCESS_TOKEN_EXPIRE_MINUTES", 1440)
)


# RSA Key Paths
PUBLIC_KEY_PATH = os.getenv(
    "PUBLIC_KEY_PATH",
    "keys/public.pem"
)

PRIVATE_KEY_PATH = os.getenv(
    "PRIVATE_KEY_PATH",
    "keys/private.pem"
)


# Load Public Key
with open(PUBLIC_KEY_PATH, "rb") as f:
    PUBLIC_KEY = jwk.JWK.from_pem(f.read())


# Load Private Key
with open(PRIVATE_KEY_PATH, "rb") as f:
    PRIVATE_KEY = jwk.JWK.from_pem(f.read())


# Password Hashing
pwd_context = CryptContext(
    schemes=["bcrypt"],
    deprecated="auto"
)


# Bearer Authentication
http_bearer = HTTPBearer(auto_error=False)


# -----------------------------------
# Password Functions
# -----------------------------------

def verify_password(
    plain_password: str,
    hashed_password: str
) -> bool:

    return pwd_context.verify(
        plain_password,
        hashed_password
    )


def hash_password(password: str) -> str:

    return pwd_context.hash(password)


# -----------------------------------
# Encrypt JWT using JWE
# -----------------------------------

def encrypt_jwe(signed_jwt: str) -> str:

    token = jwe.JWE(
        signed_jwt.encode("utf-8"),
        protected={
            "alg": "RSA-OAEP-256",
            "enc": "A256GCM"
        }
    )

    token.add_recipient(PUBLIC_KEY)

    encrypted_token = token.serialize(compact=True)

    return encrypted_token


# -----------------------------------
# Decrypt JWE
# -----------------------------------

def decrypt_jwe(encrypted_token: str) -> str:

    token = jwe.JWE()

    token.deserialize(encrypted_token)

    token.decrypt(PRIVATE_KEY)

    payload = token.payload

    if isinstance(payload, bytes):
        payload = payload.decode("utf-8")

    return payload


# -----------------------------------
# Create Access Token
# -----------------------------------

def create_access_token(
    data: dict,
    expires_delta: timedelta | None = None
) -> str:

    print("\nTOKEN CREAT")

    to_encode = data.copy()

    expire = datetime.now(timezone.utc) + (
        expires_delta
        or timedelta(
            minutes=ACCESS_TOKEN_EXPIRE_MINUTES
        )
    )

    to_encode.update({
        "exp": expire
    })

    print("Creating signed JWT...")

    # Step 1: Create normal signed JWT
    signed_jwt = jwt.encode(
        to_encode,
        SECRET_KEY,
        algorithm=ALGORITHM
    )

    print("JWT created successfully")

    
    

    print("Encrypting JWT using JWE...")

    # Step 2: Encrypt JWT
    encrypted_token = encrypt_jwe(
        signed_jwt
    )
    print("Signed Token:", signed_jwt)
    print("Encrypted Token:", encrypted_token)

    

   

  

    return encrypted_token


# -----------------------------------
# Authenticate User
# -----------------------------------

def authenticate_user(
    db: Session,
    email: str,
    password: str
) -> models.User | None:

    print("Checking user:", email)

    user = (
        db.query(models.User)
        .filter(
            models.User.email == email
        )
        .first()
    )

    if not user:

        print("User not found")

        return None

    print("User found")

    if not verify_password(
        password,
        user.password
    ):

        print("Invalid password")

        return None

    print("Password verified successfully")

    return user


# -----------------------------------
# Get Current User
# -----------------------------------

async def get_current_user(

    credentials:
    HTTPAuthorizationCredentials | None
    = Depends(http_bearer),

    db: Session = Depends(get_db)

) -> models.User:

    credentials_exception = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Could not validate credentials",
        headers={
            "WWW-Authenticate": "Bearer"
        },
    )


    if not credentials:

        print("No authorization token received")

        raise credentials_exception


    # This is the encrypted JWE token
    encrypted_token = credentials.credentials


    try:

        print("\n========== TOKEN VALIDATION ==========")



        # Step 1: Decrypt JWE
        print("Decrypting JWE...")

        signed_jwt = decrypt_jwe(
            encrypted_token
        )

        print("JWE decrypted successfully")

        print(
            "Signed JWT preview:",
            signed_jwt[:30] + "..."
        )


        # Step 2: Decode and verify JWT
        print("Decoding JWT...")

        payload = jwt.decode(
            signed_jwt,
            SECRET_KEY,
            algorithms=[ALGORITHM]
        )


        print("JWT verified successfully")


        # Step 3: Get User ID
        user_id = payload.get("sub")


        if not user_id:

            print("User ID not found in token")

            raise credentials_exception


        print(
            "Authenticated User ID:",
            user_id
        )

        print(
            "======================================\n"
        )


    except JWTError as e:

        print("JWT Error:", str(e))

        raise credentials_exception


    except Exception as e:

        print("Token Error:", str(e))

        raise credentials_exception


    # Get user from database
    user = (
        db.query(models.User)
        .filter(
            models.User.id == int(user_id)
        )
        .first()
    )


    if not user:

        print(
            "User not found in database"
        )

        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid authentication credentials",
            headers={
                "WWW-Authenticate": "Bearer"
            },
        )


    print(
        f"Current user authenticated: {user.id}"
    )

    return user