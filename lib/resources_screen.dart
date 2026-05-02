import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'career_service.dart';
import 'career_track.dart';
import 'resource_data.dart';
import 'app_colors.dart';

/// ══════════════════════════════════════════════════════════════════════════════
/// RESOURCES SCREEN — Curated books & materials for selected career
/// ══════════════════════════════════════════════════════════════════════════════

class ResourcesScreen extends StatefulWidget {
  const ResourcesScreen({super.key});

  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends State<ResourcesScreen> with TickerProviderStateMixin {
  late AnimationController _fadeCtrl;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Learning Resources'),
        centerTitle: true,
        backgroundColor: AppColors.navy,
        elevation: 0,
      ),
      body: Consumer<CareerService>(
        builder: (context, careerService, _) {
          final fitResult = careerService.fitResult;
          if (fitResult == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline, size: 48, color: Colors.white30),
                  const SizedBox(height: 16),
                  Text(
                    'Complete the career quiz first',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white70,
                        ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, '/career-fit'),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.blue),
                    child: const Text('Take Career Quiz'),
                  ),
                ],
              ),
            );
          }

          // Get track for this career
          final tracks = careerService.tracks;
          final trackIndex = fitResult.trackIndex;
          final track = trackIndex < tracks.length ? tracks[trackIndex] : null;

          if (track == null) {
            return const Center(child: Text('No track found'));
          }

          // Get resources for this career category
          final categoryMap = {
            'Technology': 'tech',
            'Healthcare': 'health',
            'Education': 'education',
            'Business': 'business',
            'Skilled Trades': 'trades',
          };

          final category = categoryMap[track.name] ?? 'tech';
          final resources = getResourcesByCategory(category);

          return FadeTransition(
            opacity: _fadeCtrl,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Career header
                  _buildCareerHeader(context, track),
                  const SizedBox(height: 32),

                  // Resources section
                  if (resources.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(40),
                        child: Text(
                          'No resources available yet',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.white70,
                              ),
                        ),
                      ),
                    )
                  else
                    _buildResourcesList(context, resources, category),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCareerHeader(BuildContext context, CareerTrack track) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: track.gradientColors.map((c) => c.withAlpha((255 * 0.8).toInt())).toList(),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: track.color.withAlpha((255 * 0.3).toInt()),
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
            'Learning Materials for',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white70,
                ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                track.emoji,
                style: const TextStyle(fontSize: 36),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  track.name,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            track.description,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white.withAlpha((255 * 0.8).toInt()),
                  height: 1.4,
                ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildResourcesList(BuildContext context, List<Resource> resources, String category) {
    // Group by type
    final grouped = <String, List<Resource>>{};
    for (final resource in resources) {
      grouped.putIfAbsent(resource.type, () => []).add(resource);
    }

    // Define order
    const typeOrder = ['book', 'course', 'website', 'paper'];
    final sortedTypes = typeOrder.where((t) => grouped.containsKey(t)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(sortedTypes.length, (typeIdx) {
        final type = sortedTypes[typeIdx];
        final typeResources = grouped[type]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Type header
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  Icon(
                    _typeIcon(type),
                    color: _typeColor(type),
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    type.toUpperCase(),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                  ),
                ],
              ),
            ),

            // Resources in type
            Column(
              children: List.generate(typeResources.length, (idx) {
                final resource = typeResources[idx];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildResourceCard(context, resource),
                );
              }),
            ),

            if (typeIdx < sortedTypes.length - 1)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Divider(color: Colors.white10, height: 1),
              )
            else
              const SizedBox(height: 24),
          ],
        );
      }),
    );
  }

  Widget _buildResourceCard(BuildContext context, Resource resource) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.navyMid,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _typeColor(resource.type).withAlpha((255 * 0.3).toInt()),
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _typeColor(resource.type).withAlpha((255 * 0.15).toInt()),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _typeIcon(resource.type),
              color: _typeColor(resource.type),
            ),
          ),
          const SizedBox(width: 16),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resource.title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  resource.author,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white70,
                      ),
                ),
                const SizedBox(height: 8),

                // Tags
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: resource.tags.take(2).map((tag) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: _typeColor(resource.type).withAlpha((255 * 0.2).toInt()),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        tag,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: _typeColor(resource.type),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Action button
          Icon(Icons.open_in_new, color: Colors.white30, size: 20),
        ],
      ),
    );
  }

  IconData _typeIcon(String type) {
    return switch (type) {
      'book' => Icons.library_books,
      'course' => Icons.ondemand_video,
      'website' => Icons.language,
      'paper' => Icons.description,
      _ => Icons.description,
    };
  }

  Color _typeColor(String type) {
    return switch (type) {
      'book' => AppColors.blue,
      'course' => AppColors.purple,
      'website' => AppColors.cyan,
      'paper' => AppColors.gold,
      _ => Colors.white,
    };
  }
}
