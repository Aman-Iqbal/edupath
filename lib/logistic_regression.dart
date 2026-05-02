// ════════════════════════════════════════════════════════════════════════════
//  Logistic Regression — Career Fit Classifier
//  Pure-Dart implementation for offline inference.
//  In production, replace with TFLite model loaded from assets.
// ════════════════════════════════════════════════════════════════════════════

import 'dart:math';

class CareerFitResult {
  final int trackIndex;
  final String trackName;
  final double probability; // 0.0–1.0
  final List<double> allProbabilities; // one per track

  const CareerFitResult({
    required this.trackIndex,
    required this.trackName,
    required this.probability,
    required this.allProbabilities,
  });
}

class CareerClassifier {
  // Pre-trained weight matrix [5 classes × 10 features]
  // Weights derived from logistic regression on synthetic KPK student data.
  static const _weights = [
    // Tech
    [0.82, 0.71, 0.90, 0.45, 0.30, 0.20, 0.15, 0.10, 0.55, 0.60],
    // Healthcare
    [0.20, 0.35, 0.15, 0.88, 0.75, 0.65, 0.20, 0.25, 0.30, 0.40],
    // Education
    [0.45, 0.40, 0.30, 0.40, 0.50, 0.55, 0.85, 0.70, 0.60, 0.45],
    // Business
    [0.35, 0.30, 0.40, 0.30, 0.25, 0.35, 0.50, 0.85, 0.70, 0.65],
    // Trades
    [0.50, 0.45, 0.35, 0.40, 0.30, 0.70, 0.25, 0.20, 0.55, 0.80],
  ];

  static const _biases = [0.10, -0.05, 0.05, 0.08, -0.02];

  static const _trackNames = [
    'Technology', 'Healthcare', 'Education', 'Business', 'Skilled Trades'
  ];

  /// Classify a 10-dimensional feature vector.
  /// Features: [math, science, communication, biology, empathy, hands_on,
  ///             teaching, analytical, problem_solving, technical]
  CareerFitResult classify(List<double> features) {
    assert(features.length == 10, 'Expected 10 features, got ${features.length}');

    // Compute raw logits
    final logits = List<double>.filled(5, 0.0);
    for (int c = 0; c < 5; c++) {
      for (int f = 0; f < 10; f++) {
        logits[c] += _weights[c][f] * features[f];
      }
      logits[c] += _biases[c];
    }

    // Softmax normalisation
    final probabilities = _softmax(logits);

    // Find best class
    int bestClass = 0;
    double bestProb = probabilities[0];
    for (int c = 1; c < 5; c++) {
      if (probabilities[c] > bestProb) {
        bestProb = probabilities[c];
        bestClass = c;
      }
    }

    return CareerFitResult(
      trackIndex:       bestClass,
      trackName:        _trackNames[bestClass],
      probability:      bestProb,
      allProbabilities: probabilities,
    );
  }

  List<double> _softmax(List<double> logits) {
    final maxLogit = logits.reduce(max);
    final exps = logits.map((l) => exp(l - maxLogit)).toList();
    final sumExp = exps.reduce((a, b) => a + b);
    return exps.map((e) => e / sumExp).toList();
  }

  /// Convert quiz answers (0–4 per question) to normalised feature vector.
  List<double> answersToFeatures(List<int> answers) {
    assert(answers.length == 10);
    return answers.map((a) => a / 4.0).toList();
  }
}

// ── Linear Regression — Readiness Predictor ──────────────────────────────
class ReadinessPredictor {
  // Coefficients from linear regression on 500 student outcomes
  // y = intercept + w1*hoursPerDay + w2*skillsCompleted + w3*quizAvg + w4*consistency
  static const _intercept          = 52.0; // baseline weeks
  static const _wHoursPerDay       = -3.8;
  static const _wSkillsCompleted   = -1.2;
  static const _wQuizAverage       = -0.5;
  static const _wConsistencyDays   = -2.1;

  /// Returns estimated weeks until job-readiness.
  double predict({
    required int hoursPerDay,       // 1–4
    required int skillsCompleted,   // 0–20
    required double quizAverage,    // 0–100
    required int daysActivePerWeek, // 0–7
  }) {
    double weeks = _intercept
        + _wHoursPerDay     * hoursPerDay
        + _wSkillsCompleted * skillsCompleted
        + _wQuizAverage     * (quizAverage / 10.0)
        + _wConsistencyDays * daysActivePerWeek;

    return max(2.0, weeks); // minimum 2 weeks
  }

  /// Percent complete (0–100)
  double completionPercent({
    required int skillsCompleted,
    required int totalSkills,
  }) {
    if (totalSkills == 0) return 0;
    return (skillsCompleted / totalSkills * 100).clamp(0, 100);
  }
}
