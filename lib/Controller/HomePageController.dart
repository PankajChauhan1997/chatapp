import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../View/SignupLoginView.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
class HomePageController extends GetxController {

  HomePageController({required this.currentUserId, required this.receiverId});

  final String currentUserId;
  final String receiverId;
  final TextEditingController messageController = TextEditingController();
  var typing = false.obs;


  late String chatRoomId;

  @override
  void onInit() {
    super.onInit();
    chatRoomId = getChatRoomId(currentUserId, receiverId);
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    Get.offAll(() => Signuploginview()); // Clear navigation stack
  }

  String getChatRoomId(String user1, String user2) {
    return user1.hashCode <= user2.hashCode
        ? '$user1\_$user2'
        : '$user2\_$user1';
  }

  Stream<QuerySnapshot> getMessages() {
    return FirebaseFirestore.instance
        .collection('chatRooms')
        .doc(chatRoomId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  void sendMessage(String text) {
    if (text.trim().isEmpty) return;
    FirebaseFirestore.instance
        .collection('chatRooms')
        .doc(chatRoomId)
        .collection('messages')
        .add({
      'senderId': currentUserId,
      'receiverId': receiverId,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
    });
    messageController.clear();
    typing.value = false;
  }

  void setTyping(bool value) {
    typing.value = value;
  }

  void markMessagesAsRead() async {
    final unreadMessages = await FirebaseFirestore.instance
        .collection('chatRooms')
        .doc(chatRoomId)
        .collection('messages')
        .where('receiverId', isEqualTo: currentUserId)
        .where('isRead', isEqualTo: false)
        .get();

    for (var doc in unreadMessages.docs) {
      doc.reference.update({'isRead': true});
    }
  }
}
