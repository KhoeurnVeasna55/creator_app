import 'package:creator_shop_app/features/auth_screen/models/user_model.dart';

class GoogleResponse {
  final String? token;
  final UserModel? user;

  GoogleResponse({this.token, this.user});

  factory GoogleResponse.fromJson(Map<String, dynamic> json) {
    return GoogleResponse(
      token: json['token'],
      user: json['user'] != null ? UserModel.fromJson(json['user']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {"token": token, "user": user?.toJson()};
  }
}
