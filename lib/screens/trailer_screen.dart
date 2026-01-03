import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

class TrailerScreen extends StatefulWidget {
  final String youtubeKey;
  const TrailerScreen({super.key, required this.youtubeKey});

  @override
  State<TrailerScreen> createState() => _TrailerScreenState();
}

class _TrailerScreenState extends State<TrailerScreen> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    // Cấu hình trình phát video chuẩn cho Web
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.youtubeKey,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        mute: false,
      ),
    );
  }

  @override
  void dispose() {
    // Đóng video khi thoát màn hình
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Nền đen như rạp phim
      appBar: AppBar(
        backgroundColor: Colors.transparent, // Thanh tiêu đề trong suốt
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white, size: 30),
          onPressed: () => Navigator.pop(context), // Nút đóng
        ),
      ),
      body: Center(
        child: SizedBox(
          width:
              MediaQuery.of(context).size.width *
              0.9, // Chiều rộng 90% màn hình
          child: AspectRatio(
            aspectRatio: 16 / 9, // Tỷ lệ chuẩn video YouTube
            child: YoutubePlayer(controller: _controller, aspectRatio: 16 / 9),
          ),
        ),
      ),
    );
  }
}
