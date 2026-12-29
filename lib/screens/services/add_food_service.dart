import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class AddFoodService {

  static Future<void> pickAndUploadFood({
    required String title,
    required String price,
    required String category,
  }) async {

    final ImagePicker picker = ImagePicker();
    final XFile? file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    if (file == null) return;

    File imageFile = File(file.path);

    // unique file name
    String fileName = DateTime.now().millisecondsSinceEpoch.toString();

    final ref = FirebaseStorage.instance
        .ref()
        .child('foods')
        .child('$fileName.jpg');

    await ref.putFile(imageFile);

    final imageUrl = await ref.getDownloadURL();

    await FirebaseFirestore.instance.collection('foods').add({
      'title': title,
      'price': price,
      'category': category,
      'image': imageUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}