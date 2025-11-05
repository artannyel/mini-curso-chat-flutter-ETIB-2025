import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class RegisterController {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final _firebaseAuth = FirebaseAuth.instance;
  final _collection = FirebaseFirestore.instance.collection('users');

  Future<bool> register() async {
    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: emailController.text,
        password: passwordController.text,
      );
      await _collection.doc(userCredential.user!.uid).set({
        'name': nameController.text,
        'email': emailController.text,
      });
      return true;
    } catch (e) {
      debugPrint(e.toString());
      return false;
    }
  }
}