import express from 'express';
import * as ticketingService from '../../services/ticketing';

const router = express.Router();

// Transportation Routes
router.get('/flights/search', async (req, res) => {
  try {
    const { origin, destination, date, adults } = req.query;
    const flights = await ticketingService.searchFlights(
      origin as string,
      destination as string,
      date as string,
      adults ? parseInt(adults as string) : 1
    );
    res.json(flights);
  } catch (error) {
    console.error('Error searching flights:', error);
    res.status(500).json({ error: 'Failed to search flights' });
  }
});

router.get('/flights/:id/price', async (req, res) => {
  try {
    const flightOfferId = req.params.id;
    // Assuming the frontend sends the entire flight offer in the request body
    const flightOffer = req.body.flightOffer;
    const price = await ticketingService.getFlightPrice(flightOffer);
    res.json(price);
  } catch (error) {
    console.error('Error getting flight price:', error);
    res.status(500).json({ error: 'Failed to get flight price' });
  }
});

router.post('/flights/book', async (req, res) => {
  try {
    const { flightOfferId, passengers, paymentInfo } = req.body;
    // Assuming the frontend sends the entire flight offer in the request body
    const flightOffer = req.body.flightOffer;
    const booking = await ticketingService.bookFlight(flightOffer, passengers);
    
    // Send confirmation email
    const userEmail = passengers[0].email;
    await ticketingService.sendConfirmationEmail(booking, userEmail);
    
    res.json(booking);
  } catch (error) {
    console.error('Error booking flight:', error);
    res.status(500).json({ error: 'Failed to book flight' });
  }
});

// Movie Routes
router.get('/movies/cinemas', async (req, res) => {
  try {
    const cinemas = await ticketingService.getCinemas();
    res.json(cinemas);
  } catch (error) {
    console.error('Error fetching cinemas:', error);
    res.status(500).json({ error: 'Failed to fetch cinemas' });
  }
});

router.get('/movies', async (req, res) => {
  try {
    const movies = await ticketingService.getMovies();
    res.json(movies);
  } catch (error) {
    console.error('Error fetching movies:', error);
    res.status(500).json({ error: 'Failed to fetch movies' });
  }
});

router.get('/movies/showtimes', async (req, res) => {
  try {
    const { movieId, cinemaId, date } = req.query;
    const showtimes = await ticketingService.getShowtimes(
      movieId as string,
      cinemaId as string,
      date as string
    );
    res.json(showtimes);
  } catch (error) {
    console.error('Error fetching showtimes:', error);
    res.status(500).json({ error: 'Failed to fetch showtimes' });
  }
});

router.post('/movies/book', async (req, res) => {
  try {
    const { showtimeId, seats, customerInfo, paymentInfo } = req.body;
    const booking = await ticketingService.bookMovieTickets({
      showtimeId,
      seats,
      customerInfo,
      paymentInfo
    });
    
    // Send confirmation email
    await ticketingService.sendTicketEmail(booking, customerInfo.email);
    
    res.json(booking);
  } catch (error) {
    console.error('Error booking movie tickets:', error);
    res.status(500).json({ error: 'Failed to book movie tickets' });
  }
});

// Concert Routes
router.get('/concerts/venues', async (req, res) => {
  try {
    const venues = await ticketingService.getVenues();
    res.json(venues);
  } catch (error) {
    console.error('Error fetching venues:', error);
    res.status(500).json({ error: 'Failed to fetch venues' });
  }
});

router.get('/concerts/artists', async (req, res) => {
  try {
    const artists = await ticketingService.getArtists();
    res.json(artists);
  } catch (error) {
    console.error('Error fetching artists:', error);
    res.status(500).json({ error: 'Failed to fetch artists' });
  }
});

router.get('/concerts', async (req, res) => {
  try {
    const { artistId, venueId, fromDate, toDate } = req.query;
    const concerts = await ticketingService.getConcerts(
      artistId as string,
      venueId as string,
      fromDate as string,
      toDate as string
    );
    res.json(concerts);
  } catch (error) {
    console.error('Error fetching concerts:', error);
    res.status(500).json({ error: 'Failed to fetch concerts' });
  }
});

router.post('/concerts/book', async (req, res) => {
  try {
    const { concertId, numberOfTickets, customerInfo, paymentInfo } = req.body;
    const booking = await ticketingService.bookConcertTickets({
      concertId,
      numberOfTickets,
      customerInfo,
      paymentInfo
    });
    
    // Send confirmation email
    await ticketingService.sendConcertTicketEmail(booking, customerInfo.email);
    
    res.json(booking);
  } catch (error) {
    console.error('Error booking concert tickets:', error);
    res.status(500).json({ error: 'Failed to book concert tickets' });
  }
});

export default router;
