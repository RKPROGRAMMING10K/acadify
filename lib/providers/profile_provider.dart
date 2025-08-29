import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';

// Profile state class
class ProfileState {
  final String? profileImagePath;
  final String? userName;

  ProfileState({this.profileImagePath, this.userName});

  ProfileState copyWith({String? profileImagePath, String? userName}) {
    return ProfileState(
      profileImagePath: profileImagePath ?? this.profileImagePath,
      userName: userName ?? this.userName,
    );
  }
}

// Profile notifier
class ProfileNotifier extends StateNotifier<ProfileState> {
  ProfileNotifier() : super(ProfileState()) {
    _loadProfileData();
  }

  static const String _profileImageKey = 'profile_image_path';
  static const String _userNameKey = 'user_name';

  // Load profile data from shared preferences
  Future<void> _loadProfileData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final imagePath = prefs.getString(_profileImageKey);
      final userName = prefs.getString(_userNameKey);

      // Check if image file still exists
      String? validImagePath;
      if (imagePath != null && File(imagePath).existsSync()) {
        validImagePath = imagePath;
      }

      state = ProfileState(
        profileImagePath: validImagePath,
        userName: userName,
      );
    } catch (e) {
      // Handle error gracefully
      state = ProfileState();
    }
  }

  // Update profile image
  Future<void> updateProfileImage(String? imagePath) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (imagePath != null) {
        await prefs.setString(_profileImageKey, imagePath);
      } else {
        await prefs.remove(_profileImageKey);
      }

      state = state.copyWith(profileImagePath: imagePath);
    } catch (e) {
      // Handle error
    }
  }

  // Update user name
  Future<void> updateUserName(String? userName) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (userName != null) {
        await prefs.setString(_userNameKey, userName);
      } else {
        await prefs.remove(_userNameKey);
      }

      state = state.copyWith(userName: userName);
    } catch (e) {
      // Handle error
    }
  }

  // Clear all profile data
  Future<void> clearProfileData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_profileImageKey);
      await prefs.remove(_userNameKey);
      state = ProfileState();
    } catch (e) {
      // Handle error
    }
  }
}

// Provider
final profileProvider = StateNotifierProvider<ProfileNotifier, ProfileState>(
  (ref) => ProfileNotifier(),
);
