import 'package:flutter/material.dart';
import 'package:flutter_3d_controller/flutter_3d_controller.dart';

class BreastAnatomy3DPage extends StatefulWidget {
  const BreastAnatomy3DPage({super.key});

  @override
  State<BreastAnatomy3DPage> createState() => _BreastAnatomy3DPageState();
}

class _BreastAnatomy3DPageState extends State<BreastAnatomy3DPage> {
  final Flutter3DController _controller = Flutter3DController();
  double _progress = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _controller.onModelLoaded.addListener(() {
      debugPrint('3D model loaded: ${_controller.onModelLoaded.value}');
      // Once the model is fully loaded, you can consider hiding the loading indicator.
      // If needed, you might rely on the onLoad callback as well for when the model is ready.
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("3D Breast Anatomy"),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Stack(
          children: [
            // The 3D Viewer
            Flutter3DViewer(
              src: 'assets/homepage/test3d.glb',
              controller: _controller,
              enableTouch: true,
              progressBarColor: Colors.blue,
              onProgress: (double progressValue) {
                debugPrint('Model loading progress: $progressValue');
                setState(() {
                  _progress = progressValue;
                  // If progress is 1.0, model is fully loaded
                  if (_progress >= 1.0) {
                    _isLoading = false;
                  }
                });
              },
              onLoad: (String modelAddress) {
                debugPrint('Model loaded from: $modelAddress');
                // Model has finished loading, ensure loading indicator is hidden
                setState(() {
                  _isLoading = false;
                });
              },
              onError: (String error) {
                debugPrint('Failed to load model: $error');
                // If error occurs, also hide loading (or show an error message)
                setState(() {
                  _isLoading = false;
                });
              },
            ),

            // If still loading, show a loading overlay
            if (_isLoading)
              Container(
                color: Colors.black54,
                child: Center(
                  // You can use a CircularProgressIndicator or a LinearProgressIndicator
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text(
                        'Loading Model: ${(_progress * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
