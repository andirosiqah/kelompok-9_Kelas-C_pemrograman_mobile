import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/water_intake.dart';
import '../services/friends_service.dart';
import '../theme/app_theme.dart';

class FriendDetailScreen extends StatefulWidget {
  final String friendUid;

  const FriendDetailScreen({
    super.key,
    required this.friendUid,
  });

  @override
  State<FriendDetailScreen> createState() =>
      _FriendDetailScreenState();
}

class _FriendDetailScreenState
    extends State<FriendDetailScreen> {
  final FriendsService _service = FriendsService();

  bool _isUnfriending = false;

  String _formatTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _confirmUnfriend() async {
    if (_isUnfriending) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Unfriend'),
        content: const Text(
          'Are you sure you want to remove this friend?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text(
              'Unfriend',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isUnfriending = true);

    try {
      await _service.unfollowUser(widget.friendUid);

      if (!mounted) return;

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      setState(() => _isUnfriending = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Friend Details',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          PopupMenuButton<String>(
            enabled: !_isUnfriending,
            onSelected: (value) {
              if (value == 'unfriend') {
                _confirmUnfriend();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'unfriend',
                child: Text(
                  'Unfriend',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        ],
      ),
      body: StreamBuilder<
          DocumentSnapshot<Map<String, dynamic>>>(
        stream: _service.getFriendProfile(widget.friendUid),
        builder: (context, profileSnapshot) {
          if (profileSnapshot.hasError) {
            return const Center(
              child: Text('Failed to load friend profile.'),
            );
          }

          if (!profileSnapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final profile = profileSnapshot.data!.data();

          if (profile == null) {
            return const Center(
              child: Text('Friend profile not found.'),
            );
          }

          final name = profile['name'] ?? '';
          final username = profile['username'] ?? '';

          final goal =
              (profile['dailyGoalMl'] as num?)?.toInt() ??
                  2000;

          return StreamBuilder<
              List<QueryDocumentSnapshot<Map<String, dynamic>>>>(
            stream: _service.getFriendWaterLogs(
              widget.friendUid,
            ),
            builder: (context, logsSnapshot) {
              if (logsSnapshot.hasError) {
                return const Center(
                  child: Text(
                    'You no longer have permission to view this history.',
                    textAlign: TextAlign.center,
                  ),
                );
              }

              if (!logsSnapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              final records = logsSnapshot.data!
                  .map((doc) => WaterIntake.fromFirestore(doc))
                  .toList();

              final now = DateTime.now();

              final todayRecords = records.where((record) {
                return record.timestamp.year == now.year &&
                    record.timestamp.month == now.month &&
                    record.timestamp.day == now.day;
              }).toList();

              final total = todayRecords.fold<int>(
                0,
                (totalAmount, record) =>
                    totalAmount + record.amountMl,
              );

              final progress = goal > 0
                  ? (total / goal).clamp(0.0, 1.0)
                  : 0.0;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Column(
                        children: [
                          const CircleAvatar(
                            radius: 42,
                            backgroundColor: AppColors.primary,
                            child: Icon(
                              Icons.person,
                              size: 45,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                              color: AppColors.darkText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '@$username',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.grey,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Chip(
                            avatar: Icon(
                              Icons.check_circle,
                              color: Color(0xFF00897B),
                              size: 17,
                            ),
                            label: Text('Your Friend'),
                            backgroundColor: Color(0xFFE0F2F1),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    const Text(
                      "Today's Water Intake",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkText,
                      ),
                    ),

                    const SizedBox(height: 14),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(
                          alpha: 0.08,
                        ),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.water_drop_rounded,
                            size: 42,
                            color: AppColors.primary,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '$total ml',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                          Text(
                            'of $goal ml daily goal',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.grey,
                            ),
                          ),
                          const SizedBox(height: 18),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 10,
                              backgroundColor: Colors.white,
                              valueColor:
                                  const AlwaysStoppedAnimation<Color>(
                                AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${(progress * 100).round()}% completed',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    const Text(
                      'Water Intake History',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkText,
                      ),
                    ),

                    const SizedBox(height: 14),

                    if (records.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'No water records yet.',
                            style: TextStyle(
                              color: AppColors.grey,
                            ),
                          ),
                        ),
                      )
                    else
                      ...records.map((record) {
                        return Container(
                          margin: const EdgeInsets.only(
                            bottom: 10,
                          ),
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: AppColors.grey.withValues(
                              alpha: 0.06,
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const CircleAvatar(
                                backgroundColor: Color(0xFFE3F2FD),
                                child: Icon(
                                  Icons.water_drop_rounded,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _formatDate(record.timestamp),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.grey,
                                      ),
                                    ),
                                    Text(
                                      _formatTime(record.timestamp),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.darkText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '+${record.amountMl} ml',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
