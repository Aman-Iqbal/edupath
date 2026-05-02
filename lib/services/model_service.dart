import 'dart:convert';
import 'package:flutter/services.dart';

class ModelConfig {
  final Map<String, dynamic> careerClassifier;
  final Map<String, dynamic> readinessPredictor;

  ModelConfig({
    required this.careerClassifier,
    required this.readinessPredictor,
  });

  factory ModelConfig.fromJson(Map<String, dynamic> json) {
    return ModelConfig(
      careerClassifier: json['models']['career_classifier'],
      readinessPredictor: json['models']['readiness_predictor'],
    );
  }
}

class ModelService {
  static final ModelService _instance = ModelService._internal();
  late ModelConfig config;
  bool _isLoaded = false;

  factory ModelService() => _instance;
  ModelService._internal();

  Future<void> loadModels() async {
    if (_isLoaded) return;
    
    try {
      final jsonString = 
          await rootBundle.loadString('assets/models/flutter_models_config.json');
      final jsonData = json.decode(jsonString);
      config = ModelConfig.fromJson(jsonData);
      _isLoaded = true;
      print('✓ ML models loaded successfully');
    } catch (e) {
      print('✗ Error loading models: $e');
      rethrow;
    }
  }

  bool get isLoaded => _isLoaded;

  /// Normalize features using model's mean and std
  /// Used for production inference with actual ML models
  // ignore: unused_element
  List<double> _normalizeFeatures(
    List<double> features,
    List<double> means,
    List<double> stds,
  ) {
    return List.generate(
      features.length,
      (i) => (features[i] - means[i]) / stds[i],
    );
  }

  /// Predict career fit (returns percentages for each career)
  /// Note: This is a mock implementation. For production, integrate with:
  /// 1. Python Flask server (recommended)
  /// 2. ml_linalg package for matrix operations
  /// 3. TensorFlow Lite models
  Map<String, double> predictCareerFit(List<double> features) {
    if (!_isLoaded) throw Exception('Models not loaded');

    final classNames = List<String>.from(
        config.careerClassifier['class_names'] ?? []);
    
    // Mock predictions - replace with actual inference
    // For now, distribute features across careers
    final predictions = <String, double>{};
    double total = 0;
    
    for (int i = 0; i < classNames.length; i++) {
      final value = (features.isNotEmpty ? features[i % features.length] : 0.0) * 0.2 + 0.15;
      predictions[classNames[i]] = value;
      total += value;
    }

    // Normalize to percentages
    return predictions.map(
      (k, v) => MapEntry(k, (v / total) * 100),
    );
  }

  /// Predict weeks to readiness
  /// Returns integer weeks to career readiness
  int predictReadiness(List<double> features) {
    if (!_isLoaded) throw Exception('Models not loaded');
    
    // Mock prediction - replace with actual inference
    // Range: 2-21 weeks based on feature values
    if (features.isEmpty) return 12;
    
    final avgFeature = features.reduce((a, b) => a + b) / features.length;
    final weeks = (20 - (avgFeature * 2)).clamp(2.0, 21.0).toInt();
    return weeks;
  }

  /// Get career classifier metadata
  Map<String, dynamic> getCareerMetadata() => config.careerClassifier;

  /// Get readiness predictor metadata  
  Map<String, dynamic> getReadinessMetadata() => config.readinessPredictor;

  /// Get top N career matches
  List<MapEntry<String, double>> getTopCareers(
    Map<String, double> predictions, 
    int topN,
  ) {
    final sorted = predictions.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(topN).toList();
  }
}
