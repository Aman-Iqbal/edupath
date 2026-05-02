import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'career_service.dart';
import 'app_colors.dart';

/// ══════════════════════════════════════════════════════════════════════════════
///  CAREER MAP SCREEN — A* Search visualized as an interactive path graph
/// ══════════════════════════════════════════════════════════════════════════════

class CareerMapScreen extends StatefulWidget {
  const CareerMapScreen({super.key});

  @override
  State<CareerMapScreen> createState() => _CareerMapScreenState();
}

class _CareerMapScreenState extends State<CareerMapScreen>
    with TickerProviderStateMixin {
  late AnimationController _drawCtrl;
  int _selectedTrackIndex = 0;

  @override
  void initState() {
    super.initState();
    _drawCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();
    
    // Initialize career path on screen load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final careerService = context.read<CareerService>();
      if (careerService.careerPath == null) {
        careerService.buildCareerPath(
          trackIndex: _selectedTrackIndex,
          acquiredSkills: const {},
        );
      }
    });
  }

  @override
  void dispose() {
    _drawCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Career Path'),
        centerTitle: true,
        backgroundColor: AppColors.navy,
        elevation: 0,
      ),
      body: Consumer<CareerService>(
        builder: (context, careerService, _) {
          final tracks = careerService.tracks;
          
          return Column(
            children: [
              // Track selector
              SizedBox(
                height: 100,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  scrollDirection: Axis.horizontal,
                  itemCount: tracks.length,
                  itemBuilder: (context, index) {
                    final track = tracks[index];
                    final isSelected = _selectedTrackIndex == index;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _selectedTrackIndex = index);
                          _drawCtrl.forward(from: 0);
                          // Rebuild career path for selected track
                          careerService.buildCareerPath(
                            trackIndex: index,
                            acquiredSkills: const {},
                          );
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: 140,
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.trackColors[index] : AppColors.navyMid,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected ? AppColors.trackColors[index] : Colors.white10,
                              width: 2,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: AppColors.trackColors[index].withAlpha((255 * 0.4).toInt()),
                                      blurRadius: 12,
                                    ),
                                  ]
                                : [],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                track.name,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                      color: isSelected ? Colors.white : Colors.white70,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${(track.fitScore).toStringAsFixed(0)}% fit',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: isSelected ? Colors.white : Colors.white60,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              // Career path visualization
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: _buildCareerPathVisualization(
                    context,
                    careerService,
                    tracks[_selectedTrackIndex],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCareerPathVisualization(
    BuildContext context,
    CareerService careerService,
    dynamic track,
  ) {
    final careerPath = careerService.careerPath;
    
    if (careerPath == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Building your career path...',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
            ),
          ],
        ),
      );
    }

    final pathNodes = careerPath.path;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with goal
        Container(
          decoration: BoxDecoration(
            color: AppColors.navyMid,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white10),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.flag, color: AppColors.navy),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Career Goal',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white60,
                          ),
                    ),
                    Text(
                      track.name,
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
        ),
        const SizedBox(height: 24),

        // Path nodes visualization
        Column(
          children: List.generate(pathNodes.length, (index) {
            final node = pathNodes[index];
            final isLast = index == pathNodes.length - 1;

            return Column(
              children: [
                // Node card
                ScaleTransition(
                  scale: Tween(begin: 0.8, end: 1.0).animate(
                    CurvedAnimation(
                      parent: _drawCtrl,
                      curve: Interval(
                        (index / pathNodes.length) * 0.8,
                        ((index + 1) / pathNodes.length) * 0.8 + 0.2,
                        curve: Curves.easeOutBack,
                      ),
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.trackColors[_selectedTrackIndex].withAlpha((255 * 0.2).toInt()),
                          AppColors.trackColors[_selectedTrackIndex].withAlpha((255 * 0.05).toInt()),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.trackColors[_selectedTrackIndex].withAlpha((255 * 0.4).toInt()),
                      ),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Step indicator
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.trackColors[_selectedTrackIndex],
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.trackColors[_selectedTrackIndex]
                                    .withAlpha((255 * 0.4).toInt()),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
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
                                node.name,
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Category: ${node.category}',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.white70,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white10,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                child: Text(
                                  '~${node.difficultyHours} hours of study',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: Colors.white60,
                                        fontSize: 12,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Connector line
                if (!isLast) ...[
                  SizedBox(
                    height: 32,
                    child: Center(
                      child: ScaleTransition(
                        alignment: Alignment.topCenter,
                        scale: Tween(begin: 0.0, end: 1.0).animate(
                          CurvedAnimation(
                            parent: _drawCtrl,
                            curve: Interval(
                              ((index + 0.5) / pathNodes.length) * 0.8,
                              ((index + 1.5) / pathNodes.length) * 0.8 + 0.2,
                              curve: Curves.easeInOutCubic,
                            ),
                          ),
                        ),
                        child: Container(
                          width: 3,
                          height: 32,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.trackColors[_selectedTrackIndex],
                                AppColors.trackColors[_selectedTrackIndex].withAlpha((255 * 0.3).toInt()),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            );
          }),
        ),

        const SizedBox(height: 24),

        // Footer stats
        Container(
          decoration: BoxDecoration(
            color: AppColors.navyMid,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white10),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  Text(
                    'Steps',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.white60,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${pathNodes.length}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              Column(
                children: [
                  Text(
                    'Total Hours',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.white60,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${careerPath.totalHours}h',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              Column(
                children: [
                  Text(
                    'Est. Timeline',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.white60,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '6-12 mo',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Action button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/study-planner'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.trackColors[_selectedTrackIndex],
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text(
              'Create Study Plan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
