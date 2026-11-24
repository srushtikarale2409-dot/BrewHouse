from database import Base, engine
import models  # ensures every model class is registered before create_all

Base.metadata.drop_all(bind=engine)
Base.metadata.create_all(bind=engine)
print("Tables dropped and recreated.")