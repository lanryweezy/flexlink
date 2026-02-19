# Ticketing API Integration

This directory contains the API integrations for various ticketing services including transportation (flights), movie tickets, and concert tickets in Nigeria.

## API Providers

### Transportation (Flights)
- **Amadeus API**: Used for flight search and booking.
- API Key: Set in `.env.local` as `AMADEUS_API_KEY` and `AMADEUS_API_SECRET`.

### Movie Tickets
- **Nairabox API**: For movie theater and ticket booking (currently mocked).
- When implementing with real API, add your Nairabox API key to the `.env.local` file.

### Concert Tickets
- **Ariiyatickets API**: For concert venues and ticket booking (currently mocked).
- When implementing with real API, add your Ariiyatickets API key to the `.env.local` file.

## Implementation Status

The current implementation includes:

- **Backend API Endpoints**: RESTful API endpoints using FastAPI
- **Frontend API Client**: TypeScript functions for making API calls
- **Mock Data**: For demonstration purposes (until real API keys are provided)

## API Usage

### Backend

The backend API is available at the following endpoints:

- `/api/ticketing/flights/*`: Flight search and booking
- `/api/ticketing/movies/*`: Movie theater and ticket booking
- `/api/ticketing/concerts/*`: Concert venue and ticket booking

### Frontend

Use the provided API client in `frontend/api/ticketingApiClient.ts` to make requests to these endpoints.

## Email Service

Currently, the email service is mocked. In production, you should integrate with a real email service like SendGrid, Mailgun, etc. to send booking confirmations.

## Next Steps

1. Replace mock implementations with real API calls
2. Add proper email service integration
3. Add payment processing
4. Implement error handling and retries
