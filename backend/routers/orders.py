from sqlalchemy.sql.functions import current_user
from typing import List

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session, joinedload

import models
import schemas
from database import get_db
import keys as auth

router = APIRouter(prefix="/orders", tags=["orders"])


@router.get("/", response_model=List[schemas.OrderOut])
def list_orders(
    db: Session = Depends(get_db),
    current_user : models.User = Depends(auth.get_current_user),
    ):
    return (
        db.query(models.Order)
        
        .filter(models.Order.user_id == current_user.id)
        .order_by(models.Order.placed_at.desc())
        .all()
    )


@router.post("/", response_model=schemas.OrderOut,status_code= 201)
def place_order(
    order_in: schemas.OrderCreate, 
    db: Session = Depends(get_db),
    current_user : models.User = Depends(auth.get_current_user),
    ):
    order = models.Order(
        user_id = current_user.id ,
        total=order_in.total,
        payment_method=order_in.payment_method,
        #status="Placed"
        )
    db.add(order)
    db.flush()

    for item in order_in.items:
        db.add(models.OrderItem(order_id=order.id, **item.model_dump()))



    db.commit()
    db.refresh(order)
    return order