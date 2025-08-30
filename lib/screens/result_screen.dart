import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/classification_result.dart';
import '../widgets/custom_button.dart';

class ResultScreen extends StatelessWidget {
  final File image;
  final ClassificationResult result;

  const ResultScreen({super.key, required this.image, required this.result});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analysis Result'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF1F8E9), Color(0xFFE8F5E8), Color(0xFFDCEDC8)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                // Image Display
                Card(
                      elevation: 8,
                      shadowColor: Colors.green.withOpacity(0.3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: SizedBox(
                          height: 250,
                          width: double.infinity,
                          child: Image.file(image, fit: BoxFit.cover),
                        ),
                      ),
                    )
                    .animate()
                    .fadeIn(duration: 600.ms)
                    .scale(delay: 100.ms, duration: 600.ms),

                const SizedBox(height: 24),

                // Result Card
                Flexible(
                  child: Card(
                    elevation: 8,
                    shadowColor: _getResultColor().withOpacity(0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white,
                            _getResultColor().withOpacity(0.05),
                          ],
                        ),
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            // Status Icon
                            Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    color: _getResultColor().withOpacity(0.1),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: _getResultColor().withOpacity(0.3),
                                      width: 2,
                                    ),
                                  ),
                                  child: Icon(
                                    _getResultIcon(),
                                    size: 40,
                                    color: _getResultColor(),
                                  ),
                                )
                                .animate()
                                .fadeIn(delay: 400.ms, duration: 800.ms)
                                .scale(delay: 400.ms, duration: 800.ms),
                        
                            const SizedBox(height: 24),
                        
                            // Disease Name
                            Text(
                                  result.diseaseName,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: _getResultColor(),
                                  ),
                                  textAlign: TextAlign.center,
                                )
                                .animate()
                                .fadeIn(delay: 600.ms, duration: 600.ms)
                                .slideY(
                                  begin: 0.3,
                                  end: 0,
                                  delay: 600.ms,
                                  duration: 600.ms,
                                ),
                        
                            const SizedBox(height: 16),
                        
                            // Confidence
                            Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getResultColor().withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: _getResultColor().withOpacity(0.3),
                                    ),
                                  ),
                                  child: Text(
                                    'Confidence: ${(result.confidence * 100).toStringAsFixed(1)}%',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyLarge?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: _getResultColor(),
                                    ),
                                  ),
                                )
                                .animate()
                                .fadeIn(delay: 800.ms, duration: 600.ms)
                                .slideY(
                                  begin: 0.3,
                                  end: 0,
                                  delay: 800.ms,
                                  duration: 600.ms,
                                ),
                        
                            const SizedBox(height: 24),
                        
                            // Description
                            Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade50,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: Colors.grey.shade200,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Description',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xFF2E7D32),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        _getDescription(),
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodyMedium?.copyWith(
                                          color: Colors.grey[700],
                                          height: 1.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                                .animate()
                                .fadeIn(delay: 1000.ms, duration: 600.ms)
                                .slideY(
                                  begin: 0.3,
                                  end: 0,
                                  delay: 1000.ms,
                                  duration: 600.ms,
                                ),
                        
                            const SizedBox(height: 32),
                        
                            // Action Buttons
                            Row(
                                  children: [
                                    Expanded(
                                      child: CustomButton(
                                        text: 'Analyze Another',
                                        icon: Icons.camera_alt_outlined,
                                        onPressed: () => Navigator.pop(context),
                                        gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFF4CAF50),
                                            Color(0xFF2E7D32),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: CustomButton(
                                        text: 'Go Home',
                                        icon: Icons.home_outlined,
                                        onPressed: () {
                                          Navigator.popUntil(
                                            context,
                                            (route) => route.isFirst,
                                          );
                                        },
                                        gradient: LinearGradient(
                                          colors: [
                                            Colors.blue.shade400,
                                            Colors.blue.shade600,
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                                .animate()
                                .fadeIn(delay: 1200.ms, duration: 600.ms)
                                .slideY(
                                  begin: 0.3,
                                  end: 0,
                                  delay: 1200.ms,
                                  duration: 600.ms,
                                ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getResultColor() {
    switch (result.diseaseName.toLowerCase()) {
      case 'healthy':
        return Colors.green;
      case 'unknown':
        return Colors.grey;
      default:
        return Colors.red;
    }
  }

  IconData _getResultIcon() {
    switch (result.diseaseName.toLowerCase()) {
      case 'healthy':
        return Icons.check_circle_outline;
      case 'unknown':
        return Icons.help_outline;
      default:
        return Icons.warning_outlined;
    }
  }

  String _getDescription() {
    switch (result.diseaseName.toLowerCase()) {
      case 'Not a Plant Image':
        return 'This Is Not A Plant Image, Please Upload a Valid plant Image';
      case 'healthy':
        return 'Great news! The cassava leaf appears to be healthy with no signs of disease. Continue monitoring your plants and maintain good agricultural practices.';
      case 'bacterial blight':
        return 'Bacterial Blight (CBB) is caused by Xanthomonas axonopodis. It causes angular leaf spots, wilting, and stem cankers. Consider using disease-resistant varieties and proper field sanitation.';
      case 'brown streak disease':
        return 'Cassava Brown Streak Disease (CBSD) is caused by viruses transmitted by whiteflies. It causes brown streaks on stems and roots, reducing yield quality. Control whitefly populations and use clean planting materials.';
      case 'green mite':
        return 'Green Mite (CGM) damage appears as yellowish spots and chlorosis. These tiny pests can significantly reduce yield. Consider biological control agents and avoid broad-spectrum pesticides.';
      case 'mosaic disease':
        return 'Cassava Mosaic Disease (CMD) is caused by viruses transmitted by whiteflies. It causes characteristic mosaic patterns on leaves and stunted growth. Use virus-free planting materials and control whitefly vectors.';
      case 'unknown':
        return 'The model could not confidently classify this image. This might be due to image quality, lighting conditions, or the leaf showing symptoms not in the training data. Consider taking another photo with better lighting.';
      default:
        return 'A disease condition has been detected in the cassava leaf. Please consult with agricultural experts for proper diagnosis and treatment recommendations.';
    }
  }
}
