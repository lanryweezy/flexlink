import React, { useState, useEffect } from 'react';
import {
  searchFlights,
  getCinemas,
  getMovies,
  getShowtimes,
  getVenues,
  getArtists,
  getConcerts
} from '../api/ticketingApiClient';

// Types
interface SearchParams {
  flightOrigin: string;
  flightDestination: string;
  flightDate: string;
  movieId?: string;
  cinemaId?: string;
  movieDate?: string;
  artistId?: string;
  venueId?: string;
  concertFromDate?: string;
  concertToDate?: string;
}

const TicketingDashboard: React.FC = () => {
  // State
  const [activeTab, setActiveTab] = useState<'flights' | 'movies' | 'concerts'>('flights');
  const [searchParams, setSearchParams] = useState<SearchParams>({
    flightOrigin: 'LOS',
    flightDestination: 'ABV',
    flightDate: '2025-07-31',
    movieDate: '2025-07-31',
    concertFromDate: '2025-07-31',
    concertToDate: '2025-12-31'
  });
  
  const [flights, setFlights] = useState<any[]>([]);
  const [cinemas, setCinemas] = useState<any[]>([]);
  const [movies, setMovies] = useState<any[]>([]);
  const [showtimes, setShowtimes] = useState<any[]>([]);
  const [venues, setVenues] = useState<any[]>([]);
  const [artists, setArtists] = useState<any[]>([]);
  const [concerts, setConcerts] = useState<any[]>([]);
  
  const [loading, setLoading] = useState<boolean>(false);
  const [error, setError] = useState<string | null>(null);

  // Load initial data
  useEffect(() => {
    const loadInitialData = async () => {
      try {
        // Load cinemas, movies, venues, and artists data when component mounts
        const [cinemaData, movieData, venueData, artistData] = await Promise.all([
          getCinemas(),
          getMovies(),
          getVenues(),
          getArtists()
        ]);
        
        setCinemas(cinemaData);
        setMovies(movieData);
        setVenues(venueData);
        setArtists(artistData);
      } catch (err) {
        console.error('Error loading initial data:', err);
        setError('Failed to load initial data. Please try again.');
      }
    };
    
    loadInitialData();
  }, []);

  // Handle search param changes
  const handleParamChange = (e: React.ChangeEvent<HTMLInputElement | HTMLSelectElement>) => {
    const { name, value } = e.target;
    setSearchParams(prev => ({ ...prev, [name]: value }));
  };

  // Search flights
  const handleFlightSearch = async () => {
    setLoading(true);
    setError(null);
    try {
      const flightResults = await searchFlights(
        searchParams.flightOrigin,
        searchParams.flightDestination,
        searchParams.flightDate
      );
      setFlights(flightResults.data || []);
    } catch (err) {
      console.error('Error searching flights:', err);
      setError('Failed to search flights. Please try again.');
    } finally {
      setLoading(false);
    }
  };

  // Search movie showtimes
  const handleMovieSearch = async () => {
    setLoading(true);
    setError(null);
    try {
      const showtimeResults = await getShowtimes(
        searchParams.movieId,
        searchParams.cinemaId,
        searchParams.movieDate
      );
      setShowtimes(showtimeResults || []);
    } catch (err) {
      console.error('Error searching showtimes:', err);
      setError('Failed to search showtimes. Please try again.');
    } finally {
      setLoading(false);
    }
  };

  // Search concerts
  const handleConcertSearch = async () => {
    setLoading(true);
    setError(null);
    try {
      const concertResults = await getConcerts(
        searchParams.artistId,
        searchParams.venueId,
        searchParams.concertFromDate,
        searchParams.concertToDate
      );
      setConcerts(concertResults || []);
    } catch (err) {
      console.error('Error searching concerts:', err);
      setError('Failed to search concerts. Please try again.');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="ticketing-dashboard">
      <h1>Ticketing Dashboard</h1>
      
      {/* Tab Navigation */}
      <div className="tabs">
        <button 
          className={activeTab === 'flights' ? 'active' : ''} 
          onClick={() => setActiveTab('flights')}
        >
          Flights
        </button>
        <button 
          className={activeTab === 'movies' ? 'active' : ''} 
          onClick={() => setActiveTab('movies')}
        >
          Movies
        </button>
        <button 
          className={activeTab === 'concerts' ? 'active' : ''} 
          onClick={() => setActiveTab('concerts')}
        >
          Concerts
        </button>
      </div>
      
      {/* Error Display */}
      {error && <div className="error-message">{error}</div>}
      
      {/* Flight Search */}
      {activeTab === 'flights' && (
        <div className="tab-content">
          <h2>Flight Search</h2>
          <div className="search-form">
            <div className="form-group">
              <label>Origin (Airport Code):</label>
              <input 
                type="text" 
                name="flightOrigin" 
                value={searchParams.flightOrigin} 
                onChange={handleParamChange}
                placeholder="LOS"
              />
            </div>
            <div className="form-group">
              <label>Destination (Airport Code):</label>
              <input 
                type="text" 
                name="flightDestination" 
                value={searchParams.flightDestination} 
                onChange={handleParamChange}
                placeholder="ABV"
              />
            </div>
            <div className="form-group">
              <label>Date:</label>
              <input 
                type="date" 
                name="flightDate" 
                value={searchParams.flightDate} 
                onChange={handleParamChange}
              />
            </div>
            <button 
              onClick={handleFlightSearch} 
              disabled={loading}
            >
              {loading ? 'Searching...' : 'Search Flights'}
            </button>
          </div>
          
          {/* Results */}
          {flights.length > 0 && (
            <div className="results">
              <h3>Search Results</h3>
              <div className="results-list">
                {flights.map((flight, index) => (
                  <div key={index} className="result-card">
                    <h4>Flight {flight.id}</h4>
                    <p>Price: {flight.price.currency} {flight.price.total}</p>
                    {flight.itineraries[0]?.segments[0] && (
                      <>
                        <p>
                          From: {flight.itineraries[0].segments[0].departure.iataCode} at {flight.itineraries[0].segments[0].departure.at}
                        </p>
                        <p>
                          To: {flight.itineraries[0].segments[0].arrival.iataCode} at {flight.itineraries[0].segments[0].arrival.at}
                        </p>
                      </>
                    )}
                    <button>Book This Flight</button>
                  </div>
                ))}
              </div>
            </div>
          )}
        </div>
      )}
      
      {/* Movie Search */}
      {activeTab === 'movies' && (
        <div className="tab-content">
          <h2>Movie Tickets</h2>
          <div className="search-form">
            <div className="form-group">
              <label>Movie:</label>
              <select 
                name="movieId" 
                value={searchParams.movieId || ''} 
                onChange={handleParamChange}
              >
                <option value="">All Movies</option>
                {movies.map(movie => (
                  <option key={movie.id} value={movie.id}>
                    {movie.title}
                  </option>
                ))}
              </select>
            </div>
            <div className="form-group">
              <label>Cinema:</label>
              <select 
                name="cinemaId" 
                value={searchParams.cinemaId || ''} 
                onChange={handleParamChange}
              >
                <option value="">All Cinemas</option>
                {cinemas.map(cinema => (
                  <option key={cinema.id} value={cinema.id}>
                    {cinema.name}
                  </option>
                ))}
              </select>
            </div>
            <div className="form-group">
              <label>Date:</label>
              <input 
                type="date" 
                name="movieDate" 
                value={searchParams.movieDate} 
                onChange={handleParamChange}
              />
            </div>
            <button 
              onClick={handleMovieSearch} 
              disabled={loading}
            >
              {loading ? 'Searching...' : 'Search Showtimes'}
            </button>
          </div>
          
          {/* Results */}
          {showtimes.length > 0 && (
            <div className="results">
              <h3>Showtimes</h3>
              <div className="results-list">
                {showtimes.map(showtime => (
                  <div key={showtime.id} className="result-card">
                    <h4>
                      {movies.find(m => m.id === showtime.movieId)?.title || 'Movie'} at {cinemas.find(c => c.id === showtime.cinemaId)?.name || 'Cinema'}
                    </h4>
                    <p>Date: {showtime.date}</p>
                    <p>Time: {showtime.startTime} - {showtime.endTime}</p>
                    <p>Price: ₦{showtime.price}</p>
                    <p>Available Seats: {showtime.availableSeats}</p>
                    <button>Book Tickets</button>
                  </div>
                ))}
              </div>
            </div>
          )}
        </div>
      )}
      
      {/* Concert Search */}
      {activeTab === 'concerts' && (
        <div className="tab-content">
          <h2>Concert Tickets</h2>
          <div className="search-form">
            <div className="form-group">
              <label>Artist:</label>
              <select 
                name="artistId" 
                value={searchParams.artistId || ''} 
                onChange={handleParamChange}
              >
                <option value="">All Artists</option>
                {artists.map(artist => (
                  <option key={artist.id} value={artist.id}>
                    {artist.name}
                  </option>
                ))}
              </select>
            </div>
            <div className="form-group">
              <label>Venue:</label>
              <select 
                name="venueId" 
                value={searchParams.venueId || ''} 
                onChange={handleParamChange}
              >
                <option value="">All Venues</option>
                {venues.map(venue => (
                  <option key={venue.id} value={venue.id}>
                    {venue.name}
                  </option>
                ))}
              </select>
            </div>
            <div className="form-group">
              <label>From Date:</label>
              <input 
                type="date" 
                name="concertFromDate" 
                value={searchParams.concertFromDate} 
                onChange={handleParamChange}
              />
            </div>
            <div className="form-group">
              <label>To Date:</label>
              <input 
                type="date" 
                name="concertToDate" 
                value={searchParams.concertToDate} 
                onChange={handleParamChange}
              />
            </div>
            <button 
              onClick={handleConcertSearch} 
              disabled={loading}
            >
              {loading ? 'Searching...' : 'Search Concerts'}
            </button>
          </div>
          
          {/* Results */}
          {concerts.length > 0 && (
            <div className="results">
              <h3>Concerts</h3>
              <div className="results-list">
                {concerts.map(concert => (
                  <div key={concert.id} className="result-card">
                    <h4>{concert.name}</h4>
                    <p>Artist: {artists.find(a => a.id === concert.artistId)?.name || 'Unknown'}</p>
                    <p>Venue: {venues.find(v => v.id === concert.venueId)?.name || 'Unknown'}</p>
                    <p>Date: {concert.date}</p>
                    <p>Time: {concert.time}</p>
                    <p>Ticket Price: ₦{concert.ticketPrice}</p>
                    <p>Available Tickets: {concert.availableTickets}</p>
                    <button>Book Tickets</button>
                  </div>
                ))}
              </div>
            </div>
          )}
        </div>
      )}
      
      <style jsx>{`
        .ticketing-dashboard {
          font-family: Arial, sans-serif;
          max-width: 1200px;
          margin: 0 auto;
          padding: 20px;
        }
        
        .tabs {
          display: flex;
          margin-bottom: 20px;
          border-bottom: 1px solid #ccc;
        }
        
        .tabs button {
          padding: 10px 20px;
          border: none;
          background: none;
          cursor: pointer;
          font-size: 16px;
        }
        
        .tabs button.active {
          border-bottom: 3px solid #0070f3;
          color: #0070f3;
          font-weight: bold;
        }
        
        .tab-content {
          padding: 20px 0;
        }
        
        .search-form {
          background: #f5f5f5;
          padding: 20px;
          border-radius: 8px;
          margin-bottom: 20px;
        }
        
        .form-group {
          margin-bottom: 15px;
        }
        
        .form-group label {
          display: block;
          margin-bottom: 5px;
          font-weight: bold;
        }
        
        input, select {
          width: 100%;
          padding: 8px;
          border: 1px solid #ddd;
          border-radius: 4px;
        }
        
        button {
          background: #0070f3;
          color: white;
          border: none;
          padding: 10px 20px;
          border-radius: 4px;
          cursor: pointer;
          font-size: 16px;
        }
        
        button:disabled {
          background: #cccccc;
        }
        
        .error-message {
          background: #ffebee;
          color: #c62828;
          padding: 10px;
          border-radius: 4px;
          margin-bottom: 20px;
        }
        
        .results-list {
          display: grid;
          grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
          gap: 20px;
        }
        
        .result-card {
          border: 1px solid #ddd;
          border-radius: 8px;
          padding: 15px;
          box-shadow: 0 2px 4px rgba(0,0,0,0.1);
        }
        
        .result-card h4 {
          margin-top: 0;
          color: #0070f3;
        }
        
        .result-card button {
          margin-top: 10px;
          width: 100%;
        }
      `}</style>
    </div>
  );
};

export default TicketingDashboard;
