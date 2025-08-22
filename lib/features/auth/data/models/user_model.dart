import 'package:blocc/features/auth/domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    super.displayName,
    super.email,
    super.photoURL,
    super.isAnonymous,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      displayName: json['displayName'] as String?,
      email: json['email'] as String?,
      photoURL: json['photoURL'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'displayName': displayName,
      'email': email,
      'photoURL': photoURL,
    };
  }

  factory UserModel.fromGoogleUser(dynamic googleUser) {
    try {
      return UserModel(
        id: googleUser.id ?? '',
        displayName: googleUser.displayName,
        email: googleUser.email,
        photoURL: googleUser.photoUrl,
        isAnonymous: false,
      );
    } catch (e) {
      print('Error creating UserModel from Google user: $e');
      return const UserModel(
        id: 'unknown',
        displayName: 'Unknown User',
        email: 'unknown@example.com',
      );
    }
  }
}
