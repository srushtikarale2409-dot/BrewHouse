from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

import models
import schemas
from database import get_db
import keys as auth

router = APIRouter(prefix="/auth", tags=["auth"])


#No need token retuen every user
@router.get("/users", response_model=list[schemas.UserBasicOut])
def list_users(db: Session = Depends(get_db)):
    return db.query(models.User).all()


@router.post(
    "/register",
    response_model=schemas.LoginResponse,
    status_code=status.HTTP_201_CREATED
)
def register(
    user_in: schemas.UserRegister,
    db: Session = Depends(get_db)
):
    print("Register start")

    existing = db.query(models.User).filter(
        models.User.email == user_in.email
    ).first()

    if existing:
        raise HTTPException(
            status_code=400,
            detail="Email already registered"
        )

    user = models.User(
        name=user_in.name,
        email=user_in.email,
        password=auth.hash_password(user_in.password),

        phone=auth.encrypt_jwe(user_in.phone) if user_in.phone else None,

        address=user_in.address,
    )

    print("Before Adding", user)

    db.add(user)
    db.commit()
    db.refresh(user)

    print("After Adding", user)

    access_token = auth.create_access_token(
        data={"sub": str(user.id)}
    )

    return {
        "access_token": access_token,
        "token_type": "bearer",
        "user": {
            "id": user.id,
            "name": user.name,
            "email": user.email,
            "phone": auth.decrypt_jwe(user.phone) if user.phone else None,
            "address": user.address,
            "created_at": user.created_at,
            "updated_at": user.updated_at,
        }
    }


@router.post("/login", response_model=schemas.LoginResponse)
def login(credentials: schemas.UserLogin, db: Session = Depends(get_db)):
    user = auth.authenticate_user(db, credentials.email, credentials.password)

    if not user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password"
        )

    access_token = auth.create_access_token(data={"sub": str(user.id)})

    return {
        "user": {
            "id": user.id,
            "name": user.name,
            "email": user.email,
            "phone": auth.decrypt_jwe(user.phone) if user.phone else None,
            "address": user.address,
            "created_at": user.created_at,
            "updated_at": user.updated_at,
        },
        "access_token": access_token,
        "token_type": "bearer",
    }

#who am I right now needs token and return one user 
@router.get("/me", response_model=schemas.UserOut)
def read_current_user(
    current_user: models.User = Depends(auth.get_current_user)
):
    return {
        "id": current_user.id,
        "name": current_user.name,
        "email": current_user.email,

        # Decrypt before sending to Flutter
        "phone": (
            auth.decrypt_jwe(current_user.phone)
            if current_user.phone
            else None
        ),

        "address": current_user.address,
        "created_at": current_user.created_at,
        "updated_at": current_user.updated_at,
    }


@router.put("/me", response_model=schemas.UserOut)
def update_current_user(
    user_update: schemas.UserUpdate,
    db: Session = Depends(get_db),
    current_user: models.User = Depends(auth.get_current_user),
):
    updates = user_update.model_dump(exclude_unset=True)

    # Encrypt phone only when it is being updated
    if "phone" in updates and updates["phone"]:
        updates["phone"] = auth.encrypt_jwe(updates["phone"])

    # Update all fields
    for field, value in updates.items():
        setattr(current_user, field, value)

    db.commit()
    db.refresh(current_user)

    # Decrypt phone before returning to Flutter
    return {
        "id": current_user.id,
        "name": current_user.name,
        "email": current_user.email,
        "phone": (
            auth.decrypt_jwe(current_user.phone)
            if current_user.phone
            else None
        ),
        "address": current_user.address,
        "created_at": current_user.created_at,
        "updated_at": current_user.updated_at,
    }