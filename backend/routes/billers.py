from fastapi import APIRouter, HTTPException, Depends, status, Request, Query
from pydantic import BaseModel, Field
from sqlalchemy.orm import Session
from ..auth import get_current_user
from ..services.billers_service import biller_service, BillerServiceError
from ..database import SessionLocal
from ..models import Transaction
import logging
import uuid
from datetime import datetime
from typing import Optional, List
import asyncio

router = APIRouter(prefix="/billers", tags=["billers"])

class AirtimeRequest(BaseModel):
    phone_number: str = Field(..., regex=r"^\d{10,14}$")
    amount: float = Field(..., gt=0)
    network: str

class DataRequest(BaseModel):
    phone_number: str = Field(..., regex=r"^\d{10,14}$")
    amount: float = Field(..., gt=0)
    network: str
    bundle: str

class ElectricityRequest(BaseModel):
    meter_number: str = Field(...)
    amount: float = Field(..., gt=0)
    disco: str

@router.post("/buy-airtime")
async def buy_airtime_endpoint(req: AirtimeRequest, current_user=Depends(get_current_user)):
    db: Session = SessionLocal()
    reference = str(uuid.uuid4())
    
    try:
        # Create transaction record
        txn = Transaction(
            user_id=current_user.id,
            type="airtime",
            reference=reference,
            amount=req.amount,
            status="pending",
            metadata={
                "phone_number": req.phone_number, 
                "network": req.network,
                "user_id": current_user.id
            },
            created_at=datetime.utcnow(),
            updated_at=datetime.utcnow(),
        )
        db.add(txn)
        db.commit()
        
        # Process airtime purchase
        result = await biller_service.buy_airtime(req.phone_number, req.amount, req.network)
        
        # Update transaction status
        txn.status = result.get("status", "pending")
        txn.metadata.update({
            "provider_response": result,
            "provider": result.get("provider", "unknown")
        })
        db.commit()
        
        logger.info(f"Airtime purchase successful: {reference} for user {current_user.id}")
        
        return {
            "status": "success",
            "message": result.get("message", "Airtime purchase successful"),
            "reference": reference,
            "amount": req.amount,
            "phone_number": req.phone_number,
            "network": req.network.upper(),
            "provider": result.get("provider", "unknown"),
            "transaction_id": txn.id
        }
        
    except BillerServiceError as e:
        db.rollback()
        logger.error(f"Biller service error for airtime: {str(e)}")
        raise HTTPException(
            status_code=400, 
            detail={
                "error": "Airtime purchase failed",
                "message": str(e),
                "reference": reference
            }
        )
    except Exception as e:
        db.rollback()
        logger.error(f"Unexpected error in airtime purchase: {str(e)}")
        raise HTTPException(
            status_code=500, 
            detail={
                "error": "Internal server error",
                "message": "An unexpected error occurred",
                "reference": reference
            }
        )
    finally:
        db.close()

@router.post("/buy-data")
async def buy_data_endpoint(req: DataRequest, current_user=Depends(get_current_user)):
    db: Session = SessionLocal()
    reference = str(uuid.uuid4())
    
    try:
        # Create transaction record
        txn = Transaction(
            user_id=current_user.id,
            type="data",
            reference=reference,
            amount=req.amount,
            status="pending",
            metadata={
                "phone_number": req.phone_number, 
                "network": req.network,
                "bundle": req.bundle,
                "user_id": current_user.id
            },
            created_at=datetime.utcnow(),
            updated_at=datetime.utcnow(),
        )
        db.add(txn)
        db.commit()
        
        # Process data purchase
        result = await biller_service.buy_data(req.phone_number, req.amount, req.network, req.bundle)
        
        # Update transaction status
        txn.status = result.get("status", "pending")
        txn.metadata.update({
            "provider_response": result,
            "provider": result.get("provider", "unknown")
        })
        db.commit()
        
        logger.info(f"Data purchase successful: {reference} for user {current_user.id}")
        
        return {
            "status": "success",
            "message": result.get("message", "Data purchase successful"),
            "reference": reference,
            "amount": req.amount,
            "phone_number": req.phone_number,
            "network": req.network.upper(),
            "bundle": req.bundle.upper(),
            "provider": result.get("provider", "unknown"),
            "transaction_id": txn.id
        }
        
    except BillerServiceError as e:
        db.rollback()
        logger.error(f"Biller service error for data: {str(e)}")
        raise HTTPException(
            status_code=400, 
            detail={
                "error": "Data purchase failed",
                "message": str(e),
                "reference": reference
            }
        )
    except Exception as e:
        db.rollback()
        logger.error(f"Unexpected error in data purchase: {str(e)}")
        raise HTTPException(
            status_code=500, 
            detail={
                "error": "Internal server error",
                "message": "An unexpected error occurred",
                "reference": reference
            }
        )
    finally:
        db.close()

