from pydantic import BaseModel, EmailStr
from typing import Optional, List

class AccountBase(BaseModel):
    balance: float = 0.0
    currency: str = "NGN"

class AccountCreate(AccountBase):
    pass

class Account(AccountBase):
    id: int
    class Config:
        orm_mode = True

class UserBase(BaseModel):
    email: EmailStr
    full_name: Optional[str] = None
    phone_number: Optional[str] = None

class UserCreate(UserBase):
    password: str

class User(UserBase):
    id: int
    accounts: List[Account] = []
    class Config:
        orm_mode = True 