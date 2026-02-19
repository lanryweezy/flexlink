from fastapi import APIRouter, HTTPException, Depends
from ..services.nibss_service import initiate_nps_transfer
from ..auth import get_current_user

router = APIRouter(prefix="/nibss", tags=["nibss"])

@router.post("/transfer")
def nps_transfer(account_from: str, account_to: str, amount: float, narration: str, current_user=Depends(get_current_user)):
    try:
        result = initiate_nps_transfer(account_from, account_to, amount, narration)
        return result
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))