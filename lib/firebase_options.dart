import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => web;

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: "AIzaSyAq-qDdpT6nEcrXQzTp1ewVRVKJWX3tEsU",
    authDomain: "babyshophub-e7c32.firebaseapp.com",
    projectId: "babyshophub-e7c32",
    storageBucket:
        "babyshophub-e7c32.appspot.com", // corrected from firebasestorage.app
    messagingSenderId: "623800528674",
    appId: "1:623800528674:web:af519b13db8de66524ff7b",
    measurementId: "G-M5YD96V9H0",
  );
}
