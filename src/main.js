import fetch from 'node-fetch';

export default async ({ req, res, log, error }) => {
  // 1. Get the secret API key
  const tmdbApiKey = process.env.TMDB_API_KEY;

  if (!tmdbApiKey) {
    error('TMDB_API_KEY is not set in function variables.');
    return res.json({ ok: false, message: 'Server configuration error.' });
  }

  // 2. Get the movieId from the request body
  let movieId;
  try {
    const body = JSON.parse(req.body);
    movieId = body.movieId;
    if (!movieId) {
      throw new Error("Missing 'movieId' in request body");
    }
  } catch (e) {
    error('Failed to parse request body:', e.message);
    return res.json({ ok: false, message: e.message });
  }

  // 3. Call the TMDB API for that specific movie
  try {
    const url = `https://api.themoviedb.org/3/movie/${movieId}?api_key=${tmdbApiKey}`;
    log(`Fetching: ${url}`);

    const response = await fetch(url);
    const data = await response.json();

    // 4. Send the full movie details back
    return res.json(data);

  } catch (e) {
    error('Failed to fetch from TMDB:', e);
    return res.json({ ok: false, message: 'Failed to fetch movie details.' });
  }
};