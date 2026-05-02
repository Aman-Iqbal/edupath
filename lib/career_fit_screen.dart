import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'career_service.dart';
import 'user_service.dart';
import 'app_colors.dart';

/// ══════════════════════════════════════════════════════════════════════════════
///  CAREER FIT SCREEN — Logistic Regression-powered career matching
/// ══════════════════════════════════════════════════════════════════════════════

class CareerFitScreen extends StatefulWidget {
  const CareerFitScreen({super.key});

  @override
  State<CareerFitScreen> createState() => _CareerFitScreenState();
}

class _CareerFitScreenState extends State<CareerFitScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeCtrl;
  late AnimationController _chartCtrl;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _chartCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _chartCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Header AppBar
          SliverAppBar(
            expandedHeight: 120,
            pinned: true,
            backgroundColor: AppColors.navy,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Career Fit Analysis',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.blue, AppColors.purple],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
          ),
          // Content
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeCtrl,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Consumer2<CareerService, UserService>(
                  builder: (context, careerService, userService, _) {
                    final profile = userService.profile;
                    if (profile == null) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(40),
                          child: Text('No profile data. Please complete onboarding.'),
                        ),
                      );
                    }

                    // Get career fit scores from the service
                    final fitResult = careerService.fitResult;
                    if (fitResult == null) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(40),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    final fitScores = {
                      'Technology': fitResult.allProbabilities[0],
                      'Healthcare': fitResult.allProbabilities[1],
                      'Education': fitResult.allProbabilities[2],
                      'Business': fitResult.allProbabilities[3],
                      'Skilled Trades': fitResult.allProbabilities[4],
                    };

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top Career Match Card
                        _buildTopMatchCard(context, fitScores),
                        const SizedBox(height: 32),

                        // Career Fit Visualization
                        _buildCareerFitChart(context, fitScores, _chartCtrl),
                        const SizedBox(height: 32),

                        // Detailed Breakdown
                        _buildDetailedBreakdown(context, fitScores),
                        const SizedBox(height: 32),

                        // Action Buttons
                        _buildActionButtons(context),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopMatchCard(BuildContext context, Map<String, double> fitScores) {
    final topMatch = fitScores.entries
        .reduce((a, b) => a.value > b.value ? a : b);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.blue, Color(0xFF2E7D99)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.blue.withAlpha((255 * 0.3).toInt()),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Best Match',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white70,
                  fontWeight: FontWeight.w500,
                ),
          ),
          const SizedBox(height: 12),
          Text(
            topMatch.key,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Confidence Score',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white70,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${(topMatch.value * 100).toStringAsFixed(1)}%',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white30, width: 2),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedCircularProgressIndicator(
                      radius: 50,
                      strokeWidth: 8,
                      percentage: topMatch.value,
                      backgroundColor: Colors.white10,
                      valueColor: Colors.white,
                    ),
                    Text(
                      '${(topMatch.value * 100).toStringAsFixed(0)}%',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCareerFitChart(BuildContext context, Map<String, double> fitScores,
      AnimationController animation) {
    final colors = [
      AppColors.purple,
      AppColors.mint,
      AppColors.blue,
      AppColors.gold,
      AppColors.coral,
    ];

    final sortedFits = fitScores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      decoration: BoxDecoration(
        color: AppColors.navyMid,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10, width: 1),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'All Career Tracks',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
          ),
          const SizedBox(height: 20),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: sortedFits.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final entry = sortedFits[index];
              return _buildCareerTrackBar(
                context,
                entry.key,
                entry.value,
                colors[index % colors.length],
                animation,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCareerTrackBar(BuildContext context, String trackName, double score,
      Color barColor, AnimationController animation) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              trackName,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            Text(
              '${(score * 100).toStringAsFixed(1)}%',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white70,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ScaleTransition(
          alignment: Alignment.centerLeft,
          scale: Tween(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
          ),
          child: Container(
            height: 8,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              color: barColor.withAlpha((255 * 0.2).toInt()),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: score,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: barColor,
                  boxShadow: [
                    BoxShadow(
                      color: barColor.withAlpha((255 * 0.5).toInt()),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailedBreakdown(BuildContext context, Map<String, double> fitScores) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.navyMid,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10, width: 1),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How It Works',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
          ),
          const SizedBox(height: 16),
          _buildInfoTile(
            context,
            icon: Icons.school,
            title: 'Logistic Regression Model',
            description:
                'Your skills and interests were analyzed against a trained ML model to match you with career tracks.',
          ),
          const SizedBox(height: 12),
          _buildInfoTile(
            context,
            icon: Icons.trending_up,
            title: 'Multi-Class Classification',
            description:
                'The model outputs confidence scores across 5 career categories: Tech, Healthcare, Education, Business & Skilled Trades.',
          ),
          const SizedBox(height: 12),
          _buildInfoTile(
            context,
            icon: Icons.lightbulb,
            title: 'Personalized to You',
            description:
                'Based on your onboarding quiz answers, your unique profile determined these scores.',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(BuildContext context,
      {required IconData icon,
      required String title,
      required String description}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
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
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white70,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/career-map'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.blue,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text(
              'View Career Path',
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
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.white30),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text(
              'Back to Home',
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

/// Simple circular progress indicator widget
class SizedCircularProgressIndicator extends StatelessWidget {
  final double radius;
  final double strokeWidth;
  final double percentage;
  final Color backgroundColor;
  final Color valueColor;

  const SizedCircularProgressIndicator({
    Key? key,
    required this.radius,
    required this.strokeWidth,
    required this.percentage,
    required this.backgroundColor,
    required this.valueColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: radius * 2,
      height: radius * 2,
      child: CustomPaint(
        painter: CircleProgressPainter(
          backgroundColor: backgroundColor,
          valueColor: valueColor,
          percentage: percentage,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class CircleProgressPainter extends CustomPainter {
  final Color backgroundColor;
  final Color valueColor;
  final double percentage;
  final double strokeWidth;

  CircleProgressPainter({
    required this.backgroundColor,
    required this.valueColor,
    required this.percentage,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - (strokeWidth / 2);

    // Background circle
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = backgroundColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    // Progress arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -90 * (3.14159 / 180),
      (360 * percentage) * (3.14159 / 180),
      false,
      Paint()
        ..color = valueColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(CircleProgressPainter oldDelegate) {
    return oldDelegate.percentage != percentage;
  }
}
