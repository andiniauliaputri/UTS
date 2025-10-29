class UserModel {
  int id;
  String name;
  String email;
  String password;
  bool reminderActive;
  bool shubuhReminder;
  bool dhuhrReminder;
  bool asharReminder;
  bool maghribReminder;
  bool isyaReminder;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.reminderActive,
    required this.shubuhReminder,
    required this.dhuhrReminder,
    required this.asharReminder,
    required this.maghribReminder,
    required this.isyaReminder,
  });

  // JSON serialization
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      password: json['password'],
      reminderActive: json['reminderActive'] ?? true,
      shubuhReminder: json['shubuhReminder'] ?? true,
      dhuhrReminder: json['dhuhrReminder'] ?? true,
      asharReminder: json['asharReminder'] ?? true,
      maghribReminder: json['maghribReminder'] ?? true,
      isyaReminder: json['isyaReminder'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'reminderActive': reminderActive,
      'shubuhReminder': shubuhReminder,
      'dhuhrReminder': dhuhrReminder,
      'asharReminder': asharReminder,
      'maghribReminder': maghribReminder,
      'isyaReminder': isyaReminder,
    };
  }
}
