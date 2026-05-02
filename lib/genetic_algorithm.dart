// ════════════════════════════════════════════════════════════════════════════
//  Genetic Algorithm — Weekly Study Schedule Optimizer
//  Evolves candidate schedules to maximize coverage within user constraints.
// ════════════════════════════════════════════════════════════════════════════

import 'dart:math';
import 'package:edupath/astar.dart';
 

class StudySlot {
  final String skillId;
  final String skillName;
  final String day;
  final int hours;
  final bool requiresInternet;
  final bool isHighDifficulty;

  const StudySlot({
    required this.skillId,
    required this.skillName,
    required this.day,
    required this.hours,
    required this.requiresInternet,
    required this.isHighDifficulty,
  });
}

class WeeklySchedule {
  final List<StudySlot> slots;
  double fitness;

  WeeklySchedule(this.slots, {this.fitness = 0.0});

  WeeklySchedule copy() => WeeklySchedule(List.from(slots), fitness: fitness);
}

class GeneticScheduler {
  final List<SkillNode> skills;
  final int hoursPerDay;
  final bool offlineOnly;
  final Random _rng = Random();

  static const _days = ['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'];
  static const _populationSize = 50;
  static const _generations = 300;
  static const _mutationRate = 0.15;
  static const _eliteCount = 5;

  GeneticScheduler({
    required this.skills,
    required this.hoursPerDay,
    this.offlineOnly = false,
  });

  // ── Public entry point ────────────────────────────────────────────────────
  WeeklySchedule optimize() {
    if (skills.isEmpty) return WeeklySchedule([]);

    var population = _initPopulation();
    _evaluateAll(population);

    for (int gen = 0; gen < _generations; gen++) {
      population.sort((a, b) => b.fitness.compareTo(a.fitness));

      final newPop = <WeeklySchedule>[];

      // Elitism — keep best N unchanged
      for (int i = 0; i < _eliteCount && i < population.length; i++) {
        newPop.add(population[i].copy());
      }

      // Fill rest with crossover + mutation
      while (newPop.length < _populationSize) {
        final p1 = _tournamentSelect(population);
        final p2 = _tournamentSelect(population);
        final child = _crossover(p1, p2);
        _mutate(child);
        newPop.add(child);
      }

      population = newPop;
      _evaluateAll(population);
    }

    population.sort((a, b) => b.fitness.compareTo(a.fitness));
    return population.first;
  }

  // ── Initialise random population ──────────────────────────────────────────
  List<WeeklySchedule> _initPopulation() {
    return List.generate(_populationSize, (_) => _randomSchedule());
  }

  WeeklySchedule _randomSchedule() {
    final slots = <StudySlot>[];
    final shuffled = List<SkillNode>.from(skills)..shuffle(_rng);

    for (final day in _days) {
      int remainingHours = hoursPerDay;
      bool hadHighDifficulty = false;

      for (final skill in shuffled) {
        if (remainingHours <= 0) break;
        if (offlineOnly && skill.requiresInternet) continue;
        if (skill.difficultyHours > 20 && hadHighDifficulty) continue;

        final allocatedHours = min(remainingHours, min(2, skill.difficultyHours));
        final isHigh = skill.difficultyHours > 20;

        if (isHigh) hadHighDifficulty = true;
        remainingHours -= allocatedHours;

        slots.add(StudySlot(
          skillId:           skill.id,
          skillName:         skill.name,
          day:               day,
          hours:             allocatedHours,
          requiresInternet:  skill.requiresInternet,
          isHighDifficulty:  isHigh,
        ));
      }
    }

    return WeeklySchedule(slots);
  }

  // ── Fitness function ──────────────────────────────────────────────────────
  void _evaluateAll(List<WeeklySchedule> pop) {
    for (final schedule in pop) {
      schedule.fitness = _fitness(schedule);
    }
  }

  double _fitness(WeeklySchedule schedule) {
    double score = 0;

    // Coverage: unique skills covered
    final covered = schedule.slots.map((s) => s.skillId).toSet();
    score += covered.length * 10.0;

    // Hour utilisation (closer to hoursPerDay = better)
    for (final day in _days) {
      final daySlots = schedule.slots.where((s) => s.day == day).toList();
      final dayHours = daySlots.fold(0, (sum, s) => sum + s.hours);
      score += (hoursPerDay - (hoursPerDay - dayHours).abs()) * 5.0;
    }

    // Penalise more than one high-difficulty topic per day
    for (final day in _days) {
      final highCount = schedule.slots
          .where((s) => s.day == day && s.isHighDifficulty)
          .length;
      if (highCount > 1) score -= (highCount - 1) * 15.0;
    }

    // Penalise internet-required slots if offline mode
    if (offlineOnly) {
      final onlineSlots = schedule.slots.where((s) => s.requiresInternet).length;
      score -= onlineSlots * 20.0;
    }

    return max(0, score);
  }

  // ── Tournament selection ──────────────────────────────────────────────────
  WeeklySchedule _tournamentSelect(List<WeeklySchedule> pop) {
    final candidates = List.generate(3, (_) => pop[_rng.nextInt(pop.length)]);
    candidates.sort((a, b) => b.fitness.compareTo(a.fitness));
    return candidates.first;
  }

  // ── Single-point crossover ────────────────────────────────────────────────
  WeeklySchedule _crossover(WeeklySchedule p1, WeeklySchedule p2) {
    if (p1.slots.isEmpty || p2.slots.isEmpty) return p1.copy();
    final point = _rng.nextInt(p1.slots.length);
    final childSlots = [
      ...p1.slots.sublist(0, point),
      ...p2.slots.sublist(min(point, p2.slots.length)),
    ];
    return WeeklySchedule(childSlots);
  }

  // ── Random mutation ───────────────────────────────────────────────────────
  void _mutate(WeeklySchedule schedule) {
    if (schedule.slots.isEmpty) return;
    for (int i = 0; i < schedule.slots.length; i++) {
      if (_rng.nextDouble() < _mutationRate) {
        final newDay = _days[_rng.nextInt(_days.length)];
        final slot = schedule.slots[i];
        schedule.slots[i] = StudySlot(
          skillId:          slot.skillId,
          skillName:        slot.skillName,
          day:              newDay,
          hours:            slot.hours,
          requiresInternet: slot.requiresInternet,
          isHighDifficulty: slot.isHighDifficulty,
        );
      }
    }
  }
}