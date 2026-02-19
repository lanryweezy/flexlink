from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel
from sqlalchemy.orm import Session
from ..auth import get_current_user
from ..database import SessionLocal
from ..models import MonoToken, Transaction
from ..services.gemini_service import call_gemini_api, GeminiServiceError
import os
import requests
from cryptography.fernet import Fernet
from typing import Dict, List, Optional

router = APIRouter(prefix="/ai", tags=["ai"])

# Load environment variables
MONO_SECRET_KEY = os.getenv("MONO_SECRET_KEY")
FERNET_KEY = os.getenv("ENCRYPTION_KEY")

if not FERNET_KEY:
    raise ValueError("ENCRYPTION_KEY environment variable not set")
fernet = Fernet(FERNET_KEY)

class AIRequest(BaseModel):
    message: str

def get_user_financial_context(user_id: int, db: Session) -> Dict:
    """Fetch user's financial context from Mono and local transactions"""
    context = {
        "accounts": [],
        "recent_transactions": [],
        "biller_transactions": []
    }
    
    # Get Mono accounts if linked
    try:
        mono_token = db.query(MonoToken).filter(MonoToken.user_id == user_id).first()
        if mono_token and MONO_SECRET_KEY:
            decrypted_token = fernet.decrypt(mono_token.encrypted_token.encode()).decode()
            # Fetch account details
            account_url = f"https://api.withmono.com/accounts/{mono_token.account_id}"
            headers = {"mono-sec-key": MONO_SECRET_KEY}
            resp = requests.get(account_url, headers=headers, timeout=10)
            if resp.status_code == 200:
                context["accounts"] = resp.json().get("accounts", [])
            
            # Fetch recent transactions
            txn_url = f"https://api.withmono.com/accounts/{mono_token.account_id}/transactions"
            resp = requests.get(txn_url, headers=headers, timeout=10)
            if resp.status_code == 200:
                context["recent_transactions"] = resp.json().get("data", [])[:10]  # Last 10
    except Exception as e:
        # Log error but continue without Mono data
        print(f"Error fetching Mono data: {e}")
    
    # Get local biller transactions
    try:
        biller_txns = db.query(Transaction).filter(
            Transaction.user_id == user_id
        ).order_by(Transaction.created_at.desc()).limit(10).all()
        
        context["biller_transactions"] = [
            {
                "type": txn.type,
                "amount": txn.amount,
                "status": txn.status,
                "created_at": txn.created_at.isoformat(),
                "metadata": txn.metadata
            }
            for txn in biller_txns
        ]
    except Exception as e:
        print(f"Error fetching local transactions: {e}")
    
    return context

@router.post("")
def ai_chat(req: AIRequest, current_user=Depends(get_current_user)):
    db: Session = SessionLocal()
    try:
        # Fetch user's financial context
        context = get_user_financial_context(current_user.id, db)
        
        # Call Gemini API with context
        response = call_gemini_api(req.message, context)
        
        return response
    except GeminiServiceError as e:
        raise HTTPException(status_code=503, detail=f"AI service unavailable: {str(e)}")
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"AI service error: {str(e)}")
    finally:
        db.close() 