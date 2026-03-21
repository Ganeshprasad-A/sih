import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'package:video_player/video_player.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/plant_model.dart';

class PlantDetailScreen extends StatefulWidget {
  final Plant plant;

  const PlantDetailScreen({Key? key, required this.plant}) : super(key: key);

  @override
  State<PlantDetailScreen> createState() => _PlantDetailScreenState();
}

class _PlantDetailScreenState extends State<PlantDetailScreen> {
  late VideoPlayerController _videoController;
  late AudioPlayer _audioPlayer;
  bool _isPlayingAudio = false;

  @override
  void initState() {
    super.initState();

    // Initialize video controller
    _videoController = VideoPlayerController.network(widget.plant.videoUrl)
      ..initialize().then((_) {
        setState(() {}); // Rebuild UI after initialization
      });

    // Initialize audio player
    _audioPlayer = AudioPlayer();
  }

  @override
  void dispose() {
    _videoController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: Text(widget.plant.name),
      centerTitle: true,
      backgroundColor: Colors.green.shade900,
    ),
    body: ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        // Plant Image
        ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Image.network(
            widget.plant.imageUrl,
            height: 200,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => const Center(
              child: Text("No image available."),
            ),
          ),
        ),
        const SizedBox(height: 16.0),
        // Plant Description
        Text(
          widget.plant.description,
          style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                fontSize: 16,
                height: 1.5,
              ),
          textAlign: TextAlign.justify,
        ),
        const Divider(height: 32, color: Colors.green),

        // 3D Model Section
        if (widget.plant.modelUrl.isNotEmpty && widget.plant.modelUrl.endsWith('.glb'))
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "3D Model:",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8.0),
              Container(
                height: 300,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.green.shade900),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ModelViewer(
                  src: widget.plant.modelUrl,
                  alt: "A 3D model of ${widget.plant.name}",
                  ar: false,
                  autoRotate: true,
                  cameraControls: true,
                ),
              ),
            ],
          ),
        const SizedBox(height: 16.0),

        // Video Section
        if (_videoController.value.isInitialized)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Video:",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8.0),
              AspectRatio(
                aspectRatio: _videoController.value.aspectRatio,
                child: VideoPlayer(_videoController),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(
                      _videoController.value.isPlaying
                          ? Icons.pause
                          : Icons.play_arrow,
                        color:Colors.blue,
                    ),
                    onPressed: () {
                      setState(() {
                        if (_videoController.value.isPlaying) {
                          _videoController.pause();
                        } else {
                          _videoController.play();
                        }
                      });
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.stop),
                    color:Colors.red,
                    onPressed: () {
                      setState(() {
                        _videoController.pause();
                        _videoController.seekTo(Duration.zero);
                      });
                    },
                  ),
                ],
              ),
            ],
          ),
        const Divider(height: 32, color: Colors.green),

        // Audio Section
        // if (widget.plant.audioUrl.isNotEmpty)
        //   Column(
        //     crossAxisAlignment: CrossAxisAlignment.start,
        //     children: [
        //       const Text(
        //         "Audio:",
        //         style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        //       ),
        //       const SizedBox(height: 8.0),
        //       Row(
        //         mainAxisAlignment: MainAxisAlignment.center,
        //         children: [
        //           IconButton(
        //             icon: Icon(
        //               _isPlayingAudio ? Icons.pause : Icons.play_arrow,
        //               color: Colors.blue,
        //             ),
        //             onPressed: () async {
        //               setState(() {
        //                 if (_isPlayingAudio) {
        //                   _audioPlayer.pause();
        //                 } else {
        //                   _audioPlayer.play(UrlSource(widget.plant.audioUrl));
        //                 }
        //                 _isPlayingAudio = !_isPlayingAudio;
        //               });
        //             },
        //           ),
        //           IconButton(
        //             icon: const Icon(Icons.stop, color: Colors.red),
        //             onPressed: () {
        //               _audioPlayer.stop();
        //               setState(() {
        //                 _isPlayingAudio = false;
        //               });
        //             },
        //           ),
        //         ],
        //       ),
        //     ],
        //   ),
       // const Divider(height: 32, color: Colors.green),
      ],
    ),
  );
}
}