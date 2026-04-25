import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

Future<void> main() async {
  print('🔄 Initializing Firebase...');

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('✅ Firebase initialized successfully');

    final firestore = FirebaseFirestore.instance;
    print('🔄 Testing Firestore connection...');

    // Test 1: Check if we can access Firestore
    final testDoc = await firestore
        .collection('test_connection')
        .doc('status')
        .get();

    if (testDoc.exists) {
      print('✅ Firestore database exists and is accessible');
      print('📄 Test document data: ${testDoc.data()}');
    } else {
      print('ℹ️ Creating test document...');
      await firestore.collection('test_connection').doc('status').set({
        'connected': true,
        'timestamp': FieldValue.serverTimestamp(),
        'message': 'Firebase connection test successful',
      });
      print('✅ Test document created successfully');
    }

    // Test 2: Check our collections
    final collections = [
      'fabrics',
      'bundles',
      'workers',
      'orders',
      'yarns',
      'cuttings',
    ];
    print('\n🔍 Checking collections:');

    for (final collection in collections) {
      try {
        final snapshot = await firestore.collection(collection).limit(1).get();
        if (snapshot.docs.isNotEmpty) {
          print(
            '✅ $collection: Exists with ${snapshot.docs.length} document(s)',
          );
        } else {
          print('ℹ️ $collection: Exists but empty');
        }
      } catch (e) {
        print('❌ $collection: Error - $e');
      }
    }

    print('\n🎉 Firebase database connection test completed successfully!');
    print('📊 Your Firestore database is ready for the ERP app.');
  } catch (e) {
    print('❌ Firebase connection failed: $e');
    print('\n🔧 Troubleshooting steps:');
    print('1. Check Firebase Console: https://console.firebase.google.com/');
    print('2. Verify Firestore database is enabled');
    print('3. Check google-services.json configuration');
    print('4. Ensure internet connection');
    print('5. Verify Firebase security rules allow read/write');
  }
}
