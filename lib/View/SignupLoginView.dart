import 'package:chat_app/View/HomePageView.dart';
import 'package:chat_app/Controller/SignupLoginController.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Signuploginview extends StatelessWidget {
  Signuploginview({super.key});
  final SignupLoginController controller = Get.put(SignupLoginController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Obx(() => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 60),
              Center(
                child: Text(
                  controller.isLogin.value
                      ? "Welcome Back 👋"
                      : "Create Account 📝",
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueAccent,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: Text(
                  controller.isLogin.value
                      ? "Sign in to continue"
                      : "Register to get started",
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ),
              const SizedBox(height: 40),

              Visibility(
                visible: !controller.isLogin.value,
                child: Column(
                  children: [
                    TextField(
                      controller: controller.nameCtrl,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.person),
                        hintText: "Name",
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),

              // Email
              TextField(
                controller: controller.emailCtrl,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.email),
                  hintText: "Email",
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Password
              TextField(
                controller: controller.passwordCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.lock),
                  hintText: "Password",
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 30),

              /// Login/Signup Button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blueAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: controller.isLoading.value
                    ? null
                    : () async {
                  final name = controller.nameCtrl.text.trim();
                  final email = controller.emailCtrl.text.trim();
                  final password =
                  controller.passwordCtrl.text.trim();

                  if (email.isEmpty || password.isEmpty) {
                    Get.snackbar(
                      "Error",
                      "Please enter Email and Password.",
                      backgroundColor: Colors.red,
                      colorText: Colors.white,
                      snackPosition: SnackPosition.BOTTOM,
                    );
                    return;
                  }

                  controller.isLoading.value = true;
                  final success = await controller.signupLogin(
                    email,
                    password,
                    name,
                  );

                  if (success) {
                    Get.snackbar("Success", "Successfully logged in",backgroundColor: Colors.green,colorText: Colors.white);
                    final user = FirebaseAuth.instance.currentUser;
                    if (user != null) {
                      final userDoc = await FirebaseFirestore
                          .instance
                          .collection('users')
                          .doc(user.uid)
                          .get();

                      final userData = userDoc.exists
                          ? userDoc.data()!
                          : {
                        'name': name,
                        'email': user.email ?? '',
                      };

                      Get.off(() => Homepageview(currentUser: {
                        'uid': user.uid,
                        'name': userData['name'] ?? '',
                        'email': userData['email'] ?? '',
                      }));
                    }
                  }
                },
                child: controller.isLoading.value
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                  controller.isLogin.value ? "Login" : "Sign Up",
                  style: const TextStyle(
                      fontSize: 16, color: Colors.white),
                ),
              ),
              const SizedBox(height: 16),

              // Toggle Login/Signup
              TextButton(
                onPressed: () {
                  controller.isLogin.toggle();
                },
                child: Text(
                  controller.isLogin.value
                      ? "Don't have an account? Sign up"
                      : "Already have an account? Login",
                  style: const TextStyle(color: Colors.blueAccent),
                ),
              )
            ],
          ),
        ),
      )),
    );
  }
}
