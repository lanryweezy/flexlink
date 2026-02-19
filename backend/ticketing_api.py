from fastapi import APIRouter, HTTPException, Depends
from typing import List, Optional
from pydantic import BaseModel
import requests
import os
from dotenv import load_dotenv

# Load environment variables
load_dotenv('.env.local')

# Get Amadeus API credentials
AMADEUS_API_KEY = os.getenv('AMADEUS_API_KEY')
AMADEUS_API_SECRET = os.getenv('AMADEUS_API_SECRET')

router = APIRouter(prefix="/api/ticketing", tags=["ticketing"])

# Models
class CustomerInfo(BaseModel):
    name: str
    email: str
    phone: str

class PaymentInfo(BaseModel):
    cardNumber: str
    expiryDate: str
    cvv: str

# Flight Models
class FlightSearchParams(BaseModel):
    origin: str
    destination: str
    date: str
    adults: int = 1

class FlightBookingRequest(BaseModel):
    flightOfferId: str
    passengers: List[dict]
    paymentInfo: PaymentInfo

# Movie Models
class MovieShowtimeParams(BaseModel):
    movieId: Optional[str] = None
    cinemaId: Optional[str] = None
    date: Optional[str] = None

class MovieBookingRequest(BaseModel):
    showtimeId: str
    seats: List[str]
    customerInfo: CustomerInfo
    paymentInfo: PaymentInfo

# Concert Models
class ConcertSearchParams(BaseModel):
    artistId: Optional[str] = None
    venueId: Optional[str] = None
    fromDate: Optional[str] = None
    toDate: Optional[str] = None

class ConcertBookingRequest(BaseModel):
    concertId: str
    numberOfTickets: int
    customerInfo: CustomerInfo
    paymentInfo: PaymentInfo

# Mock data for demonstration
# In a real application, these would be replaced with actual API calls

