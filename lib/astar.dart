// ════════════════════════════════════════════════════════════════════════════
//  A* Search Algorithm — Career Path Finder
//  Finds the optimal (lowest cost) skill sequence from current node to target.
// ════════════════════════════════════════════════════════════════════════════

class SkillNode {
  final String id;
  final String name;
  final int difficultyHours; // estimated hours to acquire
  final List<String> prerequisites;
  final bool requiresInternet;
  final String category;

  const SkillNode({
    required this.id,
    required this.name,
    required this.difficultyHours,
    required this.prerequisites,
    this.requiresInternet = false,
    required this.category,
  });
}

class PathResult {
  final List<SkillNode> path;
  final int totalHours;
  final bool found;

  const PathResult({
    required this.path,
    required this.totalHours,
    required this.found,
  });
}

class _AStarNode implements Comparable<_AStarNode> {
  final SkillNode skill;
  final double gCost; // actual cost from start
  final double hCost; // heuristic estimate to goal
  final _AStarNode? parent;

  _AStarNode({
    required this.skill,
    required this.gCost,
    required this.hCost,
    this.parent,
  });

  double get fCost => gCost + hCost;

  @override
  int compareTo(_AStarNode other) => fCost.compareTo(other.fCost);
}

class AStarPathFinder {
  final Map<String, SkillNode> graph;

  AStarPathFinder(this.graph);

  // ── Heuristic: estimate remaining skill hours to goal ────────────────────
  double _heuristic(SkillNode current, SkillNode goal) {
    // Category match bonus (same category = cheaper estimate)
    final sameCat = current.category == goal.category ? 0.8 : 1.0;
    return goal.difficultyHours * sameCat;
  }

  // ── Main A* search ────────────────────────────────────────────────────────
  PathResult findPath({
    required String startId,
    required String goalId,
    required Set<String> acquiredSkills,
  }) {
    if (!graph.containsKey(goalId)) {
      return const PathResult(path: [], totalHours: 0, found: false);
    }

    final goal = graph[goalId]!;

    // Build open list (min-heap via sorted list in this pure-Dart version)
    final openList = <_AStarNode>[];
    final closedSet = <String>{};

    // If we already have the start skill, use acquired skills as multi-start
    for (final acquiredId in acquiredSkills) {
      if (graph.containsKey(acquiredId)) {
        final node = graph[acquiredId]!;
        openList.add(_AStarNode(
          skill: node,
          gCost: 0,
          hCost: _heuristic(node, goal),
        ));
      }
    }

    // If no acquired skills, start from a virtual root
    if (openList.isEmpty && graph.containsKey(startId)) {
      final startNode = graph[startId]!;
      openList.add(_AStarNode(
        skill: startNode,
        gCost: 0,
        hCost: _heuristic(startNode, goal),
      ));
    }

    while (openList.isNotEmpty) {
      openList.sort();
      final current = openList.removeAt(0);

      if (current.skill.id == goalId) {
        return _reconstructPath(current);
      }

      closedSet.add(current.skill.id);

      // Expand neighbours — skills that have this as prerequisite
      final neighbours = graph.values
          .where((s) =>
              s.prerequisites.contains(current.skill.id) &&
              !closedSet.contains(s.id))
          .toList();

      for (final neighbour in neighbours) {
        final gCost = current.gCost + neighbour.difficultyHours;
        final hCost = _heuristic(neighbour, goal);

        // Check if already in open list with better cost
        final existing = openList.where((n) => n.skill.id == neighbour.id).toList();
        if (existing.isNotEmpty && existing.first.gCost <= gCost) continue;

        openList.add(_AStarNode(
          skill: neighbour,
          gCost: gCost,
          hCost: hCost,
          parent: current,
        ));
      }
    }

    // Goal not reachable — return partial greedy path
    return _greedyFallback(goalId, acquiredSkills);
  }

  PathResult _reconstructPath(_AStarNode goalNode) {
    final path = <SkillNode>[];
    _AStarNode? current = goalNode;
    var totalHours = 0;

    while (current != null) {
      path.insert(0, current.skill);
      totalHours += current.skill.difficultyHours;
      current = current.parent;
    }

    return PathResult(path: path, totalHours: totalHours, found: true);
  }

