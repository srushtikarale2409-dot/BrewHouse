import uuid

from sqlalchemy import (
    Boolean,
    CheckConstraint,
    Column,
    Integer,
    DateTime,
    Float,
    ForeignKey,
    Integer,
    String,
)
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func

from database import Base

#Give me a new, practically unique random ID
def gen_uuid() -> str:
    return str(uuid.uuid4())
#print(gen_uuid())
#print(gen_uuid())

class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True)
    name = Column(String,nullable=False)
    email = Column(String,unique=True,nullable=False)
    password = Column(String,nullable=False)
    phone =  Column(String(2000), nullable=True)
    address = Column(String,default="")
    created_at = Column(DateTime, server_default=func.now())
    updated_at = Column(DateTime, onupdate=func.now())
    cart_items = relationship("CartItem", back_populates="owner")
    orders = relationship("Order", back_populates="owner")
    favorites = relationship("Favorite",back_populates="owner")

    def __repr__(self):
        return f"<User(id={self.id}, name={self.name}, email={self.email},phone={self.phone},address={self.address},created_at={self.created_at},updated_at={self.updated_at})>"



    
class Drink(Base):
   
    __tablename__ = "drinks"

    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, nullable=False, unique=True)
    price_value = Column(Float, nullable=False)  # e.g. 450.0
    image = Column(String, nullable=False)        # e.g. 'assets/images/caramel_latte.jpg'
    category = Column(Integer, nullable=False, default=0)

class Favorite(Base):
    __tablename__ = "favorites"
    id = Column(Integer, primary_key=True)
    user_id = Column(Integer, ForeignKey("users.id"),nullable=False)
    drink_name = Column(String,nullable=False)
    owner = relationship("User", back_populates="favorites")

class CartItem(Base):
    __tablename__ = "cart_items"
    id = Column(Integer, primary_key=True)
    user_id = Column(Integer, ForeignKey("users.id"),nullable=False)
    name = Column(String,nullable=False)
    quantity = Column(Integer,default = 1)
    size = Column(String,nullable=False)
    milk = Column(String,nullable=False)
    extra_shot = Column(Boolean,nullable=False)
    price = Column(Float,nullable=False)
    owner = relationship("User", back_populates="cart_items")
    image_path = Column(String,nullable=False)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    


class Order(Base):
    __tablename__ = "orders"
    id = Column(String, primary_key=True, default=gen_uuid)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    total = Column(Float, nullable=False)
    payment_method = Column(String, default="Cash")
    placed_at = Column(DateTime(timezone=True), server_default=func.now())

    owner = relationship("User", back_populates="orders")
    items = relationship("OrderItem", back_populates="order", cascade="all, delete-orphan")

class OrderItem(Base):
    __tablename__ = "order_items"
    id = Column(Integer, primary_key=True, index=True)
    order_id = Column(String, ForeignKey("orders.id"), nullable=False)
    name = Column(String, nullable=False)
    image_path = Column(String, nullable=False)
    size = Column(String, nullable=False)
    milk = Column(String, nullable=False)
    extra_shot = Column(Boolean, default=False)
    price = Column(Float, nullable=False)
    quantity = Column(Integer, default=1)

    order = relationship("Order", back_populates="items")

