import 'package:flutter/material.dart';
import 'package:netflix_clone_app/home_page.dart';
import 'package:netflix_clone_app/movie_details_page.dart';

class MovieRow extends StatelessWidget {
  final String title;
  final List<Movie> movies;

  const MovieRow({
    super.key,
    required this.title,
    required this.movies,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 10.0, top: 20.0, bottom: 10.0),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        SizedBox(
          height: 220, 
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: movies.length,
            itemBuilder: (context, index) {
              final movie = movies[index];
              return MovieTile(movie: movie);
            },
          ),
        ),
      ],
    );
  }
}


class MovieTile extends StatefulWidget {
  final Movie movie;

  const MovieTile({super.key, required this.movie});

  @override
  State<MovieTile> createState() => _MovieTileState();
}

class _MovieTileState extends State<MovieTile> {
  
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final posterUrl = 'https://image.tmdb.org/t/p/w500${widget.movie.posterPath}';

   
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200), // Animation speed
        curve: Curves.easeInOut, // Smooth animation style
        margin: const EdgeInsets.symmetric(horizontal: 8.0),
        transform: Matrix4.identity()..scale(_isHovered ? 1.1 : 1.0),
        
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: Colors.black.withAlpha(150),
                    blurRadius: 10,
                    spreadRadius: 2,
                  )
                ]
              : [],
        ),
        
        child: GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => MovieDetailsPage(movie: widget.movie),
              ),
            );
          },
          // ClipRRect rounds the corners of the image
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              posterUrl,
              width: 130,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }
}