@router.post("/buy-electricity")
async def buy_electricity_endpoint(req: ElectricityRequest, current_user=Depends(get_current_user)):
    db: Session = SessionLocal()
    reference = str(uuid.uuid4())
    
    try:
        # Create transaction record
        txn = Transaction(
            user_id=current_user.id,
            type="electricity",
            reference=reference,
            amount=req.amount,
            status="pending",
            metadata={
                "meter_number": req.meter_number, 
                "disco": req.disco,
                "user_id": current_user.id
            },
            created_at=datetime.utcnow(),
            updated_at=datetime.utcnow(),
        )
        db.add(txn)
        db.commit()
        
        # Process electricity payment
        result = await biller_service.buy_electricity(req.meter_number, req.amount, req.disco)
        
        # Update transaction status
        txn.status = result.get("status", "pending")
        txn.metadata.update({
            "provider_response": result,
            "provider": result.get("provider", "unknown")
        })
        db.commit()
        
        logger.info(f"Electricity payment successful: {reference} for user {current_user.id}")
        
        return {
            "status": "success",
            "message": result.get("message", "Electricity payment successful"),
            "reference": reference,
            "amount": req.amount,
            "meter_number": req.meter_number,
            "disco": req.disco.upper(),
            "provider": result.get("provider", "unknown"),
            "transaction_id": txn.id
        }
        
    except BillerServiceError as e:
        db.rollback()
        logger.error(f"Biller service error for electricity: {str(e)}")
        raise HTTPException(
            status_code=400, 
            detail={
                "error": "Electricity payment failed",
                "message": str(e),
                "reference": reference
            }
        )
    except Exception as e:
        db.rollback()
        logger.error(f"Unexpected error in electricity payment: {str(e)}")
        raise HTTPException(
            status_code=500, 
            detail={
                "error": "Internal server error",
                "message": "An unexpected error occurred",
                "reference": reference
            }
        )
    finally:
        db.close()

@router.get("/verify/{reference}")
async def verify_transaction_endpoint(reference: str, current_user=Depends(get_current_user)):
    """Verify transaction status"""
    db: Session = SessionLocal()
    
    try:
        # Get transaction from database
        txn = db.query(Transaction).filter(
            Transaction.reference == reference,
            Transaction.user_id == current_user.id
        ).first()
        
        if not txn:
            raise HTTPException(
                status_code=404, 
                detail={"error": "Transaction not found"}
            )
        
        # Verify with payment provider
        verification_result = await biller_service.verify_transaction(reference)
        
        # Update transaction status if changed
        if verification_result.get("verified") and verification_result.get("transaction_data", {}).get("status"):
            new_status = verification_result["transaction_data"]["status"]
            if new_status != txn.status:
                txn.status = new_status
                txn.updated_at = datetime.utcnow()
                db.commit()
        
        return {
            "status": "success",
            "reference": reference,
            "transaction_status": txn.status,
            "amount": txn.amount,
            "type": txn.type,
            "created_at": txn.created_at,
            "updated_at": txn.updated_at,
            "verification_result": verification_result
        }
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Transaction verification failed: {str(e)}")
        raise HTTPException(
            status_code=500, 
            detail={"error": "Verification failed", "message": str(e)}
        )
    finally:
        db.close()

