import 'package:chat_mini_curso/screens/chats_page.dart';
import 'package:chat_mini_curso/screens/login_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  late FirebaseOptions options;
  if (kIsWeb) {
    options = const FirebaseOptions(
      apiKey: "AIzaSyDKPWzc3e6fU2RP-PJhAmm0Aa052fkekyU",
      authDomain: "etib-mini-curso.firebaseapp.com",
      projectId: "etib-mini-curso",
      storageBucket: "etib-mini-curso.firebasestorage.app",
      messagingSenderId: "115099303979",
      appId: "1:115099303979:web:1b80696a328f31fc6f6a6e",
    );
  } else {
    options = const FirebaseOptions(
      apiKey: 'AIzaSyDFSPodbNlyCdxEcaDHzG9EK3CbfUss7W8',
      appId: '1:115099303979:android:5353d7ee91f539b86f6a6e',
      messagingSenderId: '115099303979',
      projectId: 'etib-mini-curso',
      storageBucket: "etib-mini-curso.firebasestorage.app",
    );
  }
  await Firebase.initializeApp(options: options);
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: StreamBuilder(
        stream: FirebaseAuth.instance.userChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasData && snapshot.data != null) {
            return ChatsPage();
          }

          return LoginPage();
        },
      ),
    );
  }
}