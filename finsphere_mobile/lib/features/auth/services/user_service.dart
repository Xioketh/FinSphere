import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Saves the financial profile to a 'users' collection in Firestore
  Future<void> saveUserProfile(User user, Map<String, dynamic> profileData) async {
    await _db.collection('users').doc(user.uid).set({
      'email': user.email,
      'income': profileData['income'],
      'savings_goal': profileData['goal'],
      'risk_preference': profileData['risk'],
      'updated_at': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true)); // merge: true prevents overwriting existing data if we update later
  }
}