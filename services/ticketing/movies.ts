import axios from 'axios';

// Types
export interface Cinema {
  id: string;
  name: string;
  location: string;
}

export interface Movie {
  id: string;
  title: string;
  posterUrl: string;
  genre: string;
  duration: string;
  releaseDate: string;
}

export interface Showtime {
  id: string;
  movieId: string;
  cinemaId: string;
  startTime: string;
  endTime: string;
  date: string;
  price: number;
  availableSeats: number;
}

export interface BookingRequest {
  showtimeId: string;
  seats: string[];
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

// Nairabox or similar provider API endpoint (this is a placeholder)
const API_BASE_URL = 'https://api.nairabox.com';
const API_KEY = 'YOUR_NAIRABOX_API_KEY'; // You'll need to replace this with your actual API key

// Function to fetch all cinemas
export const getCinemas = async () => {
  try {
    // For demo purposes, returning mock data
    // In a real application, you would make an API call to fetch cinemas
    const mockCinemas: Cinema[] = [
      {
        id: '1',
        name: 'Filmhouse IMAX',
        location: 'Lekki, Lagos'
      },
      {
        id: '2',
        name: 'Genesis Deluxe Cinema',
        location: 'Ajah, Lagos'
      },
      {
        id: '3',
        name: 'Silverbird Cinema',
        location: 'Victoria Island, Lagos'
      }
    ];
    return mockCinemas;
  } catch (error) {
    console.error('Error fetching cinemas:', error);
    throw error;
  }
};

// Function to fetch movies currently showing
export const getMovies = async () => {
  try {
    // For demo purposes, returning mock data
    // In a real application, you would make an API call to fetch movies
    const mockMovies: Movie[] = [
      {
        id: '1',
        title: 'Avengers: Endgame',
        posterUrl: 'https://example.com/avengers.jpg',
        genre: 'Action, Adventure, Sci-Fi',
        duration: '3h 1m',
        releaseDate: '2025-07-01'
      },
      {
        id: '2',
        title: 'The Lion King',
        posterUrl: 'https://example.com/lionking.jpg',
        genre: 'Animation, Adventure, Drama',
        duration: '1h 58m',
        releaseDate: '2025-07-10'
      },
      {
        id: '3',
        title: 'Jumanji: The Next Level',
        posterUrl: 'https://example.com/jumanji.jpg',
        genre: 'Action, Adventure, Comedy',
        duration: '2h 3m',
        releaseDate: '2025-06-15'
      }
    ];
    return mockMovies;
  } catch (error) {
    console.error('Error fetching movies:', error);
    throw error;
  }
};

// Function to fetch showtimes for a specific movie and/or cinema
export const getShowtimes = async (movieId?: string, cinemaId?: string, date?: string) => {
  try {
    // For demo purposes, returning mock data
    // In a real application, you would make an API call to fetch showtimes
    const mockShowtimes: Showtime[] = [
      {
        id: '1',
        movieId: '1',
        cinemaId: '1',
        startTime: '14:30',
        endTime: '17:30',
        date: '2025-07-19',
        price: 5000, // in Naira
        availableSeats: 120
      },
      {
        id: '2',
        movieId: '1',
        cinemaId: '1',
        startTime: '19:00',
        endTime: '22:00',
        date: '2025-07-19',
        price: 5500, // in Naira
        availableSeats: 85
      },
      {
        id: '3',
        movieId: '2',
        cinemaId: '2',
        startTime: '15:45',
        endTime: '17:43',
        date: '2025-07-19',
        price: 4500, // in Naira
        availableSeats: 95
      }
    ];

    // Filter showtimes based on provided parameters
    let filteredShowtimes = mockShowtimes;
    if (movieId) {
      filteredShowtimes = filteredShowtimes.filter(showtime => showtime.movieId === movieId);
    }
    if (cinemaId) {
      filteredShowtimes = filteredShowtimes.filter(showtime => showtime.cinemaId === cinemaId);
    }
    if (date) {
      filteredShowtimes = filteredShowtimes.filter(showtime => showtime.date === date);
    }

    return filteredShowtimes;
  } catch (error) {
    console.error('Error fetching showtimes:', error);
    throw error;
  }
};

// Function to book movie tickets
export const bookMovieTickets = async (bookingRequest: BookingRequest) => {
  try {
    // In a real application, you would make an API call to book tickets
    // For demo purposes, returning a mock booking confirmation
    const bookingConfirmation = {
      bookingId: `BK${Math.floor(Math.random() * 10000)}`,
      showtimeId: bookingRequest.showtimeId,
      seats: bookingRequest.seats,
      totalAmount: bookingRequest.seats.length * 5000, // assuming fixed price for demo
      customerInfo: bookingRequest.customerInfo,
      bookingDate: new Date().toISOString(),
      status: 'CONFIRMED'
    };

    return bookingConfirmation;
  } catch (error) {
    console.error('Error booking movie tickets:', error);
    throw error;
  }
};

// Function to send movie ticket confirmation email
export const sendTicketEmail = async (bookingDetails: any, userEmail: string) => {
  // This is a placeholder. In a real application, you would use an email service like SendGrid, Mailgun, etc.
  try {
    // Mock email sending for now
    console.log(`Sending movie ticket confirmation email to ${userEmail} for booking:`, bookingDetails);
    return { success: true, message: 'Email sent successfully' };
  } catch (error) {
    console.error('Error sending ticket confirmation email:', error);
    throw error;
  }
};
