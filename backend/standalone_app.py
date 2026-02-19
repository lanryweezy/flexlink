from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from ticketing_api import router as ticketing_router

app = FastAPI(
    title="Flexlink Ticketing API",
    description="API for booking flight, movie, and concert tickets in Nigeria",
    version="1.0.0",
)

# CORS Configuration
origins = [
    "http://localhost:3000",  # Local React development
    "http://localhost:5173",  # Local Vite development
    "http://localhost:8000",  # Local FastAPI
]

app.add_middleware(
    CORSMiddleware,
    allow_origins=origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include the ticketing router
app.include_router(ticketing_router)

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("standalone_app:app", host="0.0.0.0", port=8001, reload=True)
