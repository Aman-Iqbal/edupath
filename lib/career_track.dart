import 'package:edupath/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
 
 
 
 
@HiveType(typeId: 1)
class CareerTrack extends HiveObject {
  @HiveField(0)
  int index;
 
  @HiveField(1)
  String name;
 
  @HiveField(2)
  String description;
 
  @HiveField(3)
  List<String> topCareers;
 
  @HiveField(4)
  List<String> requiredSkills;
 
  @HiveField(5)
  double fitScore; // 0–100
 
  CareerTrack({
    required this.index,
    required this.name,
    required this.description,
    required this.topCareers,
    required this.requiredSkills,
    this.fitScore = 0,
  });
 
  Color get color => AppColors.trackColors[index % AppColors.trackColors.length];
 
  List<Color> get gradientColors =>
      AppColors.trackGradients[index % AppColors.trackGradients.length];
 
  String get emoji {
    const emojis = ['💻', '🏥', '📚', '💼', '🔧'];
    return emojis[index % emojis.length];
  }
}
 
// Manual Hive adapter
class CareerTrackAdapter extends TypeAdapter<CareerTrack> {
  @override
  final int typeId = 1;
 
  @override
  CareerTrack read(BinaryReader reader) {
    return CareerTrack(
      index:          reader.readInt(),
      name:           reader.readString(),
      description:    reader.readString(),
      topCareers:     reader.readList().cast<String>(),
      requiredSkills: reader.readList().cast<String>(),
      fitScore:       reader.readDouble(),
    );
  }
 
  @override
  void write(BinaryWriter writer, CareerTrack obj) {
    writer.writeInt(obj.index);
    writer.writeString(obj.name);
    writer.writeString(obj.description);
    writer.writeList(obj.topCareers);
    writer.writeList(obj.requiredSkills);
    writer.writeDouble(obj.fitScore);
  }
}
 
// ── Static career data ─────────────────────────────────────────────────────
List<CareerTrack> get defaultCareerTracks => [
  CareerTrack(
    index: 0,
    name: 'Technology',
    description: 'Software development, data science, IT systems, cybersecurity, and AI/ML engineering.',
    topCareers: ['Software Engineer', 'Data Scientist', 'Cybersecurity Analyst', 'Mobile Developer', 'ML Engineer'],
    requiredSkills: ['Python Basics', 'Data Structures', 'Algorithms', 'Databases', 'Web Development', 'ML Fundamentals'],
  ),
  CareerTrack(
    index: 1,
    name: 'Healthcare',
    description: 'Medicine, nursing, pharmacy, public health, and medical technology.',
    topCareers: ['Doctor (MBBS)', 'Registered Nurse', 'Pharmacist', 'Medical Lab Technician', 'Public Health Officer'],
    requiredSkills: ['Biology Fundamentals', 'Chemistry', 'Anatomy', 'Patient Communication', 'Medical Ethics'],
  ),
  CareerTrack(
    index: 2,
    name: 'Education',
    description: 'Teaching, academic research, curriculum design, and educational administration.',
    topCareers: ['Secondary Teacher', 'University Lecturer', 'Curriculum Designer', 'Education Researcher', 'School Principal'],
    requiredSkills: ['Subject Mastery', 'Pedagogy', 'Communication', 'Assessment Design', 'Classroom Management'],
  ),
  CareerTrack(
    index: 3,
    name: 'Business',
    description: 'Management, accounting, finance, marketing, and entrepreneurship.',
    topCareers: ['Business Analyst', 'Accountant (ACCA)', 'Marketing Manager', 'Entrepreneur', 'HR Manager'],
    requiredSkills: ['Accounting Basics', 'Business Communication', 'Excel & Data Analysis', 'Financial Modeling', 'Marketing Fundamentals'],
  ),
  CareerTrack(
    index: 4,
    name: 'Skilled Trades',
    description: 'Engineering technology, construction, agriculture, and technical vocational work.',
    topCareers: ['Civil Engineer Tech', 'Electrician', 'Agricultural Officer', 'Construction Manager', 'Auto Mechanic'],
    requiredSkills: ['Technical Drawing', 'Physics Basics', 'Safety Standards', 'Equipment Operation', 'Project Planning'],
  ),
];
 
