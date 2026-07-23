enum ProjectStatus { planning, inProgress, completed, onHold }

extension ProjectStatusX on ProjectStatus {
  String get label {
    switch (this) {
      case ProjectStatus.planning:
        return 'Planning';
      case ProjectStatus.inProgress:
        return 'In Progress';
      case ProjectStatus.completed:
        return 'Completed';
      case ProjectStatus.onHold:
        return 'On Hold';
    }
  }

  static ProjectStatus fromLabel(String value) {
    return ProjectStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ProjectStatus.planning,
    );
  }
}

class Project {
  final String id;
  final String title;
  final String role;
  final String description;
  final String techStack; // comma separated tags
  final ProjectStatus status;
  final DateTime startDate;
  final DateTime? endDate;
  final String link; // repo / demo / portfolio link
  final String achievements; // professional record / notes
  final DateTime createdAt;
  final DateTime updatedAt;

  Project({
    required this.id,
    required this.title,
    required this.role,
    required this.description,
    required this.techStack,
    required this.status,
    required this.startDate,
    this.endDate,
    required this.link,
    required this.achievements,
    required this.createdAt,
    required this.updatedAt,
  });

  List<String> get tags => techStack
      .split(',')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  Project copyWith({
    String? title,
    String? role,
    String? description,
    String? techStack,
    ProjectStatus? status,
    DateTime? startDate,
    DateTime? endDate,
    String? link,
    String? achievements,
  }) {
    return Project(
      id: id,
      title: title ?? this.title,
      role: role ?? this.role,
      description: description ?? this.description,
      techStack: techStack ?? this.techStack,
      status: status ?? this.status,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      link: link ?? this.link,
      achievements: achievements ?? this.achievements,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'role': role,
      'description': description,
      'techStack': techStack,
      'status': status.name,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'link': link,
      'achievements': achievements,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Project.fromMap(Map<String, dynamic> map) {
    return Project(
      id: map['id'] as String,
      title: map['title'] as String,
      role: map['role'] as String? ?? '',
      description: map['description'] as String? ?? '',
      techStack: map['techStack'] as String? ?? '',
      status: ProjectStatusX.fromLabel(map['status'] as String),
      startDate: DateTime.parse(map['startDate'] as String),
      endDate: map['endDate'] != null
          ? DateTime.parse(map['endDate'] as String)
          : null,
      link: map['link'] as String? ?? '',
      achievements: map['achievements'] as String? ?? '',
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }
}
