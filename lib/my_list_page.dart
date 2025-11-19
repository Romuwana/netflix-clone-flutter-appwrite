import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;

// --- Appwrite Connection ---
Client client = Client()
    .setEndpoint('http://localhost/v1')
    .setProject('690bafd300141b778f21') // Your Project ID
    .setSelfSigned(status: true);

Account account = Account(client);
Databases databases = Databases(client);

// --- NEW: Add your IDs here ---
const String DATABASE_ID = '6914e2820003ffda5320';
const String COLLECTION_ID = 'savedmovies';

// --- NEW: A data class for our Saved Movie ---
// This is simpler than the TMDB one
class SavedMovie {
  final String title;
  final String posterPath;
  final String documentId; // We need this to delete it

  SavedMovie({
    required this.title,
    required this.posterPath,
    required this.documentId,
  });

  // A constructor to create a SavedMovie from an Appwrite document
  factory SavedMovie.fromDocument(models.Document doc) {
    return SavedMovie(
      title: doc.data['title'],
      posterPath: doc.data['posterPath'],
      documentId: doc.$id, // Get the document's unique ID
    );
  }
}

class MyListPage extends StatefulWidget {
  const MyListPage({super.key});

  @override
  State<MyListPage> createState() => _MyListPageState();
}

class _MyListPageState extends State<MyListPage> {
  List<SavedMovie> _myList = [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _fetchMyList();
  }

  // Fetches movies from our database ---
  Future<void> _fetchMyList() async {
    try {
      // 1. Get the current user
      final user = await account.get();
      final result = await databases.listDocuments(
        databaseId: DATABASE_ID,
        collectionId: COLLECTION_ID,
        // This is the most important part:
        // It finds only documents where 'userId' matches the logged-in user's ID
        queries: [
          Query.equal('userId', user.$id),
        ],
      );

      // 3. Convert the documents into SavedMovie objects
      final movies = result.documents
          .map((doc) => SavedMovie.fromDocument(doc))
          .toList();

      setState(() {
        _myList = movies;
        _isLoading = false;
      });
    } on AppwriteException catch (e) {
      setState(() {
        _error = "Error: ${e.message}";
        _isLoading = false;
      });
    }
  }

  // delete a movie 
  Future<void> _deleteMovie(String documentId, String title) async {
    try {
      await databases.deleteDocument(
        databaseId: DATABASE_ID,
        collectionId: COLLECTION_ID,
        documentId: documentId,
      );

      // Remove the movie from my list
      setState(() {
        _myList.removeWhere((movie) => movie.documentId == documentId);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$title removed from your list'),
          backgroundColor: Colors.green,
        ),
      );
    } on AppwriteException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error removing movie: ${e.message}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My List'),
        backgroundColor: Colors.black,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error.isNotEmpty) {
      return Center(child: Text(_error));
    }

    if (_myList.isEmpty) {
      return const Center(child: Text('You have no movies saved yet.'));
    }

    
    return GridView.builder(
      padding: const EdgeInsets.all(10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.7,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: _myList.length,
      itemBuilder: (context, index) {
        final movie = _myList[index];
        // We already saved the full path, but let's be safe
        final posterUrl = movie.posterPath.startsWith('http')
            ? movie.posterPath
            : 'https://image.tmdb.org/t/p/w500${movie.posterPath}';

        return Stack(
          children: [
            Image.network(
              posterUrl,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),

            Positioned(
              top: 4,
              right: 4,
              child: IconButton(
                onPressed: () => _deleteMovie(movie.documentId, movie.title),
                icon: const Icon(
                  Icons.remove_circle, // A "remove" icon
                  color: Colors.red,
                  size: 28,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black.withOpacity(0.5),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}