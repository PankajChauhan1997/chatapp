
import 'package:chat_app/View/SignupLoginView.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'ChatDetailsPageView.dart';

class Homepageview extends StatelessWidget {
  final Map<String, String> currentUser;

  Homepageview({super.key, required this.currentUser});

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Hello, ${currentUser['name'] ?? 'Pankaj'}"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Get.off(Signuploginview());
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
    stream: _firestore.collection('users').snapshots(),
    builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
    return const Center(child: CircularProgressIndicator());
    }

    if (snapshot.hasError) {
    print("Firestore stream error: ${snapshot.error}");
    return const Center(child: Text("Something went wrong"));
    }

    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
    return const Center(child: Text("No users found"));
    }

    final userDocs = snapshot.data!.docs;

    // DEBUG LOG: Show current user ID
    print("CurrentUser UID: ${currentUser['uid']}");

    // Defensive: Filter out docs without valid data
    final otherUsers = userDocs.where((doc) {
    final data = doc.data();
    final isCurrent = doc.id == currentUser['uid'];
    final hasName = (data as Map<String, dynamic>).containsKey('name');
    final hasEmail = data.containsKey('email');
    return !isCurrent && hasName && hasEmail;
    }).toList();

    return ListView.builder(
    padding: const EdgeInsets.all(10),
    itemCount: otherUsers.length,
    itemBuilder: (context, index) {
    try {
    final data = otherUsers[index].data() as Map<String, dynamic>;
    final uid = otherUsers[index].id;

    return ListTile(
    leading: const CircleAvatar(child: Icon(Icons.person)),
    title: Text(data['name'] ?? 'Pankaj'),
    subtitle: Text(data['email'] ?? 'Email'),
    trailing: const Icon(Icons.message),
    onTap: () {
    Get.to(() => ChatDetailView(), arguments: {
    "uid": uid,
    "name": data['name'],
    "email": data['email'],
    "currentUser": currentUser,
    });
    },
    );
    } catch (e) {
    print("Error rendering user at index $index: $e");
    return const SizedBox();
    }
    },
    );
    },
    ),
    );
  }
}

