import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

import '../models/movie.dart';
import '../services/movie_api_service.dart';
import '../services/favorites_service.dart';
import 'trailer_screen.dart';

class MovieDetailScreen extends StatefulWidget {
  final Movie movie;
  const MovieDetailScreen({super.key, required this.movie});

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  final MovieApiService _api = MovieApiService(
    apiKey: "6633285dff86017cf784f0f7ffcd1ec5",
  );

  // Service favorites Firebase
  final FavoritesService _fav = FavoritesService();

  List<dynamic> castList = [];
  bool isLoadingCast = true;

  @override
  void initState() {
    super.initState();
    _loadCast();
  }

  // ================= CAST =================
  Future<void> _loadCast() async {
    try {
      final data = await _api.fetchCast(widget.movie.id);
      if (!mounted) return;
      setState(() {
        castList = data;
        isLoadingCast = false;
      });
    } catch (_) {
      if (mounted) setState(() => isLoadingCast = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const imageBase = 'https://image.tmdb.org/t/p/w500';

    return Scaffold(
      backgroundColor: const Color(0xFF1A103C),
      body: CustomScrollView(
        slivers: [
          // ================= APP BAR =================
          SliverAppBar(
            expandedHeight: 400,
            pinned: true,
            backgroundColor: const Color(0xFF1A103C),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),

            // ICON TIM: đọc realtime Firestore xem movie có favorite hay không
            actions: [
              StreamBuilder<bool>(
                stream: _fav.watchIsFavorite(widget.movie.id),
                builder: (context, snap) {
                  final isFav = snap.data ?? false;

                  return IconButton(
                    icon: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? Colors.red : Colors.white,
                      size: 30,
                    ),
                    onPressed: () async {
                      try {
                        // Nếu đang favorite -> xoá; nếu chưa -> thêm
                        if (isFav) {
                          await _fav.remove(widget.movie.id);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Removed from Favorites 💔"),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          }
                        } else {
                          await _fav.add(widget.movie);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Added to Favorites ❤️"),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          }
                        }
                      } catch (e) {
                        // Thường lỗi nếu chưa login hoặc rules chặn
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Favorite error: $e")),
                          );
                        }
                      }
                    },
                  );
                },
              ),
              const SizedBox(width: 10),
            ],

            flexibleSpace: FlexibleSpaceBar(
              centerTitle: true,
              title: Text(
                widget.movie.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [Shadow(blurRadius: 10, color: Colors.black)],
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    '$imageBase${widget.movie.posterPath}',
                    fit: BoxFit.cover,
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xFF1A103C)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ================= CONTENT =================
          SliverList(
            delegate: SliverChildListDelegate([
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FadeInUp(
                      child: Row(
                        children: [
                          RatingBarIndicator(
                            rating: widget.movie.rating,
                            itemBuilder: (_, __) =>
                                const Icon(Icons.star, color: Colors.amber),
                            itemCount: 5,
                            itemSize: 20,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            "${widget.movie.rating.toStringAsFixed(1)} / 5.0",
                            style: const TextStyle(
                              color: Colors.grey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 25),
                    const Text(
                      "Overview",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.movie.overview.isNotEmpty
                          ? widget.movie.overview
                          : "No description available.",
                      style: const TextStyle(
                        color: Colors.white70,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 25),

                    // ================= CAST =================
                    const Text(
                      "Cast",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      height: 160,
                      child: isLoadingCast
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: Colors.deepPurple,
                              ),
                            )
                          : ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: castList.length,
                              itemBuilder: (_, index) {
                                final actor = castList[index];
                                return Container(
                                  width: 100,
                                  margin: const EdgeInsets.only(right: 15),
                                  child: Column(
                                    children: [
                                      ClipOval(
                                        child: actor['profile_path'] != null
                                            ? Image.network(
                                                'https://image.tmdb.org/t/p/w200${actor['profile_path']}',
                                                width: 80,
                                                height: 80,
                                                fit: BoxFit.cover,
                                              )
                                            : Container(
                                                width: 80,
                                                height: 80,
                                                color: Colors.grey,
                                                child: const Icon(
                                                  Icons.person,
                                                  color: Colors.white,
                                                ),
                                              ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        actor['name'],
                                        maxLines: 2,
                                        textAlign: TextAlign.center,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),

                    const SizedBox(height: 30),

                    // ================= TRAILER =================
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: () async {
                          final key = await _api.fetchTrailerKey(widget.movie.id);
                          if (key != null && context.mounted) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TrailerScreen(youtubeKey: key),
                              ),
                            );
                          } else if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Trailer not available"),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red[700],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.play_circle_fill, color: Colors.white),
                            SizedBox(width: 10),
                            Text(
                              "Watch Trailer",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}