  // Fallback: topological prerequisite order toward goal
  PathResult _greedyFallback(String goalId, Set<String> acquired) {
    if (!graph.containsKey(goalId)) {
      return const PathResult(path: [], totalHours: 0, found: false);
    }
    final goal = graph[goalId]!;
    final path = <SkillNode>[];
    var hours = 0;

    void collect(SkillNode node) {
      if (acquired.contains(node.id)) return;
      for (final preId in node.prerequisites) {
        if (graph.containsKey(preId)) collect(graph[preId]!);
      }
      if (!path.any((n) => n.id == node.id)) {
        path.add(node);
        hours += node.difficultyHours;
      }
    }

    collect(goal);
    return PathResult(path: path, totalHours: hours, found: true);
  }
}

// ── Static skill graph for demo ───────────────────────────────────────────
Map<String, SkillNode> buildSkillGraph() => {
  'python_basics': const SkillNode(id:'python_basics', name:'Python Basics', difficultyHours:20, prerequisites:[], category:'tech'),
  'data_structures': const SkillNode(id:'data_structures', name:'Data Structures', difficultyHours:30, prerequisites:['python_basics'], category:'tech'),
  'algorithms': const SkillNode(id:'algorithms', name:'Algorithms', difficultyHours:40, prerequisites:['data_structures'], category:'tech'),
  'databases': const SkillNode(id:'databases', name:'SQL & Databases', difficultyHours:25, prerequisites:['python_basics'], category:'tech'),
  'web_dev': const SkillNode(id:'web_dev', name:'Web Development', difficultyHours:45, prerequisites:['python_basics'], category:'tech', requiresInternet:true),
  'ml_basics': const SkillNode(id:'ml_basics', name:'ML Fundamentals', difficultyHours:50, prerequisites:['algorithms','databases'], category:'tech'),
  'data_scientist': const SkillNode(id:'data_scientist', name:'Data Scientist', difficultyHours:60, prerequisites:['ml_basics'], category:'tech'),
  'bio_basics': const SkillNode(id:'bio_basics', name:'Biology Fundamentals', difficultyHours:30, prerequisites:[], category:'health'),
  'chemistry': const SkillNode(id:'chemistry', name:'Chemistry', difficultyHours:35, prerequisites:['bio_basics'], category:'health'),
  'anatomy': const SkillNode(id:'anatomy', name:'Human Anatomy', difficultyHours:40, prerequisites:['bio_basics'], category:'health'),
  'patient_comm': const SkillNode(id:'patient_comm', name:'Patient Communication', difficultyHours:15, prerequisites:[], category:'health'),
  'doctor': const SkillNode(id:'doctor', name:'Doctor (MBBS)', difficultyHours:80, prerequisites:['anatomy','chemistry'], category:'health'),
  'accounting': const SkillNode(id:'accounting', name:'Accounting Basics', difficultyHours:25, prerequisites:[], category:'business'),
  'excel': const SkillNode(id:'excel', name:'Excel & Data Analysis', difficultyHours:20, prerequisites:['accounting'], category:'business'),
  'fin_modeling': const SkillNode(id:'fin_modeling', name:'Financial Modeling', difficultyHours:35, prerequisites:['excel'], category:'business'),
  'business_analyst': const SkillNode(id:'business_analyst', name:'Business Analyst', difficultyHours:50, prerequisites:['fin_modeling'], category:'business'),
  'pedagogy': const SkillNode(id:'pedagogy', name:'Pedagogy', difficultyHours:20, prerequisites:[], category:'education'),
  'curriculum': const SkillNode(id:'curriculum', name:'Curriculum Design', difficultyHours:30, prerequisites:['pedagogy'], category:'education'),
  'teacher': const SkillNode(id:'teacher', name:'Secondary Teacher', difficultyHours:40, prerequisites:['curriculum'], category:'education'),
  'tech_drawing': const SkillNode(id:'tech_drawing', name:'Technical Drawing', difficultyHours:20, prerequisites:[], category:'trades'),
  'physics': const SkillNode(id:'physics', name:'Physics Basics', difficultyHours:25, prerequisites:[], category:'trades'),
  'safety': const SkillNode(id:'safety', name:'Safety Standards', difficultyHours:15, prerequisites:[], category:'trades'),
  'civil_tech': const SkillNode(id:'civil_tech', name:'Civil Engineer Tech', difficultyHours:60, prerequisites:['tech_drawing','physics','safety'], category:'trades'),
};