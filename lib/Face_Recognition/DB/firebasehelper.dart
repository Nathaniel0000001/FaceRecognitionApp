import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseHelper {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String collectionName = 'Registered_Faces'; // Collection to store face data

  // Add face data to Firestore
  Future<void> addFaceData(String name, String embedding) async {
    try {
      await _firestore.collection(collectionName).add({
        'name': name,
        'embeddings': embedding,
        'timestamp': FieldValue.serverTimestamp(),
      });
      print("Face data added to Firestore");
    } catch (e) {
      print("Error adding face data: $e");
    }
  }

  // Get all face data from Firestore
  Future<List<Map<String, dynamic>>> getAllFaces() async {
    try {
      QuerySnapshot snapshot = await _firestore.collection(collectionName).get();
      List<Map<String, dynamic>> facesData = snapshot.docs
          .map((doc) => {
                'id': doc.id,
                'name': doc['name'],
                'embeddings': doc['embedding'],
                'timestamp': doc['timestamp'],
              })
          .toList();
      return facesData;
    } catch (e) {
      print("Error getting face data: $e");
      return [];
    }
  }

  // Get a specific face by name
  Future<Map<String, dynamic>?> getFaceByName(String name) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(collectionName)
          .where('name', isEqualTo: name)
          .get();
      if (snapshot.docs.isNotEmpty) {
        var doc = snapshot.docs.first;
        return {
          'id': doc.id,
          'name': doc['name'],
          'embeddings': doc['embedding'],
          'timestamp': doc['timestamp'],
        };
      }
      return null;
    } catch (e) {
      print("Error getting face by name: $e");
      return null;
    }
  }

  // Update face data in Firestore by name
  Future<void> updateFaceData(String name, String newEmbedding) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(collectionName)
          .where('name', isEqualTo: name)
          .get();

      if (snapshot.docs.isNotEmpty) {
        var doc = snapshot.docs.first;
        await _firestore.collection(collectionName).doc(doc.id).update({
          'embeddings': newEmbedding,
          'timestamp': FieldValue.serverTimestamp(),
        });
        print("Face data updated");
      } else {
        print("Face not found with the given name");
      }
    } catch (e) {
      print("Error updating face data: $e");
    }
  }

  // Delete face data from Firestore by name
  Future<void> deleteFaceData(String name) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(collectionName)
          .where('name', isEqualTo: name)
          .get();

      if (snapshot.docs.isNotEmpty) {
        var doc = snapshot.docs.first;
        await _firestore.collection(collectionName).doc(doc.id).delete();
        print("Face data deleted");
      } else {
        print("Face not found with the given name");
      }
    } catch (e) {
      print("Error deleting face data: $e");
    }
  }
}
