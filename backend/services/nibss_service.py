import os
import requests

NIBSS_API_BASE = os.getenv("NIBSS_API_BASE")
NIBSS_CLIENT_ID = os.getenv("NIBSS_CLIENT_ID")
NIBSS_CLIENT_SECRET = os.getenv("NIBSS_CLIENT_SECRET")

if not all([NIBSS_API_BASE, NIBSS_CLIENT_ID, NIBSS_CLIENT_SECRET]):
    raise ValueError("NIBSS credentials are not fully set in environment variables")

def get_nibss_token():
    # Example: actual NIBSS auth may use OAuth2 or certificates
    resp = requests.post(
        f"{NIBSS_API_BASE}/auth/token",
        data={"client_id": NIBSS_CLIENT_ID, "client_secret": NIBSS_CLIENT_SECRET}
    )
    resp.raise_for_status()
    return resp.json()["access_token"]

def initiate_nps_transfer(account_from, account_to, amount, narration):
    token = get_nibss_token()
    headers = {"Authorization": f"Bearer {token}", "Content-Type": "application/json"}
    payload = {
        "sourceAccount": account_from,
        "destinationAccount": account_to,
        "amount": amount,
        "narration": narration,
        # ...other required fields as per NIBSS API
    }
    resp = requests.post(f"{NIBSS_API_BASE}/transfers", json=payload, headers=headers)
    resp.raise_for_status()
    return resp.json()