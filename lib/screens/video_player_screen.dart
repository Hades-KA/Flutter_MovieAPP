import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({super.key});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;

  @override
  void initState() {
    super.initState();
    initializePlayer();
  }

  Future<void> initializePlayer() async {
    // Đây là link phim mẫu (Open Source) để demo
    // Bạn có thể thay bằng link .mp4 khác nếu muốn
    _videoPlayerController = VideoPlayerController.networkUrl(
      Uri.parse(
        'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
      ),
    );

    await _videoPlayerController.initialize();

    _chewieController = ChewieController(
      videoPlayerController: _videoPlayerController,
      autoPlay: true, // Tự động chạy khi mở
      looping: false,
      aspectRatio: 16 / 9,
      // Chỉnh giao diện cho ngầu (màu tím theo app)
      materialProgressColors: ChewieProgressColors(
        playedColor: Colors.deepPurple,
        handleColor: Colors.deepPurpleAccent,
        backgroundColor: Colors.grey,
        bufferedColor: Colors.white30,
      ),
      placeholder: const Center(
        child: CircularProgressIndicator(color: Colors.deepPurple),
      ),
      errorBuilder: (context, errorMessage) {
        return Center(
          child: Text(
            errorMessage,
            style: const TextStyle(color: Colors.white),
          ),
        );
      },
    );

    setState(() {});
  }

  @override
  void dispose() {
    // Nhớ tắt video khi thoát để đỡ tốn Ram
    _videoPlayerController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A103C), // Màu nền tím than
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A103C),
        leading: const BackButton(color: Colors.white),
        title: const Text(
          "Watching Movie",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Center(
        child:
            _chewieController != null &&
                _chewieController!.videoPlayerController.value.isInitialized
            ? Chewie(controller: _chewieController!)
            : const CircularProgressIndicator(color: Colors.deepPurple),
      ),
    );
  }
}
