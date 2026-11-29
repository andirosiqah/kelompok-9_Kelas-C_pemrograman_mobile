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

  Widget _buildUserCard(
    Map<String, dynamic> user, {
    bool isFriend = false,
  }) {
    final uid = user['uid'] as String;

    return FutureBuilder<FriendStatus>(
      future: _service.getFriendStatus(uid),
      builder: (context, snapshot) {
        final status = snapshot.data ?? FriendStatus.none;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.grey.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.primary,
                child: Icon(
                  Icons.person,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user['name'] ?? '',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '@${user['username'] ?? ''}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.grey,
                      ),
                    ),
                    if (isFriend)
                      const Text(
                        'Mutual friend',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              if (snapshot.connectionState ==
                  ConnectionState.waiting)
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              else if (isFriend)
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FriendDetailScreen(
                          friendUid: uid,
                        ),
                      ),
                    );
                  },
                  child: const Text('View'),
                )
              else
                ElevatedButton(
                  onPressed: () => _toggleFollow(
                    user,
                    status,
                  ),
                  child: Text(
                    switch (status) {
                      FriendStatus.following => 'Following',
                      FriendStatus.followsYou => 'Follow Back',
                      FriendStatus.friends => 'Friends',
                      FriendStatus.none => 'Follow',
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDiscover() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _service.searchUsers(_keyword),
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

        final users = snapshot.data ?? [];

        if (users.isEmpty) {
          return const Center(
            child: Text('No users found.'),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            ...users.map((user) => _buildUserCard(user)),
          ],
        );
      },
    );
  }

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

        if (friends.isEmpty) {
          return const Center(
            child: Text(
              'No Friends Yet.\nFollow each other to become friends.',
              textAlign: TextAlign.center,
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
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
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                20, 16, 20, 8,
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() => _keyword = value);
                },
                decoration: InputDecoration(
                  hintText: 'Search by username...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _keyword.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _keyword = '');
                          },
                        ),
                  filled: true,
                  fillColor: AppColors.grey.withValues(
                    alpha: 0.08,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildDiscover(),
                  _buildFriends(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}