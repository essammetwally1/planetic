import 'dart:io';
import 'package:planetic/core/services/firebase/firebase_service.dart';

class ProfileRepository {
  const ProfileRepository();

  Future<void> updateName(String uid, String name) {
    return FirebaseService.updateUserName(uid: uid, name: name);
  }

  Future<String?> uploadAvatar(String uid, File file) {
    return FirebaseService.uploadAndSaveUserAvatar(uid: uid, file: file);
  }

  Future<void> deleteAvatar(String uid) {
    return FirebaseService.deleteUserAvatar(uid: uid);
  }

  Future<void> resetPassword(String oldPwd, String newPwd) {
    return FirebaseService.resetPassword(
      oldPassword: oldPwd,
      newPassword: newPwd,
    );
  }
}
