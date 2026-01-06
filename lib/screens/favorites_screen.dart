import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

import '../models/movie.dart';
import '../services/favorites_service.dart';
import 'movie_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const imageBaseUrl = 'https://image.tmdb.org/t/p/w200';
    final FavoritesService fav = FavoritesService();

    return Scaffold(
      backgroundColor: const Color(0xFF1A103C),
      appBar: AppBar(
        title: const Text("My Favorites ❤️"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),

      // Lấy danh sách favorites từ Firestore theo uid
      body: StreamBuilder<List<Movie>>(
        stream: fav.watchFavorites(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.deepPurple),
            );
          }

          final favoriteMovies = snap.data ?? [];

          if (favoriteMovies.isEmpty) {
            return const Center(
              child: Text(
                "No favorites yet",
                style: TextStyle(color: Colors.white54),
              ),
            );
          }

          return ListView.builder(
            itemCount: favoriteMovies.length,
            itemBuilder: (context, index) {
              final movie = favoriteMovies[index];

              return Dismissible(
                key: Key(movie.id.toString()),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.delete, color: Colors.white, size: 30),
                ),

                // Vuốt xoá -> xoá trên Firestore luôn
                onDismissed: (_) => fav.remove(movie.id),

                child: ListTile(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MovieDetailScreen(movie: movie),
                      ),
                    );
                  },
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: movie.posterPath.isNotEmpty
                        ? Image.network(
                            '$imageBaseUrl${movie.posterPath}',
                            width: 50,
                            height: 75,
                            fit: BoxFit.cover,
                          )
                        : Container(width: 50, height: 75, color: Colors.grey),
                  ),
                  title: Text(
                    movie.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: RatingBarIndicator(
                    rating: movie.rating,
                    itemBuilder: (_, __) =>
                        const Icon(Icons.star, color: Colors.amber),
                    itemCount: 5,
                    itemSize: 14,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}