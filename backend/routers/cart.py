from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
import models
import schemas
import keys as auth
from database import get_db
router = APIRouter(prefix="/cart", tags=["cart"])

# Give me all the cart items.
@router.get("/", response_model=list[schemas.CartItemOut])
def get_cart(
    db: Session = Depends(get_db),
    current_user:models.User = Depends(auth.get_current_user),
):
    return db.query(models.CartItem).filter(models.CartItem.user_id == current_user.id).all()


@router.post("/", response_model=schemas.CartItemOut, status_code=status.HTTP_201_CREATED)
def add_to_cart(
    item_in: schemas.CartItemCreate,
    db: Session = Depends(get_db),
    current_user: models.User = Depends(auth.get_current_user),):

    item = models.CartItem(**item_in.model_dump(),user_id = current_user.id)
    db.add(item)
    db.commit()
    db.refresh(item)
    return item



@router.put("/{item_id}", response_model=schemas.CartItemOut)
def update_cart_item(
    item_id: int, 
    update: schemas.CartItemUpdate, 
    db: Session = Depends(get_db),
    current_user : models.User = Depends(auth.get_current_user),
    ):
    item = _get_owned_item_or_404(db, item_id, current_user.id)
    if update.quantity < 1 :
        raise HTTPException(
            status_code = status.HTTP_400_BAD_REQUEST,
            detail =" Quantity must atleast  1"
        )
    item.quantity = update.quantity
    db.commit
    db.refresh(item)
    return item 
    


@router.delete("/", status_code=status.HTTP_204_NO_CONTENT)
def clear_cart(
    db: Session = Depends(get_db),
    current_user: models.User = Depends(auth.get_current_user),
):
    # Backs CartProvider.clearCart() — called both by the "Clear" button on
    # CartPage AND automatically after a successful checkout
    # (checkout_page.dart -> await cart.clearCart()).
    db.query(models.CartItem).filter(models.CartItem.user_id == current_user.id).delete()
    db.commit()
    return None


def _get_owned_item_or_404(db: Session, item_id: int, owner_id: int) -> models.CartItem:
    item = (
        db.query(models.CartItem)
        .filter(models.CartItem.id == item_id, models.CartItem.user_id == owner_id)
        .first()
    )
    if not item:
        raise HTTPException(status_code=404, detail="Cart item not found")
    return item
