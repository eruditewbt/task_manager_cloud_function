// ## Task Model
// lib/models/task.dart


class Task {
  int? isarId;
  String? id;
  String? creator;
  String title;
  String? type;
  bool? shared;
  DateTime? startDate;
  DateTime? endDate;
  String? duration;
  String? priority;
  String? description;
  String? location;
  List<String>? links;
  List<String>? attachments;
  String? status;
  String? subtitle;
  String? time;
  int? timeSpent;
  bool? isRecurring;
  String? recurrenceRule;
  List<Comment>? comments;
  List<SharedUser>? sharedUser;

  Task({
    this.id,
    this.creator,
    required this.title,
    this.type,
    this.shared,
    this.startDate,
    this.endDate,
    this.duration,
    this.priority,
    this.description,
    this.location,
    this.links,
    this.attachments,
    this.status,
    this.subtitle,
    this.time,
    this.timeSpent,
    this.isRecurring,
    this.recurrenceRule,
    this.comments,
    this.sharedUser,
    this.isarId,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      //  != null ? Id.parse(json['_id']) : null,
      creator: json['creator'],
      title: json['title'],
      type: json['type'],
      shared: json['shared'],
      startDate:
          json['startDate'] != null ? DateTime.parse(json['startDate']) : null,
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
      duration: json['duration'],
      priority: json['priority'],
      description: json['description'],
      location: json['location'],
      links: json['links'] != null ? List<String>.from(json['links']) : null,
      attachments: json['attachments'] != null
          ? List<String>.from(json['attachments'])
          : null,
      status: json['status'],
      subtitle: json['subtitle'],
      time: json['time'],
      timeSpent: json['timeSpent'],
      isRecurring: json['isRecurring'],
      recurrenceRule: json['recurrenceRule'],
      comments: json['comments'] != null
          ? List<Comment>.from(
              json['comments'].map((comment) => Comment.fromJson(comment)))
          : null,
      sharedUser: json['sharedUser'] != null
          ? List<SharedUser>.from(json['sharedUser']
              .map((sharedUser) => SharedUser.fromJson(sharedUser)))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'creator': creator,
      'title': title,
      'type': type,
      'shared': shared,
      'startDate': startDate?.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'duration': duration,
      'priority': priority,
      'description': description,
      'location': location,
      'links': links,
      'attachments': attachments,
      'status': status,
      'subtitle': subtitle,
      'time': time,
      'timeSpent': timeSpent,
      'isRecurring': isRecurring,
      'recurrenceRule': recurrenceRule,
      'comments': comments?.map((comment) => comment.toJson()).toList(),
      'sharedUser':
          sharedUser?.map((sharedUser) => sharedUser.toJson()).toList(),
    };
  }

  Task copyWith(
    Task task, {
    int? isarId,
    String? id,
    String? creator,
    String? title,
    String? type,
    bool? shared,
    DateTime? startDate,
    DateTime? endDate,
    String? duration,
    String? priority,
    String? description,
    String? location,
    List<String>? links,
    List<String>? attachments,
    String? status,
    String? subtitle,
    String? time,
    int? timeSpent,
    bool? isRecurring,
    String? recurrenceRule,
    List<Comment>? comments,
    List<SharedUser>? sharedUser,
  }) {
    return Task(
      isarId: isarId ?? this.isarId,
      id: id ?? this.id,
      creator: creator ?? this.creator,
      title: title ?? this.title,
      type: type ?? this.type,
      shared: shared ?? this.shared,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      duration: duration ?? this.duration,
      priority: priority ?? this.priority,
      description: description ?? this.description,
      location: location ?? this.location,
      links: links ?? this.links,
      attachments: attachments ?? this.attachments,
      status: status ?? this.status,
      subtitle: subtitle ?? this.subtitle,
      time: time ?? this.time,
      timeSpent: timeSpent ?? this.timeSpent,
      isRecurring: isRecurring ?? this.isRecurring,
      recurrenceRule: recurrenceRule ?? this.recurrenceRule,
      comments: comments ?? this.comments,
      sharedUser: sharedUser ?? this.sharedUser,
    );
  }
}


class Comment {
  String? text;
  String? authorId;
  DateTime? timestamp;

  Comment({
    this.text,
    this.authorId,
    this.timestamp,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      text: json['text'],
      authorId: json['authorId'],
      timestamp:
          json['timestamp'] != null ? DateTime.parse(json['timestamp']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'authorId': authorId,
      'timestamp': timestamp?.toIso8601String(),
    };
  }

  Comment copyWith({
    String? text,
    String? authorId,
    DateTime? timestamp,
  }) {
    return Comment(
      text: text ?? this.text,
      authorId: authorId ?? this.authorId,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}


class SharedUser {
  String? id;
  String? status;
  int? timeSpent;

  SharedUser({
    this.id,
    this.status,
    this.timeSpent,
  });

  factory SharedUser.fromJson(Map<String, dynamic> json) {
    return SharedUser(
      id: json['id'],
      status: json['status'],
      timeSpent: json['timeSpent'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'status': status,
      'timeSpent': timeSpent,
    };
  }

  SharedUser copyWith({
    String? id,
    String? status,
    int? timeSpent,
  }) {
    return SharedUser(
      id: id ?? this.id,
      status: status ?? this.status,
      timeSpent: timeSpent ?? this.timeSpent,
    );
  }
}
