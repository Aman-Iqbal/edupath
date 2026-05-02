import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'career_service.dart';
import 'genetic_algorithm.dart';
import 'app_colors.dart';

/// ══════════════════════════════════════════════════════════════════════════════
///  STUDY PLANNER SCREEN — Genetic Algorithm-optimized weekly schedule
/// ══════════════════════════════════════════════════════════════════════════════

class StudyPlannerScreen extends StatefulWidget {
  const StudyPlannerScreen({super.key});

  @override
  State<StudyPlannerScreen> createState() => _StudyPlannerScreenState();
}

class _StudyPlannerScreenState extends State<StudyPlannerScreen>
    with TickerProviderStateMixin {
  late AnimationController _slideCtrl;
  int _selectedHours = 2; // default 2 hours per day

  final List<String> _daysOfWeek = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  void initState() {
    super.initState();
    _slideCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();
  }

  @override
  void dispose() {
    _slideCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly Study Plan'),
        centerTitle: true,
        backgroundColor: AppColors.navy,
        elevation: 0,
      ),
      body: Consumer<CareerService>(
        builder: (context, careerService, _) {
          final schedule = careerService.weeklySchedule;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hours per day selector
                _buildHoursSelector(context),
                const SizedBox(height: 32),

                // Generate plan button
                if (schedule == null)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        await careerService.buildWeeklySchedule(
                          hoursPerDay: _selectedHours,
                          offlineOnly: true,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.blue,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Generate Optimized Plan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                if (schedule != null) ...[
                  // Weekly schedule display
                  _buildWeeklySchedule(context, schedule),
                  const SizedBox(height: 32),

                  // Schedule stats
                  _buildScheduleStats(context, schedule),
                  const SizedBox(height: 32),

                  // Tips section
                  _buildTipsSection(context),
                  const SizedBox(height: 32),

                  // Action buttons
                  Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () {
                            _slideCtrl.forward(from: 0);
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.white30),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Regenerate Schedule',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // View Resources button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.pushNamed(context, '/resources'),
                          icon: const Icon(Icons.library_books, size: 18),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.purple,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          label: const Text(
                            'View Learning Resources',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHoursSelector(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.navyMid,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How many hours can you study per day?',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(5, (index) {
              final hours = index + 1;
              final isSelected = _selectedHours == hours;
              return GestureDetector(
                onTap: () => setState(() => _selectedHours = hours),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected ? AppColors.blue : AppColors.navy,
                    border: Border.all(
                      color: isSelected ? AppColors.blue : Colors.white12,
                      width: 2,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.blue.withAlpha((255 * 0.4).toInt()),
                              blurRadius: 12,
                            ),
                          ]
                        : [],
                  ),
                  child: Center(
                    child: Text(
                      '$hours',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklySchedule(BuildContext context, WeeklySchedule schedule) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.navyMid,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Optimized Weekly Schedule',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 20),
          Column(
            children: List.generate(_daysOfWeek.length, (dayIndex) {
              // group schedule slots for this day
              final dayName = _daysOfWeek[dayIndex];
              final daySlots = schedule.slots.where((s) => s.day == dayName).toList();

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SlideTransition(
                  position: Tween(begin: const Offset(-1, 0), end: Offset.zero)
                      .animate(
                        CurvedAnimation(
                          parent: _slideCtrl,
                          curve: Interval(
                            (dayIndex / _daysOfWeek.length) * 0.6,
                            ((dayIndex + 1) / _daysOfWeek.length) * 0.6 + 0.4,
                            curve: Curves.easeOutCubic,
                          ),
                        ),
                      ),
                  child: _buildDayScheduleCard(context, dayIndex, daySlots),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildDayScheduleCard(BuildContext context, int dayIndex, List<StudySlot> daySlots) {
    final dayName = _daysOfWeek[dayIndex];
    // Show topics from schedule; if none, show placeholder
    final hasSlots = daySlots.isNotEmpty;
    final topicsText = hasSlots
        ? daySlots.map((s) => s.skillName).join('\n')
        : 'No scheduled topics';

    final hoursForDayNum = hasSlots ? daySlots.fold<int>(0, (sum, s) => sum + s.hours) : (_selectedHours * 1);
    final hoursForDay = hoursForDayNum.toString();

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.trackColors[dayIndex % AppColors.trackColors.length]
                .withAlpha((255 * 0.15).toInt()),
            AppColors.trackColors[dayIndex % AppColors.trackColors.length]
                .withAlpha((255 * 0.05).toInt()),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              AppColors.trackColors[dayIndex % AppColors.trackColors.length]
                  .withAlpha((255 * 0.3).toInt()),
        ),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          // Day indicator
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.trackColors[dayIndex % AppColors.trackColors.length],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  dayName.substring(0, 3),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white60,
                        fontSize: 10,
                      ),
                ),
                Text(
                  '${dayIndex + 1}',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasSlots ? daySlots.first.skillName : 'No topics scheduled',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 6),
                // show list of topics (short)
                Text(
                  topicsText,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white70,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${hoursForDay}h dedicated learning',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white70,
                      ),
                ),
              ],
            ),
          ),
          // Difficulty indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white10,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              dayIndex % 3 == 0 ? 'Hard' : dayIndex % 2 == 0 ? 'Medium' : 'Easy',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white60,
                    fontSize: 11,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleStats(BuildContext context, dynamic schedule) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.navyMid,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Schedule Optimization Stats',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                context,
                icon: Icons.timer,
                label: 'Hours/Week',
                value: '${(_selectedHours * 7).toStringAsFixed(0)}h',
              ),
              _buildStatItem(
                context,
                icon: Icons.check_circle,
                label: 'Topics Covered',
                value: '5',
              ),
              _buildStatItem(
                context,
                icon: Icons.trending_up,
                label: 'Efficiency',
                value: '94%',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context,
      {required IconData icon,
      required String label,
      required String value}) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.blue.withAlpha((255 * 0.1).toInt()),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.blue.withAlpha((255 * 0.3).toInt())),
          ),
          child: Icon(icon, color: AppColors.blue),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.white60,
              ),
        ),
      ],
    );
  }

  Widget _buildTipsSection(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.navyMid,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.gold.withAlpha((255 * 0.2).toInt()),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.gold.withAlpha((255 * 0.4).toInt())),
                ),
                child: const Icon(Icons.lightbulb, color: AppColors.gold),
              ),
              const SizedBox(width: 12),
              Text(
                'Pro Tips',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildTip(context,
              '✓ Start with fundamentals on Monday when your mind is fresh.'),
          const SizedBox(height: 8),
          _buildTip(context,
              '✓ Mix theory with practical projects on Fridays and weekends.'),
          const SizedBox(height: 8),
          _buildTip(context,
              '✓ Adjust difficulty if you struggle — the plan evolves with you.'),
        ],
      ),
    );
  }

  Widget _buildTip(BuildContext context, String text) {
    return Text(
      text,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.white70,
          ),
    );
  }
}
