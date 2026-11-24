from typing import List

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

import models
import schemas
from database import get_db

import keys as auth

router = APIRouter(prefix="/favorites", tags=["favorites"])


@router.get("/", response_model=schemas.FavoriteNamesOut)
def list_favorites(
    db: Session = Depends(get_db),
    current_user:models.User = Depends(auth.get_current_user),
    ):
    rows = db.query(models.Favorite).filter(models.Favorite.user_id == current_user.id).all()
    return {"favorite_names": [r.drink_name for r in rows]}

@router.post("/{drink_name}", response_model=schemas.FavoriteNamesOut)
def add_favorite(
    drink_name: str, 
    db: Session = Depends(get_db),
    current_user : models.User = Depends(auth.get_current_user),
    ):
    exists = (
        db.query(models.Favorite)
        .filter(models.Favorite.user_id == current_user.id, models.Favorite.drink_name == drink_name)
        .first()
    )
    if not exists:
        db.add(models.Favorite(user_id=current_user.id, drink_name=drink_name))
        db.commit()
    return list_favorites(db, current_user)


@router.delete("/{drink_name}", response_model=schemas.FavoriteNamesOut)
def remove_favorite(drink_name: str, db: Session = Depends(get_db),current_user:models.User = Depends(auth.get_current_user)):
    db.query(models.Favorite).filter(
        models.Favorite.user_id == current_user.id,
        models.Favorite.drink_name == drink_name
    ).delete()
    db.commit()
    return list_favorites(db,current_user)
    
   