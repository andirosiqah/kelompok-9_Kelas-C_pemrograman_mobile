class UserModel {
  final String uid;
  final String name;
  final String email;
  final String username;
  final int age;
  final String gender;
  final double weight;
  final int dailyGoalMl;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.username,
    this.age = 0,
    this.gender = '',
    this.weight = 0,
    this.dailyGoalMl = 2000,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] as String? ?? '',
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      username: map['username'] as String? ?? '',
      age: (map['age'] as num?)?.toInt() ?? 0,
      gender: map['gender'] as String? ?? '',
      weight: (map['weight'] as num?)?.toDouble() ?? 0.0,
      dailyGoalMl: (map['dailyGoalMl'] as num?)?.toInt() ?? 2000,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'username': username,
      'age': age,
      'gender': gender,
      'weight': weight,
      'dailyGoalMl': dailyGoalMl,
    };
  }
}