
import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class ProfileService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Replace these with your Cloudinary details.
  static const String cloudName = 'dya2nw85';
  static const String uploadPreset = 'basika_profile';

  Future<String?> uploadProfilePhoto() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please login first.');
    }

    // Select image from gallery.
    final picker = ImagePicker();

    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1000,
    );

    if (image == null) return null;

    // Check image size (maximum 5 MB).
    final file = File(image.path);
    final fileSize = await file.length();

    if (fileSize > 5 * 1024 * 1024) {
      throw Exception('Image size must be less than 5 MB.');
    }

    // Cloudinary upload URL.
    final url = Uri.parse(
      'https://api.cloudinary.com/v1_1/'
          '$cloudName/image/upload',
    );

    // Create multipart request.
    final request = http.MultipartRequest('POST', url);

    request.fields['upload_preset'] = uploadPreset;

    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        image.path,
      ),
    );

    // Upload image.
    final response = await request.send();

    final responseBody = await response.stream.bytesToString();

    final result = jsonDecode(responseBody);

    if (response.statusCode != 200 &&
        response.statusCode != 201) {
      throw Exception(
        result['error']?['message'] ?? 'Image upload failed.',
      );
    }

    final String downloadUrl = result['secure_url'];

    // Save image URL in Firestore.
    await _firestore.collection('users').doc(user.uid).set({
      'photoUrl': downloadUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // Update Firebase Auth profile photo too.
    await user.updatePhotoURL(downloadUrl);

    return downloadUrl;
  }
}
