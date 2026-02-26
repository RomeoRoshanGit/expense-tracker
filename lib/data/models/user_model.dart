import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  UserModel({
    super.nickname,
    required super.token,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      nickname: json['nickname'],
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nickname': nickname,
      'token': token,
    };
  }
}
