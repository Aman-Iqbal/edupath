import 'package:edupath/career_service.dart';
import 'package:edupath/user_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import './app_colors.dart';


// ══════════════════════════════════════════════════════════════════════════════
//  ONBOARDING SCREEN  — 3-step wizard: Profile → Quiz → Launch
// ══════════════════════════════════════════════════════════════════════════════

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final _pageController = PageController();
  int _currentPage = 0;

  // Profile step
  final _nameCtrl = TextEditingController();
  bool _showNameError = false;
  int _age = 20;
  String _education = 'intermediate';
  final List<String> _selectedInterests = [];

  // Quiz answers (10 questions, 0–4)
  final List<int> _answers = List.filled(10, 2);
  int _quizPage = 0;

  // Animation controllers
  late AnimationController _fadeCtrl;
  late AnimationController _slideCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  static const _educationLevels = ['matric', 'intermediate', 'bachelors', 'masters'];
  static const _educationLabels = ['Matric', 'Intermediate', 'Bachelors', 'Masters'];

  static const _interests = [
    '💻 Coding', '🔬 Science', '📖 Literature', '🎨 Design',
    '💰 Finance', '🏥 Medicine', '🌱 Agriculture', '⚙️ Engineering',
    '🎓 Teaching', '📊 Data', '🤝 Social Work', '🎮 Gaming',
  ];

  static const _quizQuestions = [
    QuizQuestion('How much do you enjoy solving math problems?',
        ['Hate it', 'Not much', 'Neutral', 'Like it', 'Love it'], 'math'),
    QuizQuestion('How comfortable are you with science subjects?',
        ['Very weak', 'Weak', 'Average', 'Good', 'Excellent'], 'science'),
    QuizQuestion('Rate your communication & writing skills.',
        ['Very poor', 'Poor', 'Average', 'Good', 'Excellent'], 'communication'),
    QuizQuestion('How interested are you in biology and human health?',
        ['Not at all', 'Slightly', 'Moderate', 'Very', 'Passionate'], 'biology'),
    QuizQuestion('How empathetic and people-oriented are you?',
        ['Not at all', 'A little', 'Moderate', 'Very', 'Extremely'], 'empathy'),
    QuizQuestion('Do you prefer hands-on / practical work over theory?',
        ['Never', 'Rarely', 'Sometimes', 'Often', 'Always'], 'hands_on'),
    QuizQuestion('How much do you enjoy explaining things to others?',
        ['Dislike', 'Not much', 'Neutral', 'Enjoy it', 'Love it'], 'teaching'),
    QuizQuestion('How strong are your analytical / logical thinking skills?',
        ['Very weak', 'Weak', 'Average', 'Strong', 'Very strong'], 'analytical'),
    QuizQuestion('How good are you at solving complex problems step-by-step?',
        ['Struggle', 'Below avg', 'Average', 'Good', 'Excellent'], 'problem_solving'),
    QuizQuestion('How interested are you in machines, tools, and technology?',
        ['Not at all', 'A little', 'Moderate', 'Very', 'Passionate'], 'technical'),
  ];

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _slideCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn);
    _slideAnim = Tween<Offset>(begin: const Offset(0.1, 0), end: Offset.zero)
        .animate(CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOut));
    _fadeCtrl.forward();
    _slideCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _slideCtrl.dispose();
    _pageController.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  void _animateToPage(int page) {
    _fadeCtrl.reverse().then((_) {
      _pageController.animateToPage(page,
          duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
      setState(() => _currentPage = page);
      _slideCtrl.forward(from: 0);
      _fadeCtrl.forward();
    });
  }

  Future<void> _finish() async {
    if (_nameCtrl.text.trim().isEmpty) {
      _animateToPage(0);
      return;
    }
    final userSvc   = context.read<UserService>();
    final careerSvc = context.read<CareerService>();

    for (int i = 0; i < _answers.length; i++) {
      userSvc.setQuizAnswer(i, _answers[i]);
    }

    await userSvc.saveProfile(
      name:           _nameCtrl.text.trim(),
      age:            _age,
      educationLevel: _education,
      interests:      _selectedInterests,
    );

    await careerSvc.runCareerFit(_answers);
    if (mounted) Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildProgressBar(),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildProfileStep(),
                    _buildQuizStep(),
                    _buildReadyStep(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final titles = ['Tell us about you', 'Skill Assessment', 'You\'re all set!'];
    final subs   = ['Build your career profile', 'Answer 10 quick questions', 'PathFinder is ready'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Row(
        children: [
          if (_currentPage > 0)
            GestureDetector(
              onTap: () => _animateToPage(_currentPage - 1),
              child: Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: AppColors.navyLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: Colors.white, size: 18),
              ),
            )
          else
            const SizedBox(width: 40),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titles[_currentPage],
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
                Text(subs[_currentPage],
                    style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
              ],
            ),
          ),
          Text('${_currentPage + 1}/3',
              style: const TextStyle(fontSize: 13, color: AppColors.textMuted,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(
          value: (_currentPage + 1) / 3,
          minHeight: 4,
          backgroundColor: AppColors.navyLight,
          valueColor: const AlwaysStoppedAnimation(AppColors.cyan),
        ),
      ),
    );
  }

  // ── Step 1: Profile ────────────────────────────────────────────────────────
  Widget _buildProfileStep() {
    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              _glassCard(children: [
                _label('Your Name'),
                const SizedBox(height: 8),
                TextField(
                  controller: _nameCtrl,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  onChanged: (v) {
                    if (_showNameError && v.trim().isNotEmpty) {
                      setState(() => _showNameError = false);
                    }
                  },
                  decoration: InputDecoration(
                    hintText: 'e.g. Ahmed Khan',
                    hintStyle: const TextStyle(color: AppColors.textHint),
                    filled: true,
                    fillColor: AppColors.navy,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: _showNameError ? const BorderSide(color: Colors.red, width: 1.5) : BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: _showNameError ? const BorderSide(color: Colors.red, width: 1.5) : BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: _showNameError ? const BorderSide(color: Colors.red, width: 1.5) : BorderSide.none,
                    ),
                    prefixIcon: Icon(Icons.person_outline, color: _showNameError ? Colors.red : AppColors.cyan),
                  ),
                ),
                if (_showNameError)
                  Padding(
                    padding: const EdgeInsets.only(top: 8, left: 4),
                    child: Text(
                      'Please enter your name to continue',
                      style: TextStyle(color: Colors.red.shade400, fontSize: 12),
                    ),
                  ),
              ]),
              const SizedBox(height: 16),
              _glassCard(children: [
                _label('Your Age: $_age'),
                Slider(
                  value: _age.toDouble(),
                  min: 15, max: 35, divisions: 20,
                  activeColor: AppColors.cyan,
                  inactiveColor: AppColors.navyLight,
                  onChanged: (v) => setState(() => _age = v.round()),
                ),
              ]),
              const SizedBox(height: 16),
              _glassCard(children: [
                _label('Education Level'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: List.generate(_educationLevels.length, (i) {
                    final sel = _education == _educationLevels[i];
                    return GestureDetector(
                      onTap: () => setState(() => _education = _educationLevels[i]),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: sel ? AppColors.cyan : AppColors.navyLight,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: sel ? AppColors.cyan : Colors.transparent,
                          ),
                        ),
                        child: Text(_educationLabels[i],
                            style: TextStyle(
                              color: sel ? AppColors.navy : AppColors.textSecondary,
                              fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                              fontSize: 13,
                            )),
                      ),
                    );
                  }),
                ),
              ]),
              const SizedBox(height: 16),
              _glassCard(children: [
                _label('Interests (pick any)'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: _interests.map((interest) {
                    final sel = _selectedInterests.contains(interest);
                    return GestureDetector(
                      onTap: () => setState(() {
                        sel ? _selectedInterests.remove(interest)
                            : _selectedInterests.add(interest);
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: sel ? AppColors.purple.withAlpha((255 * 0.2).toInt()) : AppColors.navyLight,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: sel ? AppColors.purple : Colors.transparent,
                          ),
                        ),
                        child: Text(interest,
                            style: TextStyle(
                              color: sel ? AppColors.blueLight : AppColors.textSecondary,
                              fontSize: 12,
                              fontWeight: sel ? FontWeight.w600 : FontWeight.w400,
                            )),
                      ),
                    );
                  }).toList(),
                ),
              ]),
              const SizedBox(height: 32),
              _primaryButton('Continue to Quiz →', () {
                if (_nameCtrl.text.trim().isEmpty) {
                  setState(() => _showNameError = true);
                  return;
                }
                _animateToPage(1);
              }),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  // ── Step 2: Quiz ──────────────────────────────────────────────────────────
  Widget _buildQuizStep() {
    final q = _quizQuestions[_quizPage];
    return FadeTransition(
      opacity: _fadeAnim,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 8),
            // Quiz progress
            Row(
              children: List.generate(10, (i) => Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  height: 4,
                  decoration: BoxDecoration(
                    color: i <= _quizPage ? AppColors.cyan : AppColors.navyLight,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              )),
            ),
            const SizedBox(height: 8),
            Text('Question ${_quizPage + 1} of 10',
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            const SizedBox(height: 32),
            // Question card
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                        begin: const Offset(0.05, 0), end: Offset.zero)
                        .animate(anim),
                    child: child,
                  ),
                ),
                child: Column(
                  key: ValueKey(_quizPage),
                  children: [
                    _glassCard(children: [
                      Text(q.question,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w700,
                              color: Colors.white, height: 1.4)),
                      const SizedBox(height: 24),
                      ...List.generate(q.options.length, (i) {
                        final sel = _answers[_quizPage] == i;
                        return GestureDetector(
                          onTap: () => setState(() => _answers[_quizPage] = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              gradient: sel
                                  ? const LinearGradient(
                                      colors: [AppColors.cyan, AppColors.blue])
                                  : null,
                              color: sel ? null : AppColors.navyLight,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: sel ? Colors.transparent : AppColors.navyLight,
                              ),
                              boxShadow: sel
                                  ? [BoxShadow(
                                      color: AppColors.cyan.withAlpha((255 * 0.3).toInt()),
                                      blurRadius: 12, offset: const Offset(0, 4))]
                                  : [],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 24, height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: sel ? Colors.white.withAlpha((255 * 0.3).toInt())
                                               : AppColors.navy,
                                    border: Border.all(
                                      color: sel ? Colors.white : AppColors.textHint,
                                    ),
                                  ),
                                  child: sel
                                      ? const Icon(Icons.check, size: 14,
                                          color: Colors.white)
                                      : Center(
                                          child: Text('${i + 1}',
                                              style: const TextStyle(
                                                  fontSize: 11,
                                                  color: AppColors.textMuted))),
                                ),
                                const SizedBox(width: 12),
                                Text(q.options[i],
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: sel ? Colors.white : AppColors.textSecondary,
                                      fontWeight: sel ? FontWeight.w600 : FontWeight.w400,
                                    )),
                              ],
                            ),
                          ),
                        );
                      }),
                    ]),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (_quizPage > 0)
                  Expanded(
                    flex: 1,
                    child: OutlinedButton(
                      onPressed: () => setState(() => _quizPage--),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textSecondary,
                        side: const BorderSide(color: AppColors.navyLight),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text('Back'),
                    ),
                  ),
                if (_quizPage > 0) const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: _primaryButton(
                    _quizPage < 9 ? 'Next →' : 'See My Results →',
                    () {
                      if (_quizPage < 9) {
                        setState(() => _quizPage++);
                      } else {
                        _animateToPage(2);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  // ── Step 3: Ready ─────────────────────────────────────────────────────────
  Widget _buildReadyStep() {
    return FadeTransition(
      opacity: _fadeAnim,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated success icon
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 700),
              curve: Curves.elasticOut,
              builder: (_, v, __) => Transform.scale(
                scale: v,
                child: Container(
                  width: 100, height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [AppColors.mint, AppColors.cyan]),
                    boxShadow: [
                      BoxShadow(color: AppColors.mint.withAlpha((255 * 0.4).toInt()),
                          blurRadius: 30, spreadRadius: 5),
                    ],
                  ),
                  child: const Icon(Icons.check_rounded, size: 52, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Text('Profile Complete!',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800,
                    color: Colors.white)),
            const SizedBox(height: 12),
            const Text(
              'PathFinder will now use AI to build your personalised career roadmap.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: AppColors.textSecondary, height: 1.5),
            ),
            const SizedBox(height: 40),
            _glassCard(children: [
              _featureRow(Icons.explore_rounded, AppColors.cyan,
                  'A* Career Path', 'Optimal route to your goal'),
              const SizedBox(height: 14),
              _featureRow(Icons.psychology_rounded, AppColors.purple,
                  'AI Career Fit', 'Personalised match score'),
              const SizedBox(height: 14),
              _featureRow(Icons.calendar_today_rounded, AppColors.gold,
                  'Smart Planner', 'Weekly study schedule'),
              const SizedBox(height: 14),
              _featureRow(Icons.trending_up_rounded, AppColors.mint,
                  'Progress Tracker', 'Readiness timeline'),
            ]),
            const SizedBox(height: 32),
            _primaryButton('Launch PathFinder 🚀', _finish),
          ],
        ),
      ),
    );
  }

  // ── Shared widgets ─────────────────────────────────────────────────────────
  Widget _glassCard({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.navyMid,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.navyLight),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  Widget _label(String text) => Text(text,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
          color: AppColors.textMuted, letterSpacing: 0.5));

  Widget _primaryButton(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [AppColors.cyan, AppColors.blue]),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(
              color: AppColors.cyan.withAlpha((255 * 0.35).toInt()),
              blurRadius: 20, offset: const Offset(0, 6))],
        ),
        child: Center(
          child: Text(label,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700,
                  color: Colors.white)),
        ),
      ),
    );
  }

  Widget _featureRow(IconData icon, Color color, String title, String sub) {
    return Row(children: [
      Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: color.withAlpha((255 * 0.15).toInt()),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      const SizedBox(width: 14),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
            color: Colors.white)),
        Text(sub, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
      ]),
    ]);
  }
}

class QuizQuestion {
  final String question;
  final List<String> options;
  final String key;
  const QuizQuestion(this.question, this.options, this.key);
}
