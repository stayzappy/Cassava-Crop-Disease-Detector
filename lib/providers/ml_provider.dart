import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import '../models/classification_result.dart';

final mlServiceProvider = Provider<MLService>((ref) => MLService());

class MLService {
  Interpreter? _interpreter;
  bool _isModelLoaded = false;

  // Disease class mappings based on the TensorFlow tutorial
  final Map<int, String> _classNames = {
    -1: 'Not a Plant Image',
    0: 'Bacterial Blight', // cbb
    1: 'Brown Streak Disease', // cbsd
    2: 'Green Mite', // cgm
    3: 'Mosaic Disease', // cmd
    4: 'Healthy', // healthy
    5: 'Unknown', // unknown
  };

  Future<void> loadModel() async {
    if (_isModelLoaded) return;

    try {
      // Load the TFLite model from assets
      _interpreter = await Interpreter.fromAsset('assets/models/1.tflite');
      _isModelLoaded = true;
      print('Model loaded successfully');

      print('Input tensor: ${_interpreter!.getInputTensor(0)}');
      print('Output tensor: ${_interpreter!.getOutputTensor(0)}');
    } catch (e) {
      print('Error loading model: $e');
      rethrow;
    }
  }

  Future<ClassificationResult> classifyImage(File imageFile) async {
    if (!_isModelLoaded) {
      await loadModel();
    }

    if (_interpreter == null) {
      throw Exception('Model not loaded');
    }

    try {
      // Read and preprocess the image
      final imageBytes = await imageFile.readAsBytes();
      final image = img.decodeImage(imageBytes);

      if (image == null) {
        throw Exception('Could not decode image');
      }

      // Resize image to 224x224 (model input size)
      final resizedImage = img.copyResize(image, width: 224, height: 224);

      final isPlantLikely = await _isPlantImage(resizedImage);
      if (!isPlantLikely) {
        return ClassificationResult(
          diseaseName: 'Not a Plant Image',
          confidence: 0.0,
          classIndex: -1, // Use -1 for invalid input
          allProbabilities: List.filled(6, 0.0),
        );
      }

      // Convert to Float32List and normalize to [0, 1]
      // Convert to Uint8List (no normalization)
      final input = _imageToUint8List(resizedImage);

      // Create properly shaped input for TensorFlow Lite
      final inputBytes = Uint8List.fromList(input);

      // Prepare output tensor
      final output = List.generate(1, (index) => List.filled(6, 0));

      // Run inference directly with the flat array
      _interpreter!.run(inputBytes, output);

      // Process results
      final rawOutput = output[0].cast<int>();
      final probabilities =
          rawOutput.map((e) => e / 255.0).toList(); // Convert uint8 to [0,1]
      final maxIndex = _getMaxIndex(probabilities);
      final confidence = probabilities[maxIndex];

      // Apply threshold for unknown classification
      final threshold = 0.5;
      final finalIndex = confidence < threshold ? 5 : maxIndex; // 5 = unknown
      final finalConfidence = confidence < threshold ? confidence : confidence;

      return ClassificationResult(
        diseaseName: _classNames[finalIndex] ?? 'Unknown',
        confidence: finalConfidence,
        classIndex: finalIndex,
        allProbabilities: probabilities,
      );
    } catch (e) {
      print('Error during classification: $e');
      rethrow;
    }
  }

  Future<bool> _isPlantImage(img.Image image) async {
    // Simple heuristic: check for green color dominance
    int greenPixels = 0;
    int totalPixels = 0;

    // Sample every 10th pixel for performance
    for (int y = 0; y < image.height; y += 10) {
      for (int x = 0; x < image.width; x += 10) {
        final pixel = image.getPixel(x, y);
        totalPixels++;

        // Check if pixel has green characteristics
        if (pixel.g > pixel.r && pixel.g > pixel.b && pixel.g > 80) {
          greenPixels++;
        }
      }
    }

    // If at least 15% of sampled pixels are green-ish, likely a plant
    double greenRatio = greenPixels / totalPixels;
    return greenRatio > 0.15;
  }

  // Change return type and remove normalization
  Uint8List _imageToUint8List(img.Image image) {
    final convertedBytes = Uint8List(1 * 224 * 224 * 3);

    int pixelIndex = 0;
    for (int y = 0; y < 224; y++) {
      for (int x = 0; x < 224; x++) {
        final pixel = image.getPixel(x, y);

        // Remove .toDouble() and normalization - keep raw uint8 values
        convertedBytes[pixelIndex++] = pixel.r.toInt();
        convertedBytes[pixelIndex++] = pixel.g.toInt();
        convertedBytes[pixelIndex++] = pixel.b.toInt();
      }
    }

    return convertedBytes;
  }

  int _getMaxIndex(List<double> probabilities) {
    double maxValue = probabilities[0];
    int maxIndex = 0;

    for (int i = 1; i < probabilities.length; i++) {
      if (probabilities[i] > maxValue) {
        maxValue = probabilities[i];
        maxIndex = i;
      }
    }

    return maxIndex;
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _isModelLoaded = false;
  }
}

extension Uint8ListExtension on Uint8List {
  List<List<List<List<int>>>> reshape(List<int> shape) {
    // Convert Uint8List to 4D List for TensorFlow Lite
    final result = <List<List<List<int>>>>[];
    int index = 0;

    for (int b = 0; b < shape[0]; b++) {
      final batch = <List<List<int>>>[];
      for (int h = 0; h < shape[1]; h++) {
        final height = <List<int>>[];
        for (int w = 0; w < shape[2]; w++) {
          final width = <int>[];
          for (int c = 0; c < shape[3]; c++) {
            width.add(this[index++]);
          }
          height.add(width);
        }
        batch.add(height);
      }
      result.add(batch);
    }
    return result;
  }
}
