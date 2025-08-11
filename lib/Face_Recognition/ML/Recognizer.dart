import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';
import 'Recognition.dart';

class Recognizer {
  late Interpreter interpreter;
  late InterpreterOptions _interpreterOptions;
  static const int WIDTH = 112;
  static const int HEIGHT = 112;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  Map<String, Recognition> registered = Map();

  @override
  String get modelName => 'assets/mobile_face_net.tflite';

  Recognizer({int? numThreads}) {
    _interpreterOptions = InterpreterOptions();

    if (numThreads != null) {
      _interpreterOptions.threads = numThreads;
    }
    loadModel();
    initDB();
  }

  initDB() async {
    loadRegisteredFaces();
  }

  // Load registered faces from Firestore
  void loadRegisteredFaces() async {
    try {
      final snapshot = await firestore.collection('Registered_Faces').get();
      for (var doc in snapshot.docs) {
        String name = doc['name'];
        List<double> embd = List<double>.from(doc['embeddings']);
        Recognition recognition = Recognition(name, Rect.zero, embd, 0);
        registered.putIfAbsent(name, () => recognition);
      }
    } catch (e) {
      print('Error loading registered faces: $e');
    }
  }

  void registerFaceInDB(
      String name, List<double> embedding, BuildContext context) async {
    try {
      // Check if the face already exists in the database
      var existingDoc =
          await firestore.collection('Registered_Faces').doc(name).get();

      String message =
          'Face registered/updated: $name'; // Default success message
      String title = 'Success'; // Default title

      // Check if face already exists and update message accordingly
      if (existingDoc.exists) {
        message = 'This face already exists and will be overridden: $name';
        title = 'Face Exists';
      }

      // Use the 'name' as the document ID to ensure unique registration
      await firestore.collection('Registered_Faces').doc(name).set({
        'name': name,
        'embeddings': embedding,
        'timestamp': FieldValue.serverTimestamp(),
      });

      // Show the combined message dialog
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('OK'),
              ),
            ],
          );
        },
      );
    } catch (e) {
      // Show error message if there's an issue
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Error'),
            content: Text('Error registering/updating face: $e'),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('OK'),
              ),
            ],
          );
        },
      );
    }
  }

  Future<void> loadModel() async {
    try {
      interpreter = await Interpreter.fromAsset(modelName);
    } catch (e) {
      print('Unable to create interpreter, Caught Exception: ${e.toString()}');
    }
  }

  List<dynamic> imageToArray(img.Image inputImage) {
    img.Image resizedImage =
        img.copyResize(inputImage!, width: WIDTH, height: HEIGHT);
    List<double> flattenedList = resizedImage.data!
        .expand((channel) => [channel.r, channel.g, channel.b])
        .map((value) => value.toDouble())
        .toList();
    Float32List float32Array = Float32List.fromList(flattenedList);
    int channels = 3;
    int height = HEIGHT;
    int width = WIDTH;
    Float32List reshapedArray = Float32List(1 * height * width * channels);
    for (int c = 0; c < channels; c++) {
      for (int h = 0; h < height; h++) {
        for (int w = 0; w < width; w++) {
          int index = c * height * width + h * width + w;
          reshapedArray[index] =
              (float32Array[c * height * width + h * width + w] - 127.5) /
                  127.5;
        }
      }
    }
    return reshapedArray.reshape([1, 112, 112, 3]);
  }

  Recognition recognize(img.Image image, Rect location) {
    //TODO crop face from image resize it and convert it to float array
    var input = imageToArray(image);
    print(input.shape.toString());

    //TODO output array
    List output = List.filled(1 * 192, 0).reshape([1, 192]);

    //TODO performs inference
    final runs = DateTime.now().millisecondsSinceEpoch;
    interpreter.run(input, output);
    final run = DateTime.now().millisecondsSinceEpoch - runs;
    print('Time to run inference: $run ms$output');

    //TODO convert dynamic list to double list
    List<double> outputArray = output.first.cast<double>();

    //TODO looks for the nearest embeeding in the database and returns the pair
    Pair pair = findNearest(outputArray);
    print("distance= ${pair.distance}");

    return Recognition(pair.name, location, outputArray, pair.distance);
  }

  //TODO  looks for the nearest embeeding in the database and returns the pair which contain information of registered face with which face is most similar
  findNearest(List<double> emb) {
    Pair pair = Pair("Unknown", -5);
    double threshold =
        0.9; // Set a threshold value for "unknown" (experiment with different values)

    for (MapEntry<String, Recognition> item in registered.entries) {
      final String name = item.key;
      List<double> knownEmb = item.value.embeddings;
      double distance = 0;
      for (int i = 0; i < emb.length; i++) {
        double diff = emb[i] - knownEmb[i];
        distance += diff * diff;
      }
      distance = sqrt(distance);

      // If the distance is smaller than the threshold, consider it a valid recognition
      if (distance < pair.distance || pair.distance == -5) {
        pair.distance = distance;
        pair.name = name;
      }
    }

    // If the distance exceeds the threshold, classify it as "Unknown"
    if (pair.distance > threshold) {
      pair.name = "Unknown";
    }

    return pair;
  }
}

class Pair {
  String name;
  double distance;
  Pair(this.name, this.distance);
}
