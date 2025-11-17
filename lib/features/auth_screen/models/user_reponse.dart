  import 'package:creator_shop_app/features/auth_screen/models/user_model.dart';

  class UserResponse {
    final String? token;
    final UserModel? user;

    UserResponse({
      this.token,
      this.user,
    });

    factory UserResponse.fromJson(Map<String, dynamic> json) {
      return UserResponse(
        token: json['token'],
        user: json['user'] != null ? UserModel.fromJson(json['user']) : null,
      );
    }

    Map<String, dynamic> toJson() {
      return {
        "token": token,
        "user": user?.toJson(),
      };
    }
  }
