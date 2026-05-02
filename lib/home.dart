import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image_picker/image_picker.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool isProcessing = false;
  String statusMessage = "Click a picture!";
  File? imageFile;

  late final FaceDetector faceDetector;

  @override
  void initState() {
    super.initState();
    final options = FaceDetectorOptions(
      enableClassification: true,
      enableTracking: true,
    );
    faceDetector = FaceDetector(options: options);
  }

  final ImagePicker imagePicker = ImagePicker();

  Future<void> analyzeFace(ImageSource source) async {
    try {
      final XFile? image = await imagePicker.pickImage(source: source);
      if (image == null) return;
      setState(() {
        isProcessing = true;
        imageFile = File(image.path);
        statusMessage = "Analysing expression...";
      });

      final inputImage = InputImage.fromFilePath(image.path);

      final List<Face> faces = await faceDetector.processImage(inputImage);

      if (faces.isEmpty) {
        setState(() {
          statusMessage = "No faces detected";
        });
        return;
      }

      final int faceCount = faces.length;
      final Face primaryFace = faces.first;
      final double? smileProb = primaryFace.smilingProbability;

      setState(() {
        if (smileProb != null) {
          final int smilePercentage = (smileProb * 100).round();

          if (smilePercentage > 75) {
            statusMessage =
                "Found $faceCount face(s).\nGreat smile! ($smilePercentage% Joy)";
          } else if (smilePercentage > 20) {
            statusMessage =
                "Found $faceCount face(s).\nA little smirk. ($smilePercentage% Joy)";
          } else {
            statusMessage =
                "Found $faceCount face(s).\nSo serious! ($smilePercentage% Joy)";
          }
        } else {
          statusMessage =
              "Found $faceCount face(s), but couldn't detect a smile.";
        }
      });
    } catch (e) {
      setState(() {
        statusMessage = "Error: $e";
      });
    } finally {
      setState(() {
        isProcessing = false;
      });
    }
  }

  @override
  void dispose() {
    faceDetector.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Smile Score'), centerTitle: true),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (imageFile != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.file(imageFile!, height: 300, fit: BoxFit.cover),
                )
              else
                Icon(
                  Icons.face_retouching_natural,
                  size: 100,
                  color: Colors.teal.shade200,
                ),

              const SizedBox(height: 32),

              Text(
                statusMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 40),

              isProcessing
                  ? const CircularProgressIndicator()
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => analyzeFace(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt),
                          label: const Text("Camera"),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        ElevatedButton.icon(
                          onPressed: () => analyzeFace(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library),
                          label: const Text("Gallery"),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            backgroundColor: Colors.teal.shade100,
                            foregroundColor: Colors.teal.shade900,
                          ),
                        ),
                      ],
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
