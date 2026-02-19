# Flexlink Backend (FastAPI)

This is the backend for Flexlink, built with FastAPI and designed for Nigerian users. It supports authentication, account management, and is ready for integration with Nigerian payment gateways and local hosting.

## Setup
1. Create a virtual environment:
   ```bash
   python -m venv venv
   source venv/bin/activate  # On Windows: venv\Scripts\activate
   ```
2. Install dependencies:
   ```bash
   pip install -r requirements.txt
   ```
3. Set up your PostgreSQL database (hosted in Nigeria if possible).
4. Update `database.py` with your DB credentials.
5. Run migrations to create tables (see Alembic or use SQLAlchemy directly).
6. Start the server:
   ```bash
   uvicorn main:app --reload
   ```

## Nigerian Context
- Default currency: Naira (NGN)
- Ready for Paystack/Flutterwave integration
- Local phone/email validation
- Data can be hosted in Nigeria for compliance