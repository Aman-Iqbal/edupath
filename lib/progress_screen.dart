import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'career_service.dart';
import 'user_service.dart';
import 'app_colors.dart';

/// ══════════════════════════════════════════════════════════════════════════════
///  PROGRESS SCREEN — Linear Regression readiness predictor & progress tracking
/// ══════════════════════════════════════════════════════════════════════════════

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeCtrl;
  late AnimationController _scaleCtrl;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();

    _scaleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _scaleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Progress'),
        centerTitle: true,
        backgroundColor: AppColors.navy,
        elevation: 0,
      ),
      body: Consumer2<UserService, CareerService>(
        builder: (context, userService, careerService, _) {
          final profile = userService.profile;
          if (profile == null) {
            return const Center(
              child: Text('No profile data'),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Readiness card
                _buildReadinessCard(context, profile, careerService),
                const SizedBox(height: 32),

                // Progress metrics
                _buildProgressMetrics(context, profile),
                const SizedBox(height: 32),

                // Learning timeline
                _buildLearningTimeline(context, profile),
                const SizedBox(height: 32),

                // Achievements
                _buildAchievements(context, profile),
                const SizedBox(height: 32),

                // Actions
                _buildActionButtons(context),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildReadinessCard(BuildContext context, dynamic profile,
      CareerService careerService) {
    final readinessWeeks = careerService.readinessWeeks;
    final estimatedMonths = (readinessWeeks / 4).toStringAsFixed(1);
    final readinessPercent = (readinessWeeks > 0
        ? (1.0 / (readinessWeeks / 52.0)).clamp(0.0, 1.0)
        : 0.0);

    return FadeTransition(
      opacity: _fadeCtrl,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.mint.withAlpha((255 * 0.2).toInt()), AppColors.cyan.withAlpha((255 * 0.1).toInt())],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.mint.withAlpha((255 * 0.4).toInt())),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Job Readiness',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: Colors.white60,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Estimated in $estimatedMonths months',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                ScaleTransition(
                  scale: _scaleCtrl,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.mint.withAlpha((255 * 0.15).toInt()),
                      border: Border.all(color: AppColors.mint, width: 2),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 80,
                          height: 80,
                          child: CircularProgressIndicator(
                            value: readinessPercent,
                            strokeWidth: 4,
                            backgroundColor: Colors.white10,
                            valueColor: const AlwaysStoppedAnimation(AppColors.mint),
                          ),
                        ),
                        Text(
                          '${(readinessPercent * 100).toStringAsFixed(0)}%',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressMetrics(BuildContext context, dynamic profile) {
    final skillsCompleted = profile.completedSkills.length;
    final totalSkills = 12;
    final skillsPercent = skillsCompleted / totalSkills;
    final daysActive = profile.daysActive;
    final totalHours = profile.daysActive * profile.hoursPerDay;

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
            'Progress Metrics',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 24),

          // Skills completed
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Skills Mastered',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    '$skillsCompleted / $totalSkills',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.mint,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: skillsPercent,
                  minHeight: 8,
                  backgroundColor: Colors.white10,
                  valueColor: const AlwaysStoppedAnimation(AppColors.mint),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Stats grid
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMetricCard(
                context,
                icon: Icons.calendar_today,
                label: 'Days Active',
                value: '$daysActive',
                color: AppColors.blue,
              ),
              _buildMetricCard(
                context,
                icon: Icons.timer,
                label: 'Total Hours',
                value: '${totalHours}h',
                color: AppColors.purple,
              ),
              _buildMetricCard(
                context,
                icon: Icons.trending_up,
                label: 'Consistency',
                value: '87%',
                color: AppColors.gold,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(BuildContext context,
      {required IconData icon,
      required String label,
      required String value,
      required Color color}) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: color.withAlpha((255 * 0.15).toInt()),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withAlpha((255 * 0.3).toInt())),
          ),
          child: Icon(icon, color: color),
        ),
        const SizedBox(height: 12),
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

  Widget _buildLearningTimeline(BuildContext context, dynamic profile) {
    final milestones = [
      {'week': 'Week 1', 'title': 'Fundamentals', 'completed': true},
      {'week': 'Week 3', 'title': 'Intermediate', 'completed': true},
      {'week': 'Week 6', 'title': 'Advanced', 'completed': false},
      {'week': 'Week 10', 'title': 'Expert', 'completed': false},
      {'week': 'Week 14', 'title': 'Job Ready', 'completed': false},
    ];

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
            'Learning Timeline',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 20),
          Column(
            children: List.generate(milestones.length, (index) {
              final milestone = milestones[index];
              final isCompleted = milestone['completed'] as bool;
              final isLast = index == milestones.length - 1;

              return Column(
                children: [
                  Row(
                    children: [
                      // Timeline dot
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isCompleted ? AppColors.mint : AppColors.blue,
                          boxShadow: [
                            BoxShadow(
                              color: (isCompleted ? AppColors.mint : AppColors.blue)
                                  .withAlpha((255 * 0.4).toInt()),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Icon(
                            isCompleted ? Icons.check : Icons.circle,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Content
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              milestone['title'] as String,
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              milestone['week'] as String,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.white60,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Status badge
                      Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: isCompleted
                              ? AppColors.mint.withAlpha((255 * 0.2).toInt())
                              : Colors.white10,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isCompleted
                                ? AppColors.mint.withAlpha((255 * 0.5).toInt())
                                : Colors.white10,
                          ),
                        ),
                        child: Text(
                          isCompleted ? 'Done' : 'Upcoming',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: isCompleted ? AppColors.mint : Colors.white60,
                                fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!isLast) ...[
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.only(left: 20),
                      child: Container(
                        width: 2,
                        height: 24,
                        color: Colors.white10,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ] else
                    const SizedBox(height: 8),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievements(BuildContext context, dynamic profile) {
    final achievements = [
      {'icon': Icons.local_fire_department, 'label': '7-Day Streak', 'unlocked': true},
      {'icon': Icons.star, 'label': '5 Skills', 'unlocked': true},
      {'icon': Icons.trending_up, 'label': 'Speed Learner', 'unlocked': false},
      {'icon': Icons.star_border, 'label': 'Expert Track', 'unlocked': false},
    ];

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
            'Achievements',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
            ),
            itemCount: achievements.length,
            itemBuilder: (context, index) {
              final achievement = achievements[index];
              final unlocked = achievement['unlocked'] as bool;

              return Container(
                decoration: BoxDecoration(
                  color: unlocked ? AppColors.gold.withAlpha((255 * 0.1).toInt()) : Colors.white12,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: unlocked
                        ? AppColors.gold.withAlpha((255 * 0.3).toInt())
                        : Colors.white10,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      achievement['icon'] as IconData,
                      color: unlocked ? AppColors.gold : Colors.white30,
                      size: 32,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      achievement['label'] as String,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: unlocked ? Colors.white : Colors.white30,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/home'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.blue,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text(
              'Continue Learning',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () {
              // Download certificate
            },
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.white30),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text(
              'View Certificate (When Ready)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white70,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