# Transportation APIs
@router.get("/flights/search")
async def search_flights(params: FlightSearchParams):
    try:
        # In a real application, this would call the Amadeus API
        # For demonstration, we'll return mock data
        return {
            "data": [
                {
                    "id": "1",
                    "source": "Amadeus",
                    "itineraries": [
                        {
                            "segments": [
                                {
                                    "departure": {
                                        "iataCode": params.origin,
                                        "terminal": "1",
                                        "at": f"{params.date}T10:00:00"
                                    },
                                    "arrival": {
                                        "iataCode": params.destination,
                                        "terminal": "2",
                                        "at": f"{params.date}T12:00:00"
                                    },
                                    "carrierCode": "NG",
                                    "number": "301",
                                    "aircraft": {
                                        "code": "738"
                                    },
                                    "operating": {
                                        "carrierCode": "NG"
                                    },
                                    "duration": "PT2H"
                                }
                            ]
                        }
                    ],
                    "price": {
                        "currency": "NGN",
                        "total": "75000.00",
                        "base": "65000.00",
                        "fees": [
                            {
                                "amount": "10000.00",
                                "type": "SUPPLIER"
                            }
                        ],
                        "grandTotal": "75000.00"
                    }
                },
                {
                    "id": "2",
                    "source": "Amadeus",
                    "itineraries": [
                        {
                            "segments": [
                                {
                                    "departure": {
                                        "iataCode": params.origin,
                                        "terminal": "1",
                                        "at": f"{params.date}T14:30:00"
                                    },
                                    "arrival": {
                                        "iataCode": params.destination,
                                        "terminal": "2",
                                        "at": f"{params.date}T16:30:00"
                                    },
                                    "carrierCode": "AK",
                                    "number": "702",
                                    "aircraft": {
                                        "code": "320"
                                    },
                                    "operating": {
                                        "carrierCode": "AK"
                                    },
                                    "duration": "PT2H"
                                }
                            ]
                        }
                    ],
                    "price": {
                        "currency": "NGN",
                        "total": "65000.00",
                        "base": "55000.00",
                        "fees": [
                            {
                                "amount": "10000.00",
                                "type": "SUPPLIER"
                            }
                        ],
                        "grandTotal": "65000.00"
                    }
                }
            ]
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post("/flights/book")
async def book_flight(request: FlightBookingRequest):
    try:
        # In a real application, this would call the Amadeus API
        # For demonstration, we'll return mock data
        booking_id = f"FLT{hash(request.flightOfferId) % 10000}"
        
        # Mock booking confirmation
        booking_confirmation = {
            "bookingId": booking_id,
            "status": "CONFIRMED",
            "flightDetails": {
                "departure": "Lagos",
                "arrival": "Abuja",
                "date": "2025-07-20",
                "time": "10:00"
            },
            "passengers": request.passengers,
            "totalAmount": 75000.00,
            "currency": "NGN"
        }
        
        # In a real application, send email here
        # For demonstration, we'll just log it
        print(f"Sending flight confirmation email to {request.passengers[0]['email']}")
        
        return booking_confirmation
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# Movie APIs
@router.get("/movies/cinemas")
async def get_cinemas():
    try:
        # For demo purposes, returning mock data
        return [
            {
                "id": "1",
                "name": "Filmhouse IMAX",
                "location": "Lekki, Lagos"
            },
            {
                "id": "2",
                "name": "Genesis Deluxe Cinema",
                "location": "Ajah, Lagos"
            },
            {
                "id": "3",
                "name": "Silverbird Cinema",
                "location": "Victoria Island, Lagos"
            }
        ]
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/movies")
async def get_movies():
    try:
        # For demo purposes, returning mock data
        return [
            {
                "id": "1",
                "title": "Avengers: Endgame",
                "posterUrl": "https://example.com/avengers.jpg",
                "genre": "Action, Adventure, Sci-Fi",
                "duration": "3h 1m",
                "releaseDate": "2025-07-01"
            },
            {
                "id": "2",
                "title": "The Lion King",
                "posterUrl": "https://example.com/lionking.jpg",
                "genre": "Animation, Adventure, Drama",
                "duration": "1h 58m",
                "releaseDate": "2025-07-10"
            },
            {
                "id": "3",
                "title": "Jumanji: The Next Level",
                "posterUrl": "https://example.com/jumanji.jpg",
                "genre": "Action, Adventure, Comedy",
                "duration": "2h 3m",
                "releaseDate": "2025-06-15"
            }
        ]
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/movies/showtimes")
async def get_showtimes(movieId: Optional[str] = None, cinemaId: Optional[str] = None, date: Optional[str] = None):
    try:
        # For demo purposes, returning mock data
        mock_showtimes = [
            {
                "id": "1",
                "movieId": "1",
                "cinemaId": "1",
                "startTime": "14:30",
                "endTime": "17:30",
                "date": "2025-07-19",
                "price": 5000,  # in Naira
                "availableSeats": 120
            },
            {
                "id": "2",
                "movieId": "1",
                "cinemaId": "1",
                "startTime": "19:00",
                "endTime": "22:00",
                "date": "2025-07-19",
                "price": 5500,  # in Naira
                "availableSeats": 85
            },
            {
                "id": "3",
                "movieId": "2",
                "cinemaId": "2",
                "startTime": "15:45",
                "endTime": "17:43",
                "date": "2025-07-19",
                "price": 4500,  # in Naira
                "availableSeats": 95
            }
        ]

        # Filter showtimes based on provided parameters
        filtered_showtimes = mock_showtimes
        if movieId:
            filtered_showtimes = [s for s in filtered_showtimes if s["movieId"] == movieId]
        if cinemaId:
            filtered_showtimes = [s for s in filtered_showtimes if s["cinemaId"] == cinemaId]
        if date:
            filtered_showtimes = [s for s in filtered_showtimes if s["date"] == date]

        return filtered_showtimes
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post("/movies/book")
async def book_movie_tickets(request: MovieBookingRequest):
    try:
        # In a real application, this would call the Nairabox API
        # For demonstration, we'll return mock data
        booking_id = f"BK{hash(request.showtimeId) % 10000}"
        
        # Mock booking confirmation
        booking_confirmation = {
            "bookingId": booking_id,
            "showtimeId": request.showtimeId,
            "seats": request.seats,
            "totalAmount": len(request.seats) * 5000,  # assuming fixed price for demo
            "customerInfo": {
                "name": request.customerInfo.name,
                "email": request.customerInfo.email,
                "phone": request.customerInfo.phone
            },
            "bookingDate": "2025-07-18T21:30:00Z",
            "status": "CONFIRMED"
        }
        
        # In a real application, send email here
        # For demonstration, we'll just log it
        print(f"Sending movie ticket confirmation email to {request.customerInfo.email}")
        
        return booking_confirmation
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# Concert APIs
@router.get("/concerts/venues")
async def get_venues():
    try:
        # For demo purposes, returning mock data
        return [
            {
                "id": "1",
                "name": "Eko Hotels & Suites",
                "location": "Victoria Island, Lagos",
                "capacity": 5000
            },
            {
                "id": "2",
                "name": "Landmark Event Centre",
                "location": "Victoria Island, Lagos",
                "capacity": 3000
            },
            {
                "id": "3",
                "name": "The Dome",
                "location": "Abuja",
                "capacity": 4000
            }
        ]
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/concerts/artists")
async def get_artists():
    try:
        # For demo purposes, returning mock data
        return [
            {
                "id": "1",
                "name": "Burna Boy",
                "genre": "Afrobeats",
                "imageUrl": "https://example.com/burnaboy.jpg"
            },
            {
                "id": "2",
                "name": "Wizkid",
                "genre": "Afrobeats",
                "imageUrl": "https://example.com/wizkid.jpg"
            },
            {
                "id": "3",
                "name": "Davido",
                "genre": "Afrobeats",
                "imageUrl": "https://example.com/davido.jpg"
            }
        ]
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/concerts")
async def get_concerts(artistId: Optional[str] = None, venueId: Optional[str] = None, 
                      fromDate: Optional[str] = None, toDate: Optional[str] = None):
    try:
        # For demo purposes, returning mock data
        mock_concerts = [
            {
                "id": "1",
                "name": "Twice As Tall World Tour",
                "artistId": "1",  # Burna Boy
                "venueId": "1",  # Eko Hotels
                "date": "2025-08-15",
                "time": "20:00",
                "ticketPrice": 15000,  # in Naira
                "availableTickets": 3000,
                "description": "Burna Boy live in concert",
                "imageUrl": "https://example.com/burnaboy-concert.jpg"
            },
            {
                "id": "2",
                "name": "Made in Lagos Tour",
                "artistId": "2",  # Wizkid
                "venueId": "2",  # Landmark
                "date": "2025-09-10",
                "time": "19:30",
                "ticketPrice": 12000,  # in Naira
                "availableTickets": 2000,
                "description": "Wizkid live in concert",
                "imageUrl": "https://example.com/wizkid-concert.jpg"
            },
            {
                "id": "3",
                "name": "A Good Time Tour",
                "artistId": "3",  # Davido
                "venueId": "3",  # The Dome
                "date": "2025-10-22",
                "time": "20:30",
                "ticketPrice": 10000,  # in Naira
                "availableTickets": 3500,
                "description": "Davido live in concert",
                "imageUrl": "https://example.com/davido-concert.jpg"
            }
        ]

        # Filter concerts based on provided parameters
        filtered_concerts = mock_concerts
        if artistId:
            filtered_concerts = [c for c in filtered_concerts if c["artistId"] == artistId]
        if venueId:
            filtered_concerts = [c for c in filtered_concerts if c["venueId"] == venueId]
        if fromDate:
            from datetime import datetime
            from_date_obj = datetime.strptime(fromDate, "%Y-%m-%d")
            filtered_concerts = [c for c in filtered_concerts if datetime.strptime(c["date"], "%Y-%m-%d") >= from_date_obj]
        if toDate:
            from datetime import datetime
            to_date_obj = datetime.strptime(toDate, "%Y-%m-%d")
            filtered_concerts = [c for c in filtered_concerts if datetime.strptime(c["date"], "%Y-%m-%d") <= to_date_obj]

        return filtered_concerts
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post("/concerts/book")
async def book_concert_tickets(request: ConcertBookingRequest):
    try:
        # In a real application, this would call the Ariiyatickets API
        # For demonstration, we'll return mock data
        booking_id = f"CT{hash(request.concertId) % 10000}"
        
        # Mock booking confirmation
        booking_confirmation = {
            "bookingId": booking_id,
            "concertId": request.concertId,
            "numberOfTickets": request.numberOfTickets,
            "totalAmount": request.numberOfTickets * 15000,  # assuming fixed price for demo
            "customerInfo": {
                "name": request.customerInfo.name,
                "email": request.customerInfo.email,
                "phone": request.customerInfo.phone
            },
            "bookingDate": "2025-07-18T21:30:00Z",
            "status": "CONFIRMED"
        }
        
        # In a real application, send email here
        # For demonstration, we'll just log it
        print(f"Sending concert ticket confirmation email to {request.customerInfo.email}")
        
        return booking_confirmation
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
