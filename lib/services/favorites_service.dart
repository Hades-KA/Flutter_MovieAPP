import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/movie.dart';

class FavoritesService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Lấy uid của user đang đăng nhập
  String get _uid {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('Chưa đăng nhập');
    }
    return user.uid;
  }

  /// Đường dẫn favorites theo từng user:
  /// users/{uid}/favorites/{movieId}
  CollectionReference<Map<String, dynamic>> get _favoritesCol =>
      _db.collection('users').doc(_uid).collection('favorites');

  /// Theo dõi realtime phim này có đang là favorite hay không
  Stream<bool> watchIsFavorite(int movieId) {
    return _favoritesCol
        .doc(movieId.toString())
        .snapshots()
        .map((doc) => doc.exists);
  }

  /// Thêm phim vào favorites của user hiện tại
  Future<void> add(Movie movie) async {
    await _favoritesCol.doc(movie.id.toString()).set({
      // Lưu theo key giống TMDB để Movie.fromJson đọc được
      'id': movie.id,
      'title': movie.title,
      'poster_path': movie.posterPath,
      'overview': movie.overview,
      'vote_average': movie.rating, // (tuỳ bạn, TMDB thường /10)
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Xoá phim khỏi favorites
  Future<void> remove(int movieId) async {
    await _favoritesCol.doc(movieId.toString()).delete();
  }

  /// Lấy danh sách favorites realtime để hiển thị màn "My Favorites"
  Stream<List<Movie>> watchFavorites() {
    return _favoritesCol
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Movie.fromJson(doc.data())).toList();
    });
  }
}