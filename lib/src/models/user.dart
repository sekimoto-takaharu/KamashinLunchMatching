import 'dart:typed_data';

enum AgeGroup { secret, twenties, thirties, forties, fiftiesAndAbove }

extension AgeGroupLabel on AgeGroup {
  String get label {
    switch (this) {
      case AgeGroup.secret:
        return '秘密';
      case AgeGroup.twenties:
        return '20代';
      case AgeGroup.thirties:
        return '30代';
      case AgeGroup.forties:
        return '40代';
      case AgeGroup.fiftiesAndAbove:
        return '50代以上';
    }
  }
}

class User {
  User({
    required this.id,
    required this.name,
    required this.furigana,
    required this.selfIntroduction,
    required this.department,
    required this.role,
    required this.joinDate,
    required this.gender,
    required this.ageGroup,
    required this.interests,
    required this.photoLabel,
    this.photoBytes,
    required this.virtuePoint,
    required this.slackUserId,
    required this.slackDisplayName,
    required this.slackEmail,
    required this.googleEmail,
    required this.googleDisplayName,
  });

  final String id;
  final String name;
  final String furigana;
  final String selfIntroduction;
  final String department;
  final String role;
  final DateTime joinDate;
  final String gender;
  final AgeGroup ageGroup;
  final List<String> interests;
  final String photoLabel;
  final Uint8List? photoBytes;
  final int virtuePoint;
  final String slackUserId;
  final String slackDisplayName;
  final String slackEmail;
  final String googleEmail;
  final String googleDisplayName;

  User copyWith({
    String? id,
    String? name,
    String? furigana,
    String? selfIntroduction,
    String? department,
    String? role,
    DateTime? joinDate,
    String? gender,
    AgeGroup? ageGroup,
    List<String>? interests,
    String? photoLabel,
    Uint8List? photoBytes,
    int? virtuePoint,
    String? slackUserId,
    String? slackDisplayName,
    String? slackEmail,
    String? googleEmail,
    String? googleDisplayName,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      furigana: furigana ?? this.furigana,
      selfIntroduction: selfIntroduction ?? this.selfIntroduction,
      department: department ?? this.department,
      role: role ?? this.role,
      joinDate: joinDate ?? this.joinDate,
      gender: gender ?? this.gender,
      ageGroup: ageGroup ?? this.ageGroup,
      interests: interests ?? this.interests,
      photoLabel: photoLabel ?? this.photoLabel,
      photoBytes: photoBytes ?? this.photoBytes,
      virtuePoint: virtuePoint ?? this.virtuePoint,
      slackUserId: slackUserId ?? this.slackUserId,
      slackDisplayName: slackDisplayName ?? this.slackDisplayName,
      slackEmail: slackEmail ?? this.slackEmail,
      googleEmail: googleEmail ?? this.googleEmail,
      googleDisplayName: googleDisplayName ?? this.googleDisplayName,
    );
  }
}
