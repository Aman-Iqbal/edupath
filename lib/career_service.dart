import 'package:edupath/astar.dart';
import 'package:edupath/career_track.dart';
import 'package:edupath/genetic_algorithm.dart';
import 'package:edupath/logistic_regression.dart';
import 'package:flutter/material.dart';
 
class CareerService extends ChangeNotifier {
  final _classifier      = CareerClassifier();
  final _readinessModel  = ReadinessPredictor();
  final _skillGraph      = buildSkillGraph();

  List<CareerTrack> _tracks = defaultCareerTracks;
  CareerFitResult? _fitResult;
  PathResult? _careerPath;
  WeeklySchedule? _weeklySchedule;
  double _readinessWeeks = 0;
  bool _isLoading = false;

  // ── Getters ───────────────────────────────────────────────────────────────
  List<CareerTrack> get tracks          => _tracks;
  CareerFitResult?  get fitResult       => _fitResult;
  PathResult?       get careerPath      => _careerPath;
  WeeklySchedule?   get weeklySchedule  => _weeklySchedule;
  double            get readinessWeeks  => _readinessWeeks;
  bool              get isLoading       => _isLoading;

  // ── Run career fit classifier ─────────────────────────────────────────────
  Future<CareerFitResult> runCareerFit(List<int> quizAnswers) async {
    _isLoading = true;
    notifyListeners();

    // Slight delay to show loading animation
    await Future.delayed(const Duration(milliseconds: 800));

    final features = _classifier.answersToFeatures(quizAnswers);
    _fitResult = _classifier.classify(features);

    // Update track fit scores
    _tracks = defaultCareerTracks;
    for (int i = 0; i < _tracks.length; i++) {
      _tracks[i].fitScore = (_fitResult!.allProbabilities[i] * 100);
    }

    _isLoading = false;
    notifyListeners();
    return _fitResult!;
  }

  // ── Run A* path finding ───────────────────────────────────────────────────
  Future<PathResult> buildCareerPath({
    required int trackIndex,
    required Set<String> acquiredSkills,
  }) async {
    _isLoading = true;
    _weeklySchedule = null;  // Clear schedule when path changes
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 600));

    final goalIds = [
      'data_scientist',
      'doctor',
      'teacher',
      'business_analyst',
      'civil_tech',
    ];

    final startIds = [
      'python_basics',
      'bio_basics',
      'pedagogy',
      'accounting',
      'tech_drawing',
    ];

    final astar = AStarPathFinder(_skillGraph);
    _careerPath = astar.findPath(
      startId:        acquiredSkills.isNotEmpty ? acquiredSkills.first : startIds[trackIndex],
      goalId:         goalIds[trackIndex],
      acquiredSkills: acquiredSkills,
    );

    _isLoading = false;
    notifyListeners();
    return _careerPath!;
  }

  // ── Run Genetic Algorithm ──────────────────────────────────────────────────
  Future<WeeklySchedule> buildWeeklySchedule({
    required int hoursPerDay,
    required bool offlineOnly,
  }) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 400));

    final skills = _careerPath?.path ?? [];
    final ga = GeneticScheduler(
      skills:       skills,
      hoursPerDay:  hoursPerDay,
      offlineOnly:  offlineOnly,
    );

    _weeklySchedule = ga.optimize();
    _isLoading = false;
    notifyListeners();
    return _weeklySchedule!;
  }

  // ── Readiness prediction ──────────────────────────────────────────────────
  void updateReadiness({
    required int hoursPerDay,
    required int skillsCompleted,
    required double quizAverage,
    required int daysActivePerWeek,
  }) {
    _readinessWeeks = _readinessModel.predict(
      hoursPerDay:       hoursPerDay,
      skillsCompleted:   skillsCompleted,
      quizAverage:       quizAverage,
      daysActivePerWeek: daysActivePerWeek,
    );
    notifyListeners();
  }
}