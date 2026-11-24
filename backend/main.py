from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from routers import auth as auth_router
from routers import drinks as drinks_router
from routers import favorites as favorites_router
from routers import cart as cart_router
from routers import orders as orders_router

app = FastAPI(title="Brew House API")


app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth_router.router)
app.include_router(drinks_router.router)
app.include_router(favorites_router.router)
app.include_router(cart_router.router)
app.include_router(orders_router.router)


@app.get("/")
def root():
    return {"status": "ok", "message": "Brew House API is running"}
