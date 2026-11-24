from typing import List

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

import keys as auth
import models
import schemas
from database import get_db

router = APIRouter(prefix="/drinks", tags=["drinks"])


@router.get("/", response_model=List[schemas.DrinkOut])
def list_drinks(db: Session = Depends(get_db)):
    return db.query(models.Drink).all()

