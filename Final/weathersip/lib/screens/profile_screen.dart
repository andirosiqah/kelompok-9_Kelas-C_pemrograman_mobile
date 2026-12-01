import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../theme/app_theme.dart';
import 'reminder_settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final UserService _userService = UserService();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Profile data from Firestore
  final Map<String, String> _profileData = {
    'Name': '',
    'Username': '',
    'Age': '',
    'Gender': '',
    'Weight': '',
  };

  // Track visible information
  final Set<String> _visibleFields = {};

  bool _isLoadingProfile = true;

  // Get current user ID
  String? get _uid => _auth.currentUser?.uid;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  // ==========================================
  // LOAD PROFILE FROM FIRESTORE
  // ==========================================

  Future<void> _loadProfile() async {
    final uid = _uid;

    if (uid == null) {
      if (mounted) {
        setState(() {
          _isLoadingProfile = false;
        });
      }
      return;
    }

    try {
      final UserModel? profile =
          await _userService.getUserProfile(uid);

      if (!mounted) return;

      if (profile != null) {
        setState(() {
          _profileData['Name'] = profile.name;
          _profileData['Username'] = profile.username;

          _profileData['Age'] = profile.age == 0
              ? ''
              : profile.age.toString();

          _profileData['Gender'] = profile.gender;

          _profileData['Weight'] = profile.weight == 0
              ? ''
              : profile.weight.toString();
        });
      } else {
        // Use account name if profile has not been created
        final user = _auth.currentUser;

        setState(() {
          _profileData['Name'] = user?.displayName ?? '';
          _profileData['Username'] =
              user?.email?.split('@').first ?? '';
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load profile: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingProfile = false;
        });
      }
    }
  }

  // ==========================================
  // UPDATE PROFILE TO FIRESTORE
  // ==========================================

  Future<void> _saveProfile({
  required String field,
  required String value,
}) async {
  final uid = _uid;

  if (uid == null) return;

  // Username harus melalui proses khusus agar registry
  // dan public profile ikut diperbarui.
  if (field == 'Username') {
    await _userService.updateUsername(
      uid: uid,
      newUsername: value,
    );

    if (!mounted) return;

    setState(() {
      _profileData['Username'] = value.trim();
    });

    return;
  }

  final fieldKey = {
    'Name': 'name',
    'Age': 'age',
    'Gender': 'gender',
    'Weight': 'weight',
  }[field];

  if (fieldKey == null) return;

  dynamic dataValue = value;

  if (field == 'Age') {
    dataValue = int.tryParse(value);

    if (dataValue == null || dataValue < 1 || dataValue > 100) {
      throw Exception('Age must be between 1 and 100.');
    }
  }

  if (field == 'Weight') {
    dataValue = double.tryParse(value);

    if (dataValue == null ||
        dataValue <= 0 ||
        dataValue > 300) {
      throw Exception('Please enter a valid weight.');
    }
  }

  await _userService.updateProfile(
    uid: uid,
    data: {
      fieldKey: dataValue,
    },
  );

  if (!mounted) return;

  setState(() {
    _profileData[field] = value;
  });
}

  // ==========================================
  // TOGGLE INFORMATION VISIBILITY
  // ==========================================

  void _toggleVisibility(String field) {
    setState(() {
      if (_visibleFields.contains(field)) {
        _visibleFields.remove(field);
      } else {
        _visibleFields.add(field);
      }
    });
  }

  // ==========================================
  // EDIT PROFILE
  // ==========================================

  Future<void> _editProfile(String field) async {
    String? result;

    if (field == 'Gender') {
      result = await showModalBottomSheet<String>(
        context: context,
        builder: (sheetContext) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Select Gender',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    leading: const Icon(Icons.male),
                    title: const Text('Male'),
                    trailing: _profileData['Gender'] == 'Male'
                        ? const Icon(
                            Icons.check,
                            color: AppColors.primary,
                          )
                        : null,
                    onTap: () {
                      Navigator.pop(sheetContext, 'Male');
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.female),
                    title: const Text('Female'),
                    trailing: _profileData['Gender'] == 'Female'
                        ? const Icon(
                            Icons.check,
                            color: AppColors.primary,
                          )
                        : null,
                    onTap: () {
                      Navigator.pop(sheetContext, 'Female');
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    } else if (field == 'Age' || field == 'Weight') {
      final int currentValue =
          int.tryParse(_profileData[field] ?? '') ??
              (field == 'Age' ? 21 : 60);

      final int minimum = field == 'Age' ? 1 : 20;
      final int maximum = field == 'Age' ? 100 : 200;

      int selectedValue = currentValue.clamp(minimum, maximum);

      result = await showModalBottomSheet<String>(
        context: context,
        builder: (sheetContext) {
          return StatefulBuilder(
            builder: (context, setSheetState) {
              return SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        field == 'Age'
                            ? 'Select Age'
                            : 'Select Weight',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 180,
                        child: ListWheelScrollView.useDelegate(
                          controller: FixedExtentScrollController(
                            initialItem: selectedValue - minimum,
                          ),
                          itemExtent: 45,
                          physics: const FixedExtentScrollPhysics(),
                          onSelectedItemChanged: (index) {
                            setSheetState(() {
                              selectedValue = minimum + index;
                            });
                          },
                          childDelegate: ListWheelChildBuilderDelegate(
                            childCount: maximum - minimum + 1,
                            builder: (context, index) {
                              final value = minimum + index;
                              final isSelected = value == selectedValue;

                              return Center(
                                child: Text(
                                  field == 'Weight'
                                      ? '$value kg'
                                      : '$value',
                                  style: TextStyle(
                                    fontSize: isSelected ? 24 : 18,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.grey,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(
                              sheetContext,
                              selectedValue.toString(),
                            );
                          },
                          child: const Text('Save'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );
    } else {
      final controller = TextEditingController(
        text: _profileData[field],
      );

      result = await showDialog<String>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text('Edit $field'),
            content: TextField(
              controller: controller,
              autofocus: true,
              textCapitalization: field == 'Username'
                  ? TextCapitalization.none
                  : TextCapitalization.words,
              autocorrect: field != 'Username',
              enableSuggestions: field != 'Username',
              decoration: InputDecoration(
                labelText: field,
                prefixText: field == 'Username' ? '@' : null,
                hintText: field == 'Username'
                    ? 'Enter new username'
                    : 'Enter $field',
                border: const OutlineInputBorder(),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  final value = controller.text.trim();

                  if (value.isNotEmpty) {
                    Navigator.pop(dialogContext, value);
                  }
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      );

      controller.dispose();
    }

    if (result == null || !mounted) return;

    // Validasi username sebelum dikirim ke Firestore.
    if (field == 'Username') {
      final usernameRegex = RegExp(r'^[a-zA-Z0-9_]{3,20}$');

      if (!usernameRegex.hasMatch(result)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Username harus 3–20 karakter dan hanya boleh '
              'berisi huruf, angka, atau underscore.',
            ),
          ),
        );
        return;
      }
    }

    try {
      await _saveProfile(
        field: field,
        value: result,
      );

      if (!mounted) return;

      setState(() {
        _visibleFields.add(field);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
        ),
      );
    } on UsernameAlreadyTakenException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update profile: $e'),
        ),
      );
    }
  }

  // ==========================================
  // BUILD UI
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Profile',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Loading indicator
            if (_isLoadingProfile)
              const LinearProgressIndicator(),

            const SizedBox(height: 10),

            // Profile Header
            
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: 26,
              ),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                colors: [
                AppColors.primary,
                AppColors.accentBlue,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.7),
                    width: 2,
                  ),
                ),
                child: const CircleAvatar(
                  radius: 43,
                  backgroundColor: Colors.white,
                child: Icon(
                  Icons.person_rounded,
                  size: 48,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _profileData['Name'] ?? 'User',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              '@${_profileData['Username'] ?? ''}',
              style: TextStyle(
                fontSize: 13,
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(20),
              ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.water_drop_rounded,
                  color: Colors.white,
                  size: 15,
                ),
                SizedBox(width: 6),
                  Text(
                    'My WeatherSip Account',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),


            const SizedBox(height: 30),

            // Personal Information
            const Text(
              'Personal Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.darkText,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Tap an item to view its information.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.grey,
              ),
            ),

            const SizedBox(height: 14),

            _buildProfileItem(
              icon: Icons.person_outline,
              field: 'Name',
            ),

            _buildProfileItem(
              icon: Icons.alternate_email,
              field: 'Username',
            ),

            _buildProfileItem(
              icon: Icons.calendar_today_outlined,
              field: 'Age',
            ),

            _buildProfileItem(
              icon: Icons.wc_outlined,
              field: 'Gender',
            ),

            _buildProfileItem(
              icon: Icons.monitor_weight_outlined,
              field: 'Weight',
            ),

            const SizedBox(height: 24),

            // Preferences
            const Text(
              'Preferences',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.darkText,
              ),
            ),

            const SizedBox(height: 14),

            _buildMenuItem(
              icon: Icons.notifications_outlined,
              title: 'Water Reminders',
              subtitle: 'Manage your drinking reminders',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ReminderSettingsScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 24),

            // Logout
            _buildMenuItem(
              icon: Icons.logout_rounded,
              title: 'Log Out',
              subtitle: 'Sign out from your account',
              iconColor: Colors.red,
              titleColor: Colors.red,
              onTap: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) {
                    return AlertDialog(
                      title: const Text('Log Out'),
                      content: const Text(
                        'Are you sure you want to log out?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(
                              dialogContext,
                              false,
                            );
                          },
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(
                              dialogContext,
                              true,
                            );
                          },
                          child: const Text(
                            'Log Out',
                            style: TextStyle(
                              color: Colors.red,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                );

                if (confirm != true || !context.mounted) {
                  return;
                }

                try {
                  await AuthService().logout();
                } catch (e) {
                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Failed to log out. Please try again.',
                      ),
                    ),
                  );
                }
              },
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  
Widget _buildProfileItem({
  required IconData icon,
  required String field,
}) {
  final bool isVisible = _visibleFields.contains(field);

  String displayValue = _profileData[field] ?? '';

  if (isVisible) {
    if (displayValue.isEmpty) {
      displayValue = 'Not set';
    } else if (field == 'Username') {
      displayValue = '@$displayValue';
    } else if (field == 'Age') {
      displayValue = '$displayValue years old';
    } else if (field == 'Weight') {
      displayValue = '$displayValue kg';
    }
  } else {
    displayValue = '••••••••';
  }

  return Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.symmetric(
      horizontal: 14,
      vertical: 14,
    ),
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: AppColors.primary.withValues(alpha: 0.07),
      ),
      boxShadow: [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.035),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.secondary,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            icon,
            color: AppColors.primary,
            size: 21,
          ),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: InkWell(
            onTap: () => _toggleVisibility(field),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  field,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.grey,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  displayValue,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkText,
                  ),
                ),
              ],
            ),
          ),
        ),
        IconButton(
          tooltip: isVisible ? 'Hide information' : 'Show information',
          onPressed: () => _toggleVisibility(field),
          icon: Icon(
            isVisible
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: AppColors.grey,
            size: 19,
          ),
        ),
        IconButton(
          tooltip: 'Edit $field',
          onPressed: _isLoadingProfile
          ? null
          : () => _editProfile(field),
          icon: const Icon(
            Icons.edit_outlined,
            color: AppColors.primary,
            size: 19,
          ),
        ),
      ],
    ),
  );
}


  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? iconColor,
    Color? titleColor,
  }) {
    return Material(
      color: AppColors.grey.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                icon,
                color: iconColor ?? AppColors.primary,
                size: 24,
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: titleColor ?? AppColors.darkText,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
