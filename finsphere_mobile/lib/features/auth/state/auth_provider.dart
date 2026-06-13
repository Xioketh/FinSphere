import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:finsphere_mobile/features/auth/services/user_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

// 1. Provide the AuthService globally
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

// 2. Provide a Stream that the UI can listen to for Login/Logout events
final authStateProvider = StreamProvider<User?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges;
});

final userServiceProvider = Provider<UserService>((ref) {
  return UserService();
});

final userProfileStatusProvider = FutureProvider.family<bool, String>((
  ref,
  uid,
) async {
  try {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();

    return doc.exists;
  } catch (e) {
    print("Error checking profile status: $e");
    return false; // Default to false if there's a network error
  }
});
