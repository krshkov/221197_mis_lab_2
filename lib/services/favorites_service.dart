import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/meal_summary.dart';

class FavoritesService {
  static final _firestore = FirebaseFirestore.instance;
  static final _uid = FirebaseAuth.instance.currentUser!.uid;

  static CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection("users").doc(_uid).collection("favorites");

  // ------------------------------------------------------
  // Add favorite
  // ------------------------------------------------------
  static Future<void> addFavorite(MealSummary meal) {
    return _col.doc(meal.id).set({
      "id": meal.id,
      "name": meal.name,
      "thumbnail": meal.thumbnail,
    });
  }

  // ------------------------------------------------------
  // Remove favorite
  // ------------------------------------------------------
  static Future<void> removeFavorite(String mealId) {
    return _col.doc(mealId).delete();
  }

  // ------------------------------------------------------
  // Check if favorite
  // ------------------------------------------------------
  static Future<bool> isFavorite(String mealId) async {
    final doc = await _col.doc(mealId).get();
    return doc.exists;
  }

  // ------------------------------------------------------
  // Listen to favorites list
  // ------------------------------------------------------
  static Stream<List<MealSummary>> streamFavorites() {
    return _col.snapshots().map((snap) {
      return snap.docs
          .map((d) => MealSummary(
        id: d["id"],
        name: d["name"],
        thumbnail: d["thumbnail"],
      ))
          .toList();
    });
  }
}
