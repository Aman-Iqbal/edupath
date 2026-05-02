
import 'package:hive/hive.dart';
  
@HiveType(typeId: 0)
class UserProfile extends HiveObject {
  @HiveField(0)
  String id;
 
  @HiveField(1)
  String name;
 
  @HiveField(2)
  int age;
 
  @HiveField(3)
  String educationLevel; // 'matric','intermediate','bachelors','masters'
 
  @HiveField(4)
  List<String> interests;
 
  @HiveField(5)
  List<double> skillScores; // 10 skill dimensions 0.0–1.0
 
  @HiveField(6)
  int selectedTrackIndex; // 0–4
 
  @HiveField(7)
  List<String> completedSkills;
 
  @HiveField(8)
  int hoursPerDay; // 1–4
 
  @HiveField(9)
  int daysActive;
 
  @HiveField(10)
  double readinessWeeks;
 
  @HiveField(11)
  DateTime createdAt;
 
  UserProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.educationLevel,
    required this.interests,
    required this.skillScores,
    this.selectedTrackIndex = -1,
    this.completedSkills = const [],
    this.hoursPerDay = 2,
    this.daysActive = 0,
    this.readinessWeeks = 0,
    required this.createdAt,
  });
}
 
// ── Manually written adapter (avoids build_runner in demo) ───────────────────
class UserProfileAdapter extends TypeAdapter<UserProfile> {
  @override
  final int typeId = 0;
 
  @override
  UserProfile read(BinaryReader reader) {
    return UserProfile(
      id:             reader.readString(),
      name:           reader.readString(),
      age:            reader.readInt(),
      educationLevel: reader.readString(),
      interests:      reader.readList().cast<String>(),
      skillScores:    reader.readList().cast<double>(),
      selectedTrackIndex: reader.readInt(),
      completedSkills:reader.readList().cast<String>(),
      hoursPerDay:    reader.readInt(),
      daysActive:     reader.readInt(),
      readinessWeeks: reader.readDouble(),
      createdAt:      DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }
 
  @override
  void write(BinaryWriter writer, UserProfile obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.name);
    writer.writeInt(obj.age);
    writer.writeString(obj.educationLevel);
    writer.writeList(obj.interests);
    writer.writeList(obj.skillScores);
    writer.writeInt(obj.selectedTrackIndex);
    writer.writeList(obj.completedSkills);
    writer.writeInt(obj.hoursPerDay);
    writer.writeInt(obj.daysActive);
    writer.writeDouble(obj.readinessWeeks);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
  }
}
