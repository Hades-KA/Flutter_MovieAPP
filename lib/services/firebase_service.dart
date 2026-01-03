import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/movie.dart';

class FirebaseService {
  final _db = FirebaseFirestore.instance;

  // demo user (sau này thay bằng auth)
  final String userId = "demo_user";

  // ===== ADD FAVORITE =====
  Future<void> addFavorite(Movie movie) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(movie.id.toString())
        .set({
          'id': movie.id,
          'title': movie.title,
          'posterPath': movie.posterPath,
          'overview': movie.overview,
          'rating': movie.rating,
          'createdAt': FieldValue.serverTimestamp(),
        });
  }

  // ===== REMOVE FAVORITE =====
  Future<void> removeFavorite(int movieId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(movieId.toString())
        .delete();
  }

  // ===== CHECK FAVORITE =====
  Future<bool> isFavorite(int movieId) async {
    final doc = await _db
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(movieId.toString())
        .get();
    return doc.exists;
  }

  // ===== GET FAVORITES =====
  Stream<List<Movie>> getFavorites() {
    return _db
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Movie.fromJson(doc.data())).toList(),
        );
  }
}
