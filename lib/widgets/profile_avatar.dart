import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import '../providers/profile_provider.dart';

class ProfileAvatar extends ConsumerWidget {
  final String? name;
  final double size;
  final Color? backgroundColor;
  final Color? textColor;
  final double fontSize;

  const ProfileAvatar({
    super.key,
    this.name,
    this.size = 40,
    this.backgroundColor,
    this.textColor,
    this.fontSize = 16,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileProvider);
    final theme = Theme.of(context);

    // Use profile name if available, otherwise use provided name
    final displayName = profileState.userName ?? name ?? 'User';
    final profileImagePath = profileState.profileImagePath;

    return CircleAvatar(
      radius: size / 2,
      backgroundColor: backgroundColor ?? theme.primaryColor.withOpacity(0.1),
      backgroundImage:
          profileImagePath != null && File(profileImagePath).existsSync()
          ? FileImage(File(profileImagePath))
          : null,
      child: profileImagePath == null || !File(profileImagePath).existsSync()
          ? Text(
              displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                color: textColor ?? theme.primaryColor,
              ),
            )
          : null,
    );
  }
}
