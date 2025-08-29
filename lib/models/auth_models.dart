class LoginRequest {
  final String identifier; // email or phone
  final String password;
  LoginRequest({required this.identifier, required this.password});
   Map<String, dynamic> toJson() => {
    'emailOrPhone': identifier,
    'password': password,
  };
}

class RegisterRequest {
  final String fullName;
  final String email;
  final String phone;
  final String password;
  RegisterRequest({required this.fullName, required this.email, required this.phone, required this.password});
  Map<String, dynamic> toJson() => {'fullName': fullName, 'email': email, 'phone': phone, 'password': password};
}

class AuthTokens {
  final String accessToken;
  final String refreshToken;
  AuthTokens({required this.accessToken, required this.refreshToken});
  factory AuthTokens.fromJson(Map<String, dynamic> j) => AuthTokens(accessToken: j['accessToken'], refreshToken: j['refreshToken']);
}

class MeInfo {
  final String? sub;
  final String? email;
  final String? name;
  MeInfo({this.sub, this.email, this.name});
  factory MeInfo.fromJson(Map<String, dynamic> j) => MeInfo(sub: j['sub'] as String?, email: j['email'] as String?, name: j['name'] as String?);
}
