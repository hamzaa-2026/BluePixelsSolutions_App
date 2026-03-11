import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => const FirebaseOptions(
        apiKey: 'DUMMY',
        appId: 'DUMMY',
        messagingSenderId: 'DUMMY',
        projectId: 'dummy-project',
      );
}
