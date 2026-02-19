import axios from 'axios';

// Base URL for the API
const API_BASE_URL = '/api/ticketing';

// Transportation API

export const searchFlights = async (origin: string, destination: string, date: string, adults: number = 1) => {
  const response = await axios.get(`${API_BASE_URL}/flights/search`, {
    params: { origin, destination, date, adults }
  });
  return response.data;
};

export const getFlightPrice = async (flightOfferId: string) => {
  const response = await axios.get(`${API_BASE_URL}/flights/${flightOfferId}/price`);
  return response.data;
};

export const bookFlight = async (flightOfferId: string, passengers: any, paymentInfo: any) => {
  const response = await axios.post(`${API_BASE_URL}/flights/book`, {
    flightOfferId,
    passengers,
    paymentInfo
  });
  return response.data;
};

// Movie API

export const getCinemas = async () => {
  const response = await axios.get(`${API_BASE_URL}/movies/cinemas`);
  return response.data;
};

export const getMovies = async () => {
  const response = await axios.get(`${API_BASE_URL}/movies`);
  return response.data;
};

export const getShowtimes = async (movieId?: string, cinemaId?: string, date?: string) => {
  const response = await axios.get(`${API_BASE_URL}/movies/showtimes`, {
    params: { movieId, cinemaId, date }
  });
  return response.data;
};

export const bookMovieTickets = async (
  showtimeId: string,
  seats: string[],
  customerInfo: any,
  paymentInfo: any
) => {
  const response = await axios.post(`${API_BASE_URL}/movies/book`, {
    showtimeId,
    seats,
    customerInfo,
    paymentInfo
  });
  return response.data;
};

// Concert API

export const getVenues = async () => {
  const response = await axios.get(`${API_BASE_URL}/concerts/venues`);
  return response.data;
};

export const getArtists = async () => {
  const response = await axios.get(`${API_BASE_URL}/concerts/artists`);
  return response.data;
};

export const getConcerts = async (
  artistId?: string,
  venueId?: string,
  fromDate?: string,
  toDate?: string
) => {
  const response = await axios.get(`${API_BASE_URL}/concerts`, {
    params: { artistId, venueId, fromDate, toDate }
  });
  return response.data;
};

export const bookConcertTickets = async (
  concertId: string,
  numberOfTickets: number,
  customerInfo: any,
  paymentInfo: any
) => {
  const response = await axios.post(`${API_BASE_URL}/concerts/book`, {
    concertId,
    numberOfTickets,
    customerInfo,
    paymentInfo
  });
  return response.data;
};
