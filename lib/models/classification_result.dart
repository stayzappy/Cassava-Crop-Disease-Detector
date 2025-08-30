class ClassificationResult {
  final String diseaseName;
  final double confidence;
  final int classIndex;
  final List<double> allProbabilities;

  ClassificationResult({
    required this.diseaseName,
    required this.confidence,
    required this.classIndex,
    required this.allProbabilities,
  });

  @override
  String toString() {
    return 'ClassificationResult(diseaseName: $diseaseName, confidence: $confidence)';
  }

  // Helper method to check if the plant is healthy
  bool get isHealthy => diseaseName.toLowerCase() == 'healthy';

  // Helper method to check if the result is unknown
  bool get isUnknown => diseaseName.toLowerCase() == 'unknown';

  // Helper method to check if there's a disease detected
  bool get isDiseased => !isHealthy && !isUnknown;

  // Get formatted confidence percentage
  String get confidencePercentage => '${(confidence * 100).toStringAsFixed(1)}%';

  // Get confidence level description
  String get confidenceLevel {
    if (confidence >= 0.9) return 'Very High';
    if (confidence >= 0.7) return 'High';
    if (confidence >= 0.5) return 'Medium';
    return 'Low';
  }

  // Get color based on result
  String get resultColor {
    if (isHealthy) return 'green';
    if (isUnknown) return 'grey';
    return 'red';
  }
}