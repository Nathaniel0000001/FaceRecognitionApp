import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:facetendy/Face_Recognition/ML/Recognition.dart';
import 'package:facetendy/Face_Recognition/ML/Recognizer.dart';
import 'package:facetendy/LoginRegister/screens/welcome.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;

class RegistrationScreen extends StatefulWidget {
  static String id = 'reg_screen';
  const RegistrationScreen({Key? key}) : super(key: key);

  @override
  State<RegistrationScreen> createState() => _HomePageState();
}

class _HomePageState extends State<RegistrationScreen> {
  //TODO declare variables
  late ImagePicker imagePicker;
  File? _image;
  bool isLoading = false;

  //TODO declare detector
  late FaceDetector faceDetector;

  //TODO declare face recognizer
  late Recognizer recognizer;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    imagePicker = ImagePicker();

    //TODO initialize face detector
    final options = FaceDetectorOptions();
    faceDetector = FaceDetector(options: options);

    //TODO initialize face recognizer
    recognizer = Recognizer();
  }

  // Capture image using camera
  _imgFromCamera() async {
    setState(() {
      isLoading = true; // Show loading screen
    });

    XFile? pickedFile = await imagePicker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        isLoading = false; // Hide loading screen
        doFaceDetection();
      });
    } else {
      setState(() {
        isLoading = false; // Hide loading screen if no image is picked
      });
    }
  }

