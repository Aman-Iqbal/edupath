import 'package:edupath/user_profile.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

class UserService extends ChangeNotifier {
  UserProfile? _profile;
  bool _isOnboarded = false;
  List<int> _quizAnswers = List.filled(10, 2); // default mid-answers

  UserProfile? get profile     => _profile;
  bool         get isOnboarded => _isOnboarded;
  List<int>    get quizAnswers => _quizAnswers;

  Future<void> loadProfile() async {
    final box = Hive.box<UserProfile>('user_profiles');
    if (box.isNotEmpty) {
      _profile     = box.values.first;
      _isOnboarded = true;
      notifyListeners();
    }
  }

  Future<void> saveProfile({
    required String name,
    required int age,
    required String educationLevel,
    required List<String> interests,
  }) async {
    final box     = Hive.box<UserProfile>('user_profiles');
    _profile = UserProfile(
      id:             const Uuid().v4(),
      name:           name,
      age:            age,
      educationLevel: educationLevel,
      interests:      interests,
      skillScores:    _quizAnswers.map((a) => a / 4.0).toList(),
      createdAt:      DateTime.now(),
    );
    await box.clear();
    await box.add(_profile!);
    _isOnboarded = true;
    notifyListeners();
  }

  void setQuizAnswer(int questionIndex, int answer) {
    _quizAnswers[questionIndex] = answer;
    notifyListeners();
  }

  Future<void> markSkillComplete(String skillId) async {
    if (_profile == null) return;
    if (!_profile!.completedSkills.contains(skillId)) {
      _profile!.completedSkills = [..._profile!.completedSkills, skillId];
      _profile!.daysActive++;
      await _profile!.save();
      notifyListeners();
    }
  }

  Future<void> updateHoursPerDay(int hours) async {
    if (_profile == null) return;
    _profile!.hoursPerDay = hours;
    await _profile!.save();
    notifyListeners();
  }

  Future<void> resetProfile() async {
    await Hive.box<UserProfile>('user_profiles').clear();
    _profile     = null;
    _isOnboarded = false;
    _quizAnswers = List.filled(10, 2);
    notifyListeners();
  }
}