import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fitness/model/user_model.dart';

// DatabaseService manages all Firestore operations for user profiles.
class DatabaseService {
  // Instance of Firestore to interact with the database.
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  // Instance of FirebaseAuth to identify the current user.
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Reference to the 'user_profiles' collection in Firestore.
  final CollectionReference userProfileCollection = FirebaseFirestore.instance
      .collection('user_profiles');

  // Getter for the current user's unique ID from Firebase Auth.
  String? get currentUserId => _auth.currentUser?.uid;

  // Saves or updates a UserProfile object in Firestore.
  // Uses the user's UID as the document ID for easy retrieval.
  Future<void> saveUserProfile(UserProfile profile) async {
    if (currentUserId != null) {
      return await userProfileCollection
          .doc(currentUserId)
          .set(profile.toMap());
    }
  }

  // Fetches the user profile document from Firestore for the current user.
  // Returns a UserProfile object if the document exists, otherwise null.
  Future<UserProfile?> getUserProfile() async {
    if (currentUserId != null) {
      DocumentSnapshot doc =
          await userProfileCollection.doc(currentUserId).get();

      if (doc.exists) {
        // Map the document data back into a UserProfile model.
        return UserProfile.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }
    }
    return null;
  }

  // Provides a continuous stream of the user's profile data.
  // Useful for UI components that need to update in real-time when the database changes.
  Stream<UserProfile?> streamUserProfile() {
    if (currentUserId != null) {
      return userProfileCollection.doc(currentUserId).snapshots().map((doc) {
        if (doc.exists) {
          return UserProfile.fromMap(
            doc.id,
            doc.data() as Map<String, dynamic>,
          );
        }
        return null;
      });
    }
    // Return an empty stream if no user is logged in.
    return Stream.value(null);
  }
}