// Choose image using gallery
  _imgFromGallery() async {
    setState(() {
      isLoading = true; // Show loading screen
    });

    XFile? pickedFile =
        await imagePicker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        isLoading = false; // Hide loading screen
        doFaceDetection();
      });
    } else {
      setState(() {
        isLoading = false; // Hide loading screen if no image is picked
      });
    }
  }

  //TODO face detection code here
  List<Face> faces = [];
  doFaceDetection() async {
    //TODO remove rotation of camera images
    _image = await removeRotation(_image!);

    image = await _image?.readAsBytes();
    image = await decodeImageFromList(image);

    //TODO passing input to face detector and getting detected faces
    InputImage inputImage = InputImage.fromFile(_image!);
    faces = await faceDetector.processImage(inputImage);
    for (Face face in faces) {
      Rect faceRect = face.boundingBox;
      num left = faceRect.left < 0 ? 0 : faceRect.left;
      num top = faceRect.top < 0 ? 0 : faceRect.top;
      num right =
          faceRect.right > image.width ? image.width - 1 : faceRect.right;
      num bottom =
          faceRect.bottom > image.height ? image.height - 1 : faceRect.bottom;
      num width = right - left;
      num height = bottom - top;

      //TODO crop face
      final bytes = _image!
          .readAsBytesSync(); //await File(cropedFace!.path).readAsBytes();
      img.Image? faceImg = img.decodeImage(bytes!);
      img.Image faceImg2 = img.copyCrop(faceImg!,
          x: left.toInt(),
          y: top.toInt(),
          width: width.toInt(),
          height: height.toInt());

      Recognition recognition = recognizer.recognize(faceImg2, faceRect);
      showFaceRegistrationDialogue(
          Uint8List.fromList(img.encodeBmp(faceImg2)), recognition);
    }
    drawRectangleAroundFaces();
    setState(() {
      isLoading = false; // Hide loading screen
    });

    //TODO call the method to perform face recognition on detected faces
  }

  //TODO remove rotation of camera images
  removeRotation(File inputImage) async {
    final img.Image? capturedImage =
        img.decodeImage(await File(inputImage!.path).readAsBytes());
    final img.Image orientedImage = img.bakeOrientation(capturedImage!);
    return await File(_image!.path).writeAsBytes(img.encodeJpg(orientedImage));
  }

  //TODO perform Face Recognition

  //TODO Face Registration Dialogue

  void showFaceRegistrationDialogue(
      Uint8List croppedFace, Recognition recognition) {
    TextEditingController textEditingController =
        TextEditingController(text: "");

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (BuildContext context, setState) {
          return AlertDialog(
            title: const Text("Face Registration", textAlign: TextAlign.center),
            alignment: Alignment.center,
            content: SizedBox(
              height: 340,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  Image.memory(
                    croppedFace,
                    width: 200,
                    height: 200,
                  ),
                  SizedBox(
                    width: 200,
                    child: TextField(
                      controller: textEditingController,
                      decoration: const InputDecoration(
                        fillColor: Colors.white,
                        filled: true,
                        hintText: "Enter Name",
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // If isLoading is true, show the CircularProgressIndicator, else show the button
                  isLoading
                      ? CircularProgressIndicator()
                      : ElevatedButton(
                          onPressed: () async {
                            String name = textEditingController.text.trim();

                            // Check if the input is empty
                            if (name.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Name cannot be empty"),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            } else {
                              setState(() {
                                isLoading = true; // Start loading
                              });

                              // Simulate a registration process (you can replace this with your actual registration logic)
                              await Future.delayed(Duration(
                                  seconds: 2)); // Simulate network delay

                              // Proceed with the registration if name is not empty
                              recognizer.registerFaceInDB(
                                  name, recognition.embeddings, context);

                              setState(() {
                                isLoading = false; // Stop loading
                              });

                              textEditingController.text = "";
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Face Registered"),
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            minimumSize: const Size(200, 40),
                          ),
                          child: const Text("Register"),
                        )
                ],
              ),
            ),
            contentPadding: EdgeInsets.zero,
          );
        },
      ),
    );
  }

  //TODO draw rectangles
  var image;
  drawRectangleAroundFaces() async {
    image = await _image?.readAsBytes();
    image = await decodeImageFromList(image);
    print("${image.width}   ${image.height}");
    setState(() {
      image;
      faces;
    });
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return WillPopScope(
      onWillPop: () async {
        // Navigate to the Welcome Screen
        Navigator.pushReplacementNamed(context, WelcomeScreen.id);
        return false; // Prevent the default back action
      },
      child: Scaffold(
        backgroundColor: const Color.fromARGB(255, 61, 88, 112),
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                image != null
                    ? Container(
                        margin: const EdgeInsets.only(
                            top: 60, left: 30, right: 30, bottom: 0),
                        child: FittedBox(
                          child: SizedBox(
                            width: image.width.toDouble(),
                            height: image.width.toDouble(),
                            child: CustomPaint(
                              painter: FacePainter(
                                  facesList: faces, imageFile: image),
                            ),
                          ),
                        ),
                      )
                    : Container(
                        margin: const EdgeInsets.only(top: 100),
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 7, 247, 255),
                          borderRadius: BorderRadius.circular(300),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.6),
                              spreadRadius: 5,
                              blurRadius: 7,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Image.asset(
                          "images/logo.png",
                          width: screenWidth - 100,
                          height: screenWidth - 100,
                        ),
                      ),
                Container(
                  height: 50,
                ),
                Container(
                  margin: const EdgeInsets.only(bottom: 50),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Card(
                        color: Colors.blue,
                        shape: const RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.all(Radius.circular(200))),
                        child: InkWell(
                          onTap: () {
                            _imgFromGallery();
                          },
                          child: SizedBox(
                            width: screenWidth / 2 - 70,
                            height: screenWidth / 2 - 70,
                            child: Icon(Icons.image,
                                color: const Color.fromARGB(255, 0, 0, 0),
                                size: screenWidth / 7),
                          ),
                        ),
                      ),
                      Card(
                        color: Colors.blue,
                        shape: const RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.all(Radius.circular(200))),
                        child: InkWell(
                          onTap: () {
                            _imgFromCamera();
                          },
                          child: SizedBox(
                            width: screenWidth / 2 - 70,
                            height: screenWidth / 2 - 70,
                            child: Icon(Icons.camera,
                                color: const Color.fromARGB(255, 0, 0, 0),
                                size: screenWidth / 7),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
            // Loading overlay
            if (isLoading)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withOpacity(0.5),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class FacePainter extends CustomPainter {
  List<Face> facesList;
  dynamic imageFile;
  FacePainter({required this.facesList, @required this.imageFile});

  @override
  void paint(Canvas canvas, Size size) {
    if (imageFile != null) {
      canvas.drawImage(imageFile, Offset.zero, Paint());
    }

    Paint p = Paint();
    p.color = Colors.red;
    p.style = PaintingStyle.stroke;
    p.strokeWidth = 3;

    for (Face face in facesList) {
      canvas.drawRect(face.boundingBox, p);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return true;
  }
}
