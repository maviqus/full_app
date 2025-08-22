import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:blocc/features/auth/data/models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<void> upsertUser(UserModel user);
  Future<UserModel?> getUserById(String uid);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseFirestore _firestore;

  AuthRemoteDataSourceImpl({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _usersCol =>
      _firestore.collection('users');

  @override
  Future<void> upsertUser(UserModel user) async {
    await _usersCol.doc(user.id).set(user.toJson(), SetOptions(merge: true));
  }

  @override
  Future<UserModel?> getUserById(String uid) async {
    final snap = await _usersCol.doc(uid).get();
    if (!snap.exists) return null;
    return UserModel.fromJson(snap.data()!);
  }
}
