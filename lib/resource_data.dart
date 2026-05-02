// Resource mapping — Skills to recommended books and materials
// Each skill has recommended textbooks, online resources, and references

class Resource {
  final String id;
  final String title;
  final String author;
  final String type; // 'book', 'course', 'website', 'paper'
  final String category; // tech, health, business, education, trades
  final List<String> tags;

  const Resource({
    required this.id,
    required this.title,
    required this.author,
    required this.type,
    required this.category,
    required this.tags,
  });
}

/// Map: Skill ID → List of recommended resources
Map<String, List<Resource>> skillResourcesMap() => {
  // ── TECHNOLOGY / CS TRACK ─────────────────────────────────────────────
  'python_basics': [
    const Resource(
      id: 'py_1',
      title: 'Python Crash Course',
      author: 'Eric Matthes',
      type: 'book',
      category: 'tech',
      tags: ['Python', 'Programming', 'Beginner'],
    ),
    const Resource(
      id: 'py_2',
      title: 'Automate the Boring Stuff with Python',
      author: 'Al Sweigart',
      type: 'book',
      category: 'tech',
      tags: ['Python', 'Practical', 'Automation'],
    ),
    const Resource(
      id: 'py_3',
      title: 'Python.org Documentation',
      author: 'Python Software Foundation',
      type: 'website',
      category: 'tech',
      tags: ['Python', 'Official', 'Reference'],
    ),
  ],
  'data_structures': [
    const Resource(
      id: 'ds_1',
      title: 'Introduction to Algorithms',
      author: 'CLRS (Cormen, Leiserson, Rivest, Stein)',
      type: 'book',
      category: 'tech',
      tags: ['Algorithms', 'Data Structures', 'Advanced'],
    ),
    const Resource(
      id: 'ds_2',
      title: 'Data Structures and Algorithms Made Easy',
      author: 'Narasimha Karumanchi',
      type: 'book',
      category: 'tech',
      tags: ['Data Structures', 'Interview', 'Practical'],
    ),
  ],
  'algorithms': [
    const Resource(
      id: 'alg_1',
      title: 'Algorithm Design Manual',
      author: 'Steven Skiena',
      type: 'book',
      category: 'tech',
      tags: ['Algorithms', 'Problem Solving', 'Comprehensive'],
    ),
  ],
  'databases': [
    const Resource(
      id: 'db_1',
      title: 'SQL Performance Explained',
      author: 'Markus Winand',
      type: 'book',
      category: 'tech',
      tags: ['SQL', 'Databases', 'Performance'],
    ),
    const Resource(
      id: 'db_2',
      title: 'Database Design Manual',
      author: 'Matthew Kuzminski',
      type: 'book',
      category: 'tech',
      tags: ['Databases', 'Design', 'Best Practices'],
    ),
  ],
  'web_dev': [
    const Resource(
      id: 'web_1',
      title: 'Eloquent JavaScript',
      author: 'Marijn Haverbeke',
      type: 'book',
      category: 'tech',
      tags: ['JavaScript', 'Web', 'Programming'],
    ),
    const Resource(
      id: 'web_2',
      title: 'MDN Web Docs',
      author: 'Mozilla',
      type: 'website',
      category: 'tech',
      tags: ['Web', 'Reference', 'Tutorial'],
    ),
  ],
  'ml_basics': [
    const Resource(
      id: 'ml_1',
      title: 'Hands-On Machine Learning',
      author: 'Aurélien Géron',
      type: 'book',
      category: 'tech',
      tags: ['ML', 'Python', 'Practical'],
    ),
    const Resource(
      id: 'ml_2',
      title: 'Machine Learning Yearning',
      author: 'Andrew Ng',
      type: 'book',
      category: 'tech',
      tags: ['ML', 'Best Practices', 'Strategy'],
    ),
  ],
  'data_scientist': [
    const Resource(
      id: 'ds_prof_1',
      title: 'Introduction to Statistical Learning',
      author: 'James, Witten, Hastie, Tibshirani',
      type: 'book',
      category: 'tech',
      tags: ['Data Science', 'Statistics', 'ML'],
    ),
  ],

  // ── HEALTHCARE / MBBS TRACK ─────────────────────────────────────────────
  'bio_basics': [
    const Resource(
      id: 'bio_1',
      title: 'Campbell Biology',
      author: 'Jane B. Reece, Lisa A. Urry',
      type: 'book',
      category: 'health',
      tags: ['Biology', 'MBBS', 'Comprehensive'],
    ),
    const Resource(
      id: 'bio_2',
      title: 'Biology: A Guide for the Perplexed',
      author: 'Lewis Wolpert',
      type: 'book',
      category: 'health',
      tags: ['Biology', 'Foundation', 'Clear'],
    ),
  ],
  'chemistry': [
    const Resource(
      id: 'chem_1',
      title: 'Chemistry (Zumdahl & Zumdahl)',
      author: 'Steven S. Zumdahl, Susan A. Zumdahl',
      type: 'book',
      category: 'health',
      tags: ['Chemistry', 'MBBS', 'Organic & Inorganic'],
    ),
    const Resource(
      id: 'chem_2',
      title: 'Organic Chemistry as a Second Language',
      author: 'David Klein',
      type: 'book',
      category: 'health',
      tags: ['Chemistry', 'Organic', 'Beginner Friendly'],
    ),
    const Resource(
      id: 'chem_3',
      title: 'Medical Chemistry (Biochemistry)',
      author: 'Harpers Illustrated Biochemistry',
      type: 'book',
      category: 'health',
      tags: ['Chemistry', 'Biochemistry', 'Medical'],
    ),
  ],
  'anatomy': [
    const Resource(
      id: 'anat_1',
      title: 'Gray\'s Anatomy for Students',
      author: 'Richard Drake, A. Wayne Vogl',
      type: 'book',
      category: 'health',
      tags: ['Anatomy', 'MBBS', 'Standard Reference'],
    ),
    const Resource(
      id: 'anat_2',
      title: 'Moore\'s Clinical Anatomy',
      author: 'Keith L. Moore, Anne M.R. Agur',
      type: 'book',
      category: 'health',
      tags: ['Anatomy', 'Clinical', 'MBBS'],
    ),
    const Resource(
      id: 'anat_3',
      title: 'Cunningham\'s Manual of Practical Anatomy',
      author: 'G.J. Romanes',
      type: 'book',
      category: 'health',
      tags: ['Anatomy', 'Practical', 'Dissection'],
    ),
  ],
  'patient_comm': [
    const Resource(
      id: 'pc_1',
      title: 'Effective Communication in Healthcare',
      author: 'Suzanne C. O\'Brien',
      type: 'book',
      category: 'health',
      tags: ['Communication', 'Medical', 'Patient Care'],
    ),
    const Resource(
      id: 'pc_2',
      title: 'The Art of Medicine: Empathetic Communication',
      author: 'Rita Charon',
      type: 'book',
      category: 'health',
      tags: ['Communication', 'Empathy', 'Patient'],
    ),
  ],
  'doctor': [
    const Resource(
      id: 'doc_1',
      title: 'Harrison\'s Principles of Internal Medicine',
      author: 'Dennis L. Kasper, Anthony S. Fauci',
      type: 'book',
      category: 'health',
      tags: ['Medicine', 'MBBS', 'Advanced'],
    ),
    const Resource(
      id: 'doc_2',
      title: 'MBBS Final Year Reference Guide',
      author: 'Various Authors',
      type: 'book',
      category: 'health',
      tags: ['MBBS', 'Final Year', 'Exam Prep'],
    ),
  ],

  // ── BUSINESS TRACK ────────────────────────────────────────────────────
  'accounting': [
    const Resource(
      id: 'acc_1',
      title: 'Accounting Principles',
      author: 'Jerry J. Weygandt, Paul D. Kimmel',
      type: 'book',
      category: 'business',
      tags: ['Accounting', 'Fundamentals', 'ACCA'],
    ),
    const Resource(
      id: 'acc_2',
      title: 'Financial Accounting: An Introduction',
      author: 'Henry Dauderis, David Annand',
      type: 'book',
      category: 'business',
      tags: ['Accounting', 'Basics', 'Clear'],
    ),
  ],
  'excel': [
    const Resource(
      id: 'excel_1',
      title: 'Excel for Business Analysis',
      author: 'Fryman & Shah',
      type: 'book',
      category: 'business',
      tags: ['Excel', 'Data Analysis', 'Business'],
    ),
    const Resource(
      id: 'excel_2',
      title: 'Microsoft Excel Official Support',
      author: 'Microsoft',
      type: 'website',
      category: 'business',
      tags: ['Excel', 'Official', 'Tutorial'],
    ),
  ],
  'fin_modeling': [
    const Resource(
      id: 'fm_1',
      title: 'Financial Modeling Handbook',
      author: 'Antje Evermore',
      type: 'book',
      category: 'business',
      tags: ['Finance', 'Modeling', 'Valuation'],
    ),
  ],
  'business_analyst': [
    const Resource(
      id: 'ba_1',
      title: 'Business Analysis Handbook',
      author: 'Kathleen B. Hass, Donald J. Wessels',
      type: 'book',
      category: 'business',
      tags: ['Business Analyst', 'Requirements', 'Process'],
    ),
  ],

  // ── EDUCATION TRACK ───────────────────────────────────────────────────
  'pedagogy': [
    const Resource(
      id: 'ped_1',
      title: 'How Learning Works',
      author: 'Susan Ambrose, Michael W. Bridges',
      type: 'book',
      category: 'education',
      tags: ['Pedagogy', 'Teaching', 'Learning'],
    ),
    const Resource(
      id: 'ped_2',
      title: 'The Craft of Teaching',
      author: 'Daphne Patai',
      type: 'book',
      category: 'education',
      tags: ['Teaching', 'Classroom', 'Techniques'],
    ),
  ],
  'curriculum': [
    const Resource(
      id: 'curr_1',
      title: 'Curriculum Development Handbook',
      author: 'Robert A. Reiser, John V. Dempsey',
      type: 'book',
      category: 'education',
      tags: ['Curriculum', 'Design', 'Education'],
    ),
  ],
  'teacher': [
    const Resource(
      id: 'teach_1',
      title: 'Becoming a Better Teacher',
      author: 'Herb Kohl',
      type: 'book',
      category: 'education',
      tags: ['Teacher', 'Development', 'Classroom'],
    ),
  ],

  // ── SKILLED TRADES TRACK ──────────────────────────────────────────────
  'tech_drawing': [
    const Resource(
      id: 'td_1',
      title: 'Technical Drawing Handbook',
      author: 'Alexander Newell',
      type: 'book',
      category: 'trades',
      tags: ['Drawing', 'Technical', 'Engineering'],
    ),
  ],
  'physics': [
    const Resource(
      id: 'phys_1',
      title: 'Physics for Engineers and Scientists',
      author: 'Hans C. Ohanian, John T. Markert',
      type: 'book',
      category: 'trades',
      tags: ['Physics', 'Engineering', 'Applied'],
    ),
  ],
  'safety': [
    const Resource(
      id: 'safe_1',
      title: 'Occupational Safety and Health Standards',
      author: 'OSHA',
      type: 'website',
      category: 'trades',
      tags: ['Safety', 'Standards', 'OSHA'],
    ),
  ],
  'civil_tech': [
    const Resource(
      id: 'civil_1',
      title: 'Civil Engineering Reference Manual',
      author: 'Michael Lindeburg',
      type: 'book',
      category: 'trades',
      tags: ['Civil Engineering', 'Reference', 'Professional'],
    ),
  ],
};

/// Get resources by career category
List<Resource> getResourcesByCategory(String category) {
  final allResources = <Resource>[];
  final resources = skillResourcesMap();

  // Get all resources for skills in this category
  for (final skillResources in resources.values) {
    for (final resource in skillResources) {
      if (resource.category == category) {
        allResources.add(resource);
      }
    }
  }

  // Remove duplicates
  final uniqueMap = <String, Resource>{};
  for (final resource in allResources) {
    uniqueMap[resource.id] = resource;
  }

  return uniqueMap.values.toList();
}

/// Get resources for a specific skill
List<Resource> getResourcesBySkill(String skillId) {
  final resources = skillResourcesMap();
  return resources[skillId] ?? [];
}