@router.post("/webhook")
async def biller_webhook(request: Request):
    """Handle webhooks from payment providers"""
    db: Session = SessionLocal()
    
    try:
        # Get webhook payload
        payload = await request.json()
        
        if not payload:
            raise HTTPException(status_code=400, detail="Invalid webhook payload")
        
        # Extract key information
        reference = payload.get("reference") or payload.get("data", {}).get("reference")
        status = payload.get("status") or payload.get("data", {}).get("status")
        
        if not reference or not status:
            raise HTTPException(
                status_code=400, 
                detail="Missing reference or status in webhook"
            )
        
        # Find transaction
        txn = db.query(Transaction).filter(Transaction.reference == reference).first()
        if not txn:
            raise HTTPException(status_code=404, detail="Transaction not found")
        
        # Update transaction status
        txn.status = status
        txn.updated_at = datetime.utcnow()
        txn.metadata.update({
            "webhook_payload": payload,
            "webhook_received_at": datetime.utcnow().isoformat()
        })
        db.commit()
        
        logger.info(f"Webhook processed: {reference} -> {status}")
        
        return {
            "status": "success",
            "message": "Webhook processed successfully",
            "reference": reference,
            "new_status": status
        }
        
    except HTTPException:
        raise
    except Exception as e:
        db.rollback()
        logger.error(f"Webhook processing failed: {str(e)}")
        raise HTTPException(
            status_code=500, 
            detail={"error": "Webhook processing failed", "message": str(e)}
        )
    finally:
        db.close()

@router.get("/transactions")
async def get_transactions(
    current_user=Depends(get_current_user),
    type: Optional[str] = Query(None, description="Filter by transaction type"),
    status: Optional[str] = Query(None, description="Filter by status"),
    start_date: Optional[str] = Query(None, description="Start date (YYYY-MM-DD)"),
    end_date: Optional[str] = Query(None, description="End date (YYYY-MM-DD)"),
    limit: int = Query(20, ge=1, le=100),
    offset: int = Query(0, ge=0),
):
    """Get user's transaction history with filtering"""
    db: Session = SessionLocal()
    
    try:
        query = db.query(Transaction).filter(Transaction.user_id == current_user.id)
        
        # Apply filters
        if type:
            query = query.filter(Transaction.type == type)
        if status:
            query = query.filter(Transaction.status == status)
        if start_date:
            query = query.filter(Transaction.created_at >= start_date)
        if end_date:
            query = query.filter(Transaction.created_at <= end_date)
        
        # Get total count
        total = query.count()
        
        # Get paginated results
        txns = query.order_by(Transaction.created_at.desc()).offset(offset).limit(limit).all()
        
        # Format results
        results = []
        for txn in txns:
            result = {
                "id": txn.id,
                "reference": txn.reference,
                "type": txn.type,
                "amount": txn.amount,
                "status": txn.status,
                "metadata": txn.metadata,
                "created_at": txn.created_at.isoformat(),
                "updated_at": txn.updated_at.isoformat(),
            }
            
            # Add type-specific information
            if txn.type == "airtime":
                result.update({
                    "phone_number": txn.metadata.get("phone_number"),
                    "network": txn.metadata.get("network"),
                })
            elif txn.type == "data":
                result.update({
                    "phone_number": txn.metadata.get("phone_number"),
                    "network": txn.metadata.get("network"),
                    "bundle": txn.metadata.get("bundle"),
                })
            elif txn.type == "electricity":
                result.update({
                    "meter_number": txn.metadata.get("meter_number"),
                    "disco": txn.metadata.get("disco"),
                })
            
            results.append(result)
        
        return {
            "status": "success",
            "total": total,
            "limit": limit,
            "offset": offset,
            "transactions": results
        }
        
    except Exception as e:
        logger.error(f"Failed to get transactions: {str(e)}")
        raise HTTPException(
            status_code=500, 
            detail={"error": "Failed to get transactions", "message": str(e)}
        )
    finally:
        db.close()

@router.get("/services")
async def get_available_services():
    """Get available biller services"""
    try:
        services = {
            "airtime": {
                "networks": ["MTN", "Airtel", "Glo", "9mobile"],
                "min_amount": 50,
                "max_amount": 10000,
                "description": "Buy airtime for any Nigerian network"
            },
            "data": {
                "networks": ["MTN", "Airtel", "Glo", "9mobile"],
                "bundles": ["1GB", "2GB", "5GB", "10GB"],
                "min_amount": 100,
                "max_amount": 5000,
                "description": "Buy data bundles for any Nigerian network"
            },
            "electricity": {
                "discos": ["Ikeja", "Eko", "Ibadan", "Enugu", "Jos", "Kaduna", "Kano", "PH", "Abuja"],
                "min_amount": 100,
                "max_amount": 50000,
                "description": "Pay electricity bills for any distribution company"
            }
        }
        
        return {
            "status": "success",
            "services": services,
            "environment": "production" if not biller_service.use_mock else "test"
        }
        
    except Exception as e:
        logger.error(f"Failed to get services: {str(e)}")
        raise HTTPException(
            status_code=500, 
            detail={"error": "Failed to get services", "message": str(e)}
        ) 