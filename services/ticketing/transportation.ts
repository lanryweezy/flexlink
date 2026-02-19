import amadeus from './amadeusClient';
import axios from 'axios';

// Types
export interface FlightOffer {
  id: string;
  source: string;
  price: {
    total: string;
    currency: string;
  };
  itineraries: any[];
  // Add more properties as needed
}

export interface BookingDetails {
  flightOfferId: string;
  passengers: {
    firstName: string;
    lastName: string;
    email: string;
    phone: string;
  }[];
  paymentInfo: {
    cardNumber: string;
    expiryDate: string;
    cvv: string;
  };
}

// Function to search for flights
export const searchFlights = async (origin: string, destination: string, date: string, adults: number = 1) => {
  try {
    const response = await amadeus.shopping.flightOffersSearch.get({
      originLocationCode: origin,
      destinationLocationCode: destination,
      departureDate: date,
      adults: adults
    });
    return response.data;
  } catch (error) {
    console.error('Error fetching flight offers:', error);
    throw error;
  }
};

// Function to get pricing for a specific flight offer
export const getFlightPrice = async (flightOffer: any) => {
  try {
    const response = await amadeus.shopping.flightOffers.pricing.post(
      JSON.stringify({
        data: {
          type: 'flight-offers-pricing',
          flightOffers: [flightOffer]
        }
      })
    );
    return response.data;
  } catch (error) {
    console.error('Error getting flight price:', error);
    throw error;
  }
};

// Function to book a flight
export const bookFlight = async (flightOffer: any, passengers: any) => {
  try {
    const response = await amadeus.booking.flightOrders.post(
      JSON.stringify({
        data: {
          type: 'flight-order',
          flightOffers: [flightOffer],
          travelers: passengers
        }
      })
    );
    return response.data;
  } catch (error) {
    console.error('Error booking flight:', error);
    throw error;
  }
};

// Function to send booking confirmation email
export const sendConfirmationEmail = async (bookingDetails: any, userEmail: string) => {
  // This is a placeholder. In a real application, you would use an email service like SendGrid, Mailgun, etc.
  try {
    // Mock email sending for now
    console.log(`Sending confirmation email to ${userEmail} for booking:`, bookingDetails);
    return { success: true, message: 'Email sent successfully' };
  } catch (error) {
    console.error('Error sending confirmation email:', error);
    throw error;
  }
};
