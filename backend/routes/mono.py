import os
import requests
from fastapi import APIRouter, Depends, Request, HTTPException, status
from fastapi.responses import RedirectResponse
from sqlalchemy.orm import Session
from dotenv import load_dotenv
from .. import database, models
from cryptography.fernet import Fernet
from ..auth import get_current_user

load_dotenv()

MONO_CLIENT_ID = os.getenv("MONO_CLIENT_ID")
MONO_CLIENT_SECRET = os.getenv("MONO_CLIENT_SECRET")
MONO_SECRET_KEY = os.getenv("MONO_SECRET_KEY")
MONO_REDIRECT_URL = os.getenv("MONO_REDIRECT_URL")
FERNET_KEY = os.getenv("ENCRYPTION_KEY")

if not all([MONO_CLIENT_ID, MONO_CLIENT_SECRET, MONO_SECRET_KEY, MONO_REDIRECT_URL]):
    raise ValueError("Mono credentials are not fully set in environment variables")
if not FERNET_KEY:
    raise ValueError("ENCRYPTION_KEY environment variable not set")
fernet = Fernet(FERNET_KEY)

router = APIRouter(prefix="/mono", tags=["mono"])

# Helper: get DB session

def get_db():
    db = database.SessionLocal()
    try:
        yield db
    finally:
        db.close()

# 1. Initiate Mono Link
@router.get("/initiate-link")
def initiate_link(current_user=Depends(get_current_user)):
    url = f"https://connect.mono.co/widget?key={MONO_CLIENT_ID}&redirect_url={MONO_REDIRECT_URL}"
    return {"link_url": url}

# 2. OAuth Callback
@router.get("/callback")
def mono_callback(code: str, db: Session = Depends(get_db), current_user=Depends(get_current_user)):
    # Exchange code for account_id
    token_url = "https://api.withmono.com/account/auth"
    headers = {"mono-sec-key": MONO_SECRET_KEY, "Content-Type": "application/json"}
    resp = requests.post(token_url, json={"code": code}, headers=headers)
    if resp.status_code != 200:
        raise HTTPException(status_code=400, detail="Mono code exchange failed")
    data = resp.json()
    account_id = data.get("id")
    mono_token = data.get("token")
    if not mono_token:
        raise HTTPException(status_code=400, detail="Mono token not found in response")
    encrypted_token = fernet.encrypt(mono_token.encode()).decode()
    user_id = current_user.id
    db_token = models.MonoToken(user_id=user_id, encrypted_token=encrypted_token, account_id=account_id)
    db.add(db_token)
    db.commit()
    db.refresh(db_token)
    return {"account_id": account_id}

# 3. Fetch Linked Accounts
@router.get("/accounts/{account_id}")
def get_accounts(account_id: str, current_user=Depends(get_current_user)):
    url = f"https://api.withmono.com/accounts/{account_id}"
    headers = {"mono-sec-key": MONO_SECRET_KEY}
    resp = requests.get(url, headers=headers)
    if resp.status_code != 200:
        raise HTTPException(status_code=400, detail="Failed to fetch accounts")
    return resp.json()

# 4. Fetch Transactions
@router.get("/transactions/{account_id}")
def get_transactions(account_id: str, current_user=Depends(get_current_user)):
    url = f"https://api.withmono.com/accounts/{account_id}/transactions"
    headers = {"mono-sec-key": MONO_SECRET_KEY}
    resp = requests.get(url, headers=headers)
    if resp.status_code != 200:
        raise HTTPException(status_code=400, detail="Failed to fetch transactions")
    return resp.json()

# 5. Initiate Transfer (Payment)
@router.post("/transfer")
def initiate_transfer(account_id: str, amount: float, to_account: str, to_bank: str, current_user=Depends(get_current_user)):
    url = f"https://api.withmono.com/payments/initiate"
    headers = {"mono-sec-key": MONO_SECRET_KEY, "Content-Type": "application/json"}
    payload = {
        "account_id": account_id,
        "amount": amount,
        "destination_account": to_account,
        "destination_bank": to_bank
    }
    resp = requests.post(url, json=payload, headers=headers)
    if resp.status_code != 200:
        raise HTTPException(status_code=400, detail="Failed to initiate transfer")
    return resp.json()