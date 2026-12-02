import 'package:flutter/material.dart';

import '../services/friends_service.dart';
import '../theme/app_theme.dart';
import 'friend_detail_screen.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  final FriendsService _service = FriendsService();

  final TextEditingController _searchController =
      TextEditingController();

  String _keyword = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ===========================================================
  // LOGIKA (dari main / teman backend) - jangan diubah
  // ===========================================================

  Future<void> _toggleFollow(
    Map<String, dynamic> user,
    FriendStatus status,
  ) async {
    try {
      final uid = user['uid'] as String;

      if (status == FriendStatus.following ||
          status == FriendStatus.friends) {
        await _service.unfollowUser(uid);
      } else {
        await _service.followUser(uid);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == FriendStatus.following ||
                    status == FriendStatus.friends
                ? 'Berhasil berhenti mengikuti.'
                : 'Berhasil mengikuti pengguna.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e')),
      );
    }
  }

  // ===========================================================
  // TAMPILAN (dari integration/weathersip)
  // ===========================================================

  Widget _buildHeaderCard({
    required String title,
    required String subtitle,
    required IconData icon,
    Widget? badge,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.accentBlue,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                if (badge != null) ...[
                  const SizedBox(height: 12),
                  badge,
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 34,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.08),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() => _keyword = value);
        },
        decoration: InputDecoration(
          // Teks hint disesuaikan dengan logika backend (cari by username)
          hintText: 'Search by username...',
          hintStyle: const TextStyle(
            color: AppColors.grey,
            fontSize: 13,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.primary,
          ),
          suffixIcon: _keyword.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.grey,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _keyword = '');
                  },
                ),
          filled: true,
          fillColor: Colors.transparent,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(
              color: AppColors.primary,
              width: 1.2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFollowButton(
    Map<String, dynamic> user,
    FriendStatus status,
  ) {
    if (status == FriendStatus.following ||
        status == FriendStatus.friends) {
      return OutlinedButton(
        onPressed: () => _toggleFollow(user, status),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: BorderSide(
            color: AppColors.primary.withValues(alpha: 0.35),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 10,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_rounded, size: 16),
            const SizedBox(width: 5),
            Text(
              status == FriendStatus.friends ? 'Friends' : 'Following',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      );
    }

    return ElevatedButton(
      onPressed: () => _toggleFollow(user, status),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 10,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            status == FriendStatus.followsYou
                ? Icons.person_add_alt_1_rounded
                : Icons.add_rounded,
            size: 16,
          ),
          const SizedBox(width: 5),
          Text(
            status == FriendStatus.followsYou
                ? 'Follow Back'
                : 'Follow',
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
  Future<void> _nudgeFriend(Map<String, dynamic> friend) async {
  final uid = friend['uid'] as String;

  void toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  try {
    final last = await _service.lastNudgeAt(uid);
    if (last != null) {
      final wait = const Duration(hours: 1) - DateTime.now().difference(last);
      if (wait > Duration.zero) {
        toast('Please wait ${wait.inMinutes + 1} more minutes to remind again.');
        return;
      }
    }
    await _service.nudgeFriend(uid);
    toast('Reminder sent 💧');
  } catch (e) {
    toast('Failed to send reminder: $e');
  }
}
  Widget _buildFriendTrailing(Map<String, dynamic> friend) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.filledTonal(
          tooltip: 'Remind to drink',
          onPressed: () {
            showDialog(
              context: context,
              builder: (dialogContext) {
                return AlertDialog(
                  icon: const Icon(
                    Icons.water_drop_rounded,
                    color: AppColors.primary,
                    size: 36,
                  ),
                  title: const Text('Remind to Drink'),
                  content: Text(
                    'Send a hydration reminder to '
                    '${friend['name'] ?? ''}?',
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
                        Navigator.pop(dialogContext);
                       _nudgeFriend(friend);
                      },
                      child: const Text('OK'),
                    ),
                  ],
                );
              },
            );
          },
          style: IconButton.styleFrom(
            backgroundColor: AppColors.secondary,
            foregroundColor: AppColors.primary,
          ),
          icon: const Icon(
            Icons.notifications_active_outlined,
            size: 20,
          ),
        ),
        const SizedBox(width: 4),
        const Chip(
          avatar: Icon(
            Icons.check_circle,
            size: 15,
            color: AppColors.primary,
          ),
          label: Text('Friends'),
          backgroundColor: AppColors.secondary,
          labelStyle: TextStyle(
            color: AppColors.primary,
            fontSize: 11,
          ),
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }

  Widget _buildUserCard(
    Map<String, dynamic> user, {
    bool isFriend = false,
  }) {
    final uid = user['uid'] as String;

    return FutureBuilder<FriendStatus>(
      future: _service.getFriendStatus(uid),
      builder: (context, snapshot) {
        final status = snapshot.data ?? FriendStatus.none;

        final Widget trailing;
        if (snapshot.connectionState == ConnectionState.waiting) {
          trailing = const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2,
            ),
          );
        } else if (isFriend) {
          trailing = _buildFriendTrailing(user);
        } else {
          trailing = _buildFollowButton(user, status);
        }

        final card = _UserCard(
          user: user,
          trailing: trailing,
          showTapHint: isFriend,
        );

        if (!isFriend) return card;

        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => FriendDetailScreen(
                  friendUid: uid,
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(20),
          child: card,
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 35,
        horizontal: 24,
      ),
      decoration: BoxDecoration(
        color: AppColors.grey.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.people_outline_rounded,
            size: 65,
            color: AppColors.primary,
          ),
          SizedBox(height: 16),
          Text(
            'No Friends Yet',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.darkText,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'When you and another user follow each other, '
            'they will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.grey,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================
  // TAB DISCOVER
  // ===========================================================

  Widget _buildDiscover() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildHeaderCard(
          title: 'Find Friends',
          subtitle: 'Connect with other WeatherSip users '
              'and build healthy habits together!',
          icon: Icons.people_alt_rounded,
        ),
        const SizedBox(height: 22),

        _buildSearchField(),

        const SizedBox(height: 28),

        Text(
          _keyword.isEmpty ? 'Suggested People' : 'Search Results',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.darkText,
          ),
        ),

        const SizedBox(height: 16),

        StreamBuilder<List<Map<String, dynamic>>>(
          stream: _service.searchUsers(_keyword),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(30),
                  child: Text('Error: ${snapshot.error}'),
                ),
              );
            }

            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(30),
                  child: CircularProgressIndicator(),
                ),
              );
            }

            final users = snapshot.data ?? [];

            if (users.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(30),
                  child: Text(
                    'No users found.',
                    style: TextStyle(color: AppColors.grey),
                  ),
                ),
              );
            }

            return Column(
              children: [
                ...users.map((user) => _buildUserCard(user)),
              ],
            );
          },
        ),
      ],
    );
  }

  // ===========================================================
  // TAB MY FRIENDS
  // ===========================================================

  Widget _buildFriends() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _service.getMyFriends(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text('Error: ${snapshot.error}'),
          );
        }

        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final friends = snapshot.data ?? [];

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _buildHeaderCard(
              title: 'My Friends',
              subtitle: 'Stay connected and motivate '
                  'each other to stay hydrated!',
              icon: Icons.diversity_3_rounded,
              badge: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${friends.length} Friends',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            if (friends.isEmpty)
              _buildEmptyState()
            else
              ...friends.map(
                (friend) => _buildUserCard(
                  friend,
                  isFriend: true,
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Friends',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          bottom: const TabBar(
            indicatorColor: AppColors.primary,
            indicatorWeight: 3,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.grey,
            tabs: [
              Tab(
                icon: Icon(Icons.explore_rounded),
                text: 'Discover',
              ),
              Tab(
                icon: Icon(Icons.people_rounded),
                text: 'My Friends',
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildDiscover(),
            _buildFriends(),
          ],
        ),
      ),
    );
  }
}

// ===============================================================
// REUSABLE USER CARD (tampilan dari integration/weathersip)
// ===============================================================

class _UserCard extends StatelessWidget {
  final Map<String, dynamic> user;
  final Widget trailing;
  final bool showTapHint;

  const _UserCard({
    required this.user,
    required this.trailing,
    this.showTapHint = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 16,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.07),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.secondary,
                width: 2,
              ),
            ),
            child: const CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.secondary,
              child: Icon(
                Icons.person_rounded,
                color: AppColors.primary,
                size: 27,
              ),
            ),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user['name'] ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkText,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '@${user['username'] ?? ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.grey,
                  ),
                ),
                if (showTapHint)
                  const Padding(
                    padding: EdgeInsets.only(top: 7),
                    child: Row(
                      children: [
                        Icon(
                          Icons.touch_app_rounded,
                          size: 13,
                          color: AppColors.primary,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Tap to view profile',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(width: 8),
          trailing,
        ],
      ),
    );
  }
}
