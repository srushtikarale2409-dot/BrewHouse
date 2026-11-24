from datetime import datetime
from pydantic import BaseModel, EmailStr, ConfigDict, computed_field


# ---------- Auth / User ----------

class UserRegister(BaseModel):
    name: str
    email: EmailStr
    password: str
    phone: str | None = None
    address: str | None = None


class UserLogin(BaseModel):
    email: EmailStr
    password: str


class UserOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    name: str
    email: EmailStr
    phone: str | None = None
    address: str | None = None


#when we need only name and email while we click on switch
# No need token retuen every user
class UserBasicOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    name: str
    email: EmailStr

class LoginResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user: UserOut


class UserUpdate(BaseModel):
    name: str | None = None
    email: EmailStr | None = None
    phone: str | None = None
    address: str | None = None


# ---------- Drink (menu) ----------

class DrinkOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    name: str
    price_value: float
    image: str
    category: int

    @computed_field
    @property
    def price(self) -> str:
        return f"{self.price_value:.2f}"


# ---------- Favorites ----------

class FavoriteNamesOut(BaseModel):
    favorite_names: list[str]


# ---------- Cart ----------

class CartItemCreate(BaseModel):
    name: str
    image_path: str
    size: str
    milk: str
    extra_shot: bool = False
    price: float
    quantity: int = 1


class CartItemUpdate(BaseModel):
    quantity: int


class CartItemOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    name: str
    image_path: str
    size: str
    milk: str
    extra_shot: bool
    price: float
    quantity: int


# ---------- Orders ----------

class OrderItemOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    name: str
    image_path: str
    size: str
    milk: str
    extra_shot: bool
    price: float
    quantity: int


class OrderCreate(BaseModel):
    items: list[CartItemCreate]
    total: float
    payment_method: str = "Cash"


class OrderOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: str
    items: list[OrderItemOut]
    total: float
    placed_at: datetime
    payment_method: str