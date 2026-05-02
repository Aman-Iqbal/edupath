import 'package:edupath/career_service.dart';
import 'package:edupath/career_track.dart';
import 'package:edupath/user_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_colors.dart';


// ══════════════════════════════════════════════════════════════════════════════
//  HOME SCREEN  — Dashboard with animated cards & bottom nav
// ══════════════════════════════════════════════════════════════════════════════

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _headerCtrl;
  late AnimationController _cardsCtrl;
  late List<Animation<Offset>> _cardAnims;

  @override
  void initState() {
    super.initState();
    _headerCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 700));
    _cardsCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 900));

    _cardAnims = List.generate(4, (i) => Tween<Offset>(
      begin: const Offset(0, 0.4),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _cardsCtrl,
      curve: Interval(i * 0.15, (i * 0.15) + 0.6, curve: Curves.easeOutCubic),
    )));

    _headerCtrl.forward();
    Future.delayed(const Duration(milliseconds: 200), _cardsCtrl.forward);
  }

  @override
  void dispose() {
    _headerCtrl.dispose();
    _cardsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user   = context.watch<UserService>().profile;
    final career = context.watch<CareerService>();
    final name   = user?.name ?? 'Friend';
    final track  = career.fitResult != null
        ? defaultCareerTracks[career.fitResult!.trackIndex]
        : null;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(name, track)),
              SliverToBoxAdapter(child: _buildHeroCard(track, career)),
              SliverToBoxAdapter(child: _buildSectionTitle('Quick Access')),
              SliverToBoxAdapter(child: _buildQuickAccessGrid()),
              SliverToBoxAdapter(child: _buildSectionTitle('Career Tracks')),
              SliverToBoxAdapter(child: _buildCareerTrackList()),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(String name, CareerTrack? track) {
    return FadeTransition(
      opacity: _headerCtrl,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                    colors: [AppColors.cyan, AppColors.purple]),
              ),
              child: Center(
                child: Text(name.isNotEmpty ? name[0].toUpperCase() : 'U',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800,
                        color: Colors.white)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Welcome back,', style: TextStyle(
                      fontSize: 13, color: AppColors.textMuted)),
                  Text(name, style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                ],
              ),
            ),
            // Settings button
            GestureDetector(
              onTap: () => _showSettingsSheet(context),
              child: Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                    color: AppColors.navyMid,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.navyLight)),
                child: const Icon(Icons.settings_outlined,
                    color: AppColors.textSecondary, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroCard(CareerTrack? track, CareerService career) {
    final color = track?.color ?? AppColors.cyan;
    final pct   = track != null ? track.fitScore.round() : 0;

    return SlideTransition(
      position: _cardAnims[0],
      child: Container(
        margin: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: track != null
                ? track.gradientColors.map((c) => c.withAlpha((255 * 0.9).toInt())).toList()
                : [AppColors.cyan, AppColors.blue],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(color: color.withAlpha((255 * 0.35).toInt()),
                blurRadius: 24, offset: const Offset(0, 8)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(track?.emoji ?? '🎯',
                    style: const TextStyle(fontSize: 32)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(track != null ? 'Best Match' : 'Take the Quiz',
                          style: TextStyle(fontSize: 12, color: Colors.white70,
                              fontWeight: FontWeight.w600)),
                      Text(track?.name ?? 'Discover Your Path',
                          style: const TextStyle(fontSize: 20,
                              fontWeight: FontWeight.w800, color: Colors.white)),
                    ],
                  ),
                ),
                if (track != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha((255 * 0.2).toInt()),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('$pct% fit',
                        style: const TextStyle(fontSize: 13,
                            fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
              ],
            ),
            if (track != null) ...[
              const SizedBox(height: 16),
              Text(track.description,
                  style: TextStyle(fontSize: 13, color: Colors.white.withAlpha((255 * 0.8).toInt()),
                      height: 1.4),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/career-map'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha((255 * 0.2).toInt()),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('View Career Map', style: TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
                      SizedBox(width: 6),
                      Icon(Icons.arrow_forward_rounded, size: 16, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ] else ...[
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/career-fit'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha((255 * 0.2).toInt()),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Find My Career', style: TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
                      SizedBox(width: 6),
                      Icon(Icons.arrow_forward_rounded, size: 16, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 14),
      child: Text(title, style: const TextStyle(fontSize: 16,
          fontWeight: FontWeight.w700, color: Colors.white)),
    );
  }

  Widget _buildQuickAccessGrid() {
    final items = [
      _QuickItem(Icons.psychology_rounded, AppColors.purple, 'Career Fit', '/career-fit', 0),
      _QuickItem(Icons.map_rounded, AppColors.cyan, 'Career Map', '/career-map', 1),
      _QuickItem(Icons.calendar_today_rounded, AppColors.gold, 'Study Plan', '/study-planner', 2),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: items.asMap().entries.map((e) {
          final i    = e.key;
          final item = e.value;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i < items.length - 1 ? 12.0 : 0),
              child: SlideTransition(
                position: _cardAnims[i],
                child: GestureDetector(
                  onTap: () => Navigator.pushNamed(context, item.route),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.navyMid,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.navyLight),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            color: item.color.withAlpha((255 * 0.15).toInt()),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(item.icon, color: item.color, size: 22),
                        ),
                        const SizedBox(height: 12),
                        Text(item.label, 
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCareerTrackList() {
    final tracks = defaultCareerTracks;
    return SizedBox(
      height: 130, // Adjust height as needed
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: tracks.length,
        itemBuilder: (context, index) {
          final track = tracks[index];
          return GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/career-fit'),
            child: Container(
              width: 240, // Fixed width for each card
              margin: const EdgeInsets.symmetric(horizontal: 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.navyMid,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.navyLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(
                          color: track.color.withAlpha((255 * 0.15).toInt()),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(child: Text(track.emoji,
                            style: const TextStyle(fontSize: 22))),
                      ),
                      const Spacer(),
                      Icon(Icons.chevron_right_rounded,
                          color: AppColors.textMuted, size: 20),
                    ],
                  ),
                  const Spacer(),
                  Text(track.name, style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                  const SizedBox(height: 4),
                  Text(track.topCareers.take(2).join(' · '),
                      style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showSettingsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.navyMid,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4,
                decoration: BoxDecoration(color: AppColors.navyLight,
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            const Text('Settings', style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.refresh_rounded, color: AppColors.coral),
              title: const Text('Reset Profile',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              subtitle: const Text('Restart onboarding',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
              onTap: () async {
                Navigator.pop(context);
                await context.read<UserService>().resetProfile();
                if (mounted) {
                  Navigator.pushReplacementNamed(context, '/onboarding');
                }
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _QuickItem {
  final IconData icon;
  final Color color;
  final String label;
  final String route;
  final int index;
  const _QuickItem(this.icon, this.color, this.label, this.route, this.index);
}
