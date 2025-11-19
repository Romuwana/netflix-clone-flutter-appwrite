import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'dart:convert';
import 'package:netflix_clone_app/my_list_page.dart';
import 'package:netflix_clone_app/movie_row.dart';
import 'package:netflix_clone_app/main.dart';
import 'package:netflix_clone_app/movie_details_page.dart';

// --- Appwrite Connection ---
Client client = Client()
    .setEndpoint('http://localhost/v1')
    .setProject('690bafd300141b778f21')
    .setSelfSigned(status: true);

Functions functions = Functions(client);
Account account = Account(client);
Databases databases = Databases(client);

const String databaseId = '6914e2820003ffda5320';
const String collectionId = 'savedmovies'; 

const String trendingFunctionId = '69139a44000ac3896aca';
const String topRatedFunctionId = '6915e0e7000e3e458e74';
const String upcomingFunctionId = '6915e3100038915c0d04';


class Movie {
  final String title;
  final String posterPath;
  final String backdropPath;
  final String movieId;
  final String overview;

  Movie({
    required this.title,
    required this.posterPath,
    required this.backdropPath,
    required this.movieId,
    required this.overview,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      title: json['title'] ?? 'No Title',
      posterPath: json['poster_path'] ?? '',
      backdropPath: json['backdrop_path'] ?? json['poster_path'] ?? '',
      movieId: json['id'].toString(),
      overview: json['overview'] ?? 'No overview available.',
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Movie> _trendingMovies = [];
  List<Movie> _topRatedMovies = [];
  List<Movie> _upcomingMovies = [];

  bool _isLoading = true;
  String _error = '';
  models.User? _currentUser;

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<List<Movie>> _fetchMovies(String functionId) async {
    final result = await functions.createExecution(functionId: functionId);
    final jsonResponse = json.decode(result.responseBody);
    final List movieResults = jsonResponse['results'];
    final List<Movie> movies = movieResults
        .map((movieJson) => Movie.fromJson(movieJson))
        .where((movie) => movie.posterPath.isNotEmpty)
        .toList();
    return movies;
  }

  Future<void> _loadAllData() async {
    setState(() => _isLoading = true);
    try {
      _currentUser = await account.get();
      final results = await Future.wait([
        _fetchMovies(trendingFunctionId),
        _fetchMovies(topRatedFunctionId),
        _fetchMovies(upcomingFunctionId),
      ]);

      setState(() {
        _trendingMovies = results[0];
        _topRatedMovies = results[1];
        _upcomingMovies = results[2];
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = "Error: $e";
        _isLoading = false;
      });
      print(e);
    }
  }

 
  Widget _buildHeroContent(Movie movie) {
    final imageUrl = 'https://image.tmdb.org/t/p/original${movie.backdropPath}';
    
    return Stack(
      alignment: Alignment.center,
      fit: StackFit.expand, 
      children: [
        
        Image.network(
          imageUrl,
          fit: BoxFit.cover,
        ),
        
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.transparent, Colors.black],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.5, 1.0], 
            ),
          ),
        ),
        
        Positioned(
          bottom: 20,
          left: 0,
          right: 0,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Text(
                  movie.title.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    shadows: [Shadow(blurRadius: 10, color: Colors.black)],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.play_arrow, color: Colors.black),
                    label: const Text('Play', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
                  ),
                  const SizedBox(width: 20),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => MovieDetailsPage(movie: movie)),
                      );
                    },
                    icon: const Icon(Icons.info_outline, color: Colors.white),
                    label: const Text('More Info', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.grey.withAlpha(150)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Colors.red))
        : CustomScrollView(
            slivers: [
              
              SliverAppBar(
                backgroundColor: Colors.black,
                expandedHeight: 500.0, 
                pinned: true, // The "ROMU-FLIX" bar will stick to the top
                floating: false,
                
                
                flexibleSpace: FlexibleSpaceBar(
                  background: _trendingMovies.isNotEmpty 
                      ? _buildHeroContent(_trendingMovies.first)
                      : Container(color: Colors.black),
                ),

                
                title: const Text(
                  'ROMU-FLIX',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                    shadows: [Shadow(blurRadius: 5, color: Colors.black)],
                  ),
                ),
                
                actions: [
                  IconButton(
                    icon: const Icon(Icons.search, color: Colors.white),
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Search coming soon!')),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.bookmark, color: Colors.white),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const MyListPage()),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout, color: Colors.white),
                    onPressed: () async {
                      await account.deleteSession(sessionId: 'current');
                      if (mounted) {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => const LoginPage()),
                        );
                      }
                    },
                  )
                ],
              ),

              
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    if (_trendingMovies.isNotEmpty)
                      MovieRow(title: 'Trending Now', movies: _trendingMovies),
                    if (_topRatedMovies.isNotEmpty)
                      MovieRow(title: 'Top Rated', movies: _topRatedMovies),
                    if (_upcomingMovies.isNotEmpty)
                      MovieRow(title: 'Upcoming', movies: _upcomingMovies),
                    const SizedBox(height: 50),
                  ],
                ),
              ),
            ],
          ),
    );
  }
}