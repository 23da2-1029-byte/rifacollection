import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';

class UserProvider extends ChangeNotifier {
  UserModel _user = UserModel(
    id: '',
    fullName: '',
    email: '',
    phone: '',
    address: '',
  );

  StreamSubscription<User?>? _authSub;

  UserProvider() {
    // Auto-load profile from Firestore on every cold start
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _loadProfile(user.uid);
      } else {
        _user = UserModel(
          id: '',
          fullName: '',
          email: '',
          phone: '',
          address: '',
        );
        notifyListeners();
      }
    });
  }

  UserModel get user => _user;

  void updateUser(UserModel updatedUser) {
    _user = updatedUser;
    notifyListeners();
  }

  Future<void> _loadProfile(String uid) async {
    try {
      final profile = await FirestoreService().getUserProfile(uid);
      if (profile != null) {
        _user = profile;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('[UserProvider] Failed to load profile: $e');
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
