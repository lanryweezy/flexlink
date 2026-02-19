import axios from 'axios';

// Types
export interface Venue {
  id: string;
  name: string;
  location: string;
  capacity: number;
}

export interface Artist {
  id: string;
  name: string;
  genre: string;
  imageUrl: string;
}

export interface Concert {
  id: string;
  name: string;
  artistId: string;
  venueId: string;
  date: string;
  time: string;
  ticketPrice: number;
  availableTickets: number;
  description: string;
  imageUrl: string;
}

export interface ConcertBookingRequest {
  concertId: string;
  numberOfTickets: number;
  customerInfo: {
    name: string;
    email: string;
    phone: string;
  };
  paymentInfo: {
    cardNumber: string;
    expiryDate: string;
    cvv: string;
  };
}

// Ariiyatickets or similar provider API endpoint (this is a placeholder)
const API_BASE_URL = 'https://api.ariiyatickets.com';
const API_KEY = 'YOUR_ARIIYA_API_KEY'; // You'll need to replace this with your actual API key

// Function to fetch all venues
export const getVenues = async () => {
  try {
    // For demo purposes, returning mock data
    // In a real application, you would make an API call to fetch venues
    const mockVenues: Venue[] = [
      {
        id: '1',
        name: 'Eko Hotels & Suites',
        location: 'Victoria Island, Lagos',
        capacity: 5000
      },
      {
        id: '2',
        name: 'Landmark Event Centre',
        location: 'Victoria Island, Lagos',
        capacity: 3000
      },
      {
        id: '3',
        name: 'The Dome',
        location: 'Abuja',
        capacity: 4000
      }
    ];
    return mockVenues;
  } catch (error) {
    console.error('Error fetching venues:', error);
    throw error;
  }
};

// Function to fetch all artists
export const getArtists = async () => {
  try {
    // For demo purposes, returning mock data
    // In a real application, you would make an API call to fetch artists
    const mockArtists: Artist[] = [
      {
        id: '1',
        name: 'Burna Boy',
        genre: 'Afrobeats',
        imageUrl: 'https://example.com/burnaboy.jpg'
      },
      {
        id: '2',
        name: 'Wizkid',
        genre: 'Afrobeats',
        imageUrl: 'https://example.com/wizkid.jpg'
      },
      {
        id: '3',
        name: 'Davido',
        genre: 'Afrobeats',
        imageUrl: 'https://example.com/davido.jpg'
      }
    ];
    return mockArtists;
  } catch (error) {
    console.error('Error fetching artists:', error);
    throw error;
  }
};

// Function to fetch upcoming concerts
export const getConcerts = async (artistId?: string, venueId?: string, fromDate?: string, toDate?: string) => {
  try {
    // For demo purposes, returning mock data
    // In a real application, you would make an API call to fetch concerts
    const mockConcerts: Concert[] = [
      {
        id: '1',
        name: 'Twice As Tall World Tour',
        artistId: '1', // Burna Boy
        venueId: '1', // Eko Hotels
        date: '2025-08-15',
        time: '20:00',
        ticketPrice: 15000, // in Naira
        availableTickets: 3000,
        description: 'Burna Boy live in concert',
        imageUrl: 'https://example.com/burnaboy-concert.jpg'
      },
      {
        id: '2',
        name: 'Made in Lagos Tour',
        artistId: '2', // Wizkid
        venueId: '2', // Landmark
        date: '2025-09-10',
        time: '19:30',
        ticketPrice: 12000, // in Naira
        availableTickets: 2000,
        description: 'Wizkid live in concert',
        imageUrl: 'https://example.com/wizkid-concert.jpg'
      },
      {
        id: '3',
        name: 'A Good Time Tour',
        artistId: '3', // Davido
        venueId: '3', // The Dome
        date: '2025-10-22',
        time: '20:30',
        ticketPrice: 10000, // in Naira
        availableTickets: 3500,
        description: 'Davido live in concert',
        imageUrl: 'https://example.com/davido-concert.jpg'
      }
    ];

    // Filter concerts based on provided parameters
    let filteredConcerts = mockConcerts;
    if (artistId) {
      filteredConcerts = filteredConcerts.filter(concert => concert.artistId === artistId);
    }
    if (venueId) {
      filteredConcerts = filteredConcerts.filter(concert => concert.venueId === venueId);
    }
    if (fromDate) {
      filteredConcerts = filteredConcerts.filter(concert => new Date(concert.date) >= new Date(fromDate));
    }
    if (toDate) {
      filteredConcerts = filteredConcerts.filter(concert => new Date(concert.date) <= new Date(toDate));
    }

    return filteredConcerts;
  } catch (error) {
    console.error('Error fetching concerts:', error);
    throw error;
  }
};

// Function to book concert tickets
export const bookConcertTickets = async (bookingRequest: ConcertBookingRequest) => {
  try {
    // In a real application, you would make an API call to book tickets
    // For demo purposes, returning a mock booking confirmation
    const bookingConfirmation = {
      bookingId: `CT${Math.floor(Math.random() * 10000)}`,
      concertId: bookingRequest.concertId,
      numberOfTickets: bookingRequest.numberOfTickets,
      totalAmount: bookingRequest.numberOfTickets * 15000, // assuming fixed price for demo
      customerInfo: bookingRequest.customerInfo,
      bookingDate: new Date().toISOString(),
      status: 'CONFIRMED'
    };

    return bookingConfirmation;
  } catch (error) {
    console.error('Error booking concert tickets:', error);
    throw error;
  }
};

// Function to send concert ticket confirmation email
export const sendConcertTicketEmail = async (bookingDetails: any, userEmail: string) => {
  // This is a placeholder. In a real application, you would use an email service like SendGrid, Mailgun, etc.
  try {
    // Mock email sending for now
    console.log(`Sending concert ticket confirmation email to ${userEmail} for booking:`, bookingDetails);
    return { success: true, message: 'Email sent successfully' };
  } catch (error) {
    console.error('Error sending concert ticket confirmation email:', error);
    throw error;
  }
};
