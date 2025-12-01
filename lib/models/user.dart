// ## User Model
// lib/models/user.dart


class User {
  String id;
  String name;
  String email;
  String userKey;
  List<String> taskIds;
  String ip;
  String userAgent;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.userKey,
    required this.taskIds,
    required this.ip,
    required this.userAgent,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      userKey: json['userKey'],
      taskIds: List<String>.from(json['taskIds']),
      ip: json['ip'],
      userAgent: json['userAgent'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'userKey': userKey,
      'taskIds': taskIds,
      'ip': ip,
      'userAgent': userAgent,
    };
  }
}
