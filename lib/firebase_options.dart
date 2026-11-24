import 'package:firebase_core/firebase_core.dart';
// Replace using flutterfire configure. Offline preview works without Firebase.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => throw UnsupportedError('Run flutterfire configure');
}
