import '../db/db.dart';

class UserModel {
  int user_id;
  String user_name;
  String user_email;
  String user_password;

  UserModel({
    required this.user_id,
    required this.user_name,
    required this.user_email,
    required this.user_password,
  });

  factory UserModel.fromMap(Map<String, dynamic> maps) {
    return UserModel(
      user_id: maps[AppDataBase.columnUserId],
      user_name: maps[AppDataBase.columnUserName],
      user_email: maps[AppDataBase.columnUserEmail],
      user_password: maps[AppDataBase.columnUserPassword],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      AppDataBase.columnUserName: user_name,
      AppDataBase.columnUserEmail: user_email,
      AppDataBase.columnUserPassword: user_password,
    };
  }
}
