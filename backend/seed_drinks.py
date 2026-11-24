"""Run once to load the drink catalog into Postgres:  python seed_drinks.py"""

from database import SessionLocal
import models

DRINKS = [
    {"name": "Caramel latte", "price_value": 450.0,
     "image": "assets/images/caramel_latte.jpg", "category": 0},
    {"name": "Cold brew", "price_value": 380.0,
     "image": "assets/images/cold_brew.jpg", "category": 1},
    {"name": "Black Coffee", "price_value": 420.0,
     "image": "assets/images/Black-Coffee.jpg", "category": 0},
    {"name": "Iced mocha", "price_value": 490.0,
     "image": "assets/images/iced_mocha.jpg", "category": 1},
    {"name": "Matcha latte", "price_value": 460.0,
     "image": "assets/images/matcha_latte.jpg", "category": 3},
    {"name": "Frappe caramel", "price_value": 470.0,
     "image": "assets/images/frappe_caramel.jpg", "category": 2},
     {'name': 'Cappuccino','price_value': 490.0,
    'image': 'assets/images/frappe_caramel.jpg','category': 2,},
]


def seed():
    db = SessionLocal()
    try:
        added = 0
        for d in DRINKS:
            exists = db.query(models.Drink).filter_by(name=d["name"]).first()
            if exists:
                continue
            db.add(models.Drink(**d))
            added += 1
        db.commit()
        print(f"Seeded {added} new drink(s); {len(DRINKS) - added} already present.")
    finally:
        db.close()


if __name__ == "__main__":
    seed()