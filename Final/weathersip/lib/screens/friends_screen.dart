
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'friend_detail_screen.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  final List<Map<String, dynamic>> _users = [
    {
      'name': 'James',
      'username': '@jamescortis',
      'status': 'none',
    },
    {
      'name': 'Carmen',
      'username': '@carmenh2h',
      'status': 'followsYou',
    },
    {
      'name': 'Sehun',
      'username': '@sehunbungsu',
      'status': 'following',
    },
    {
      'name': 'Dina',
      'username': '@dinasaurus',
      'status': 'friends',
    },
  ];

  void _handleFollow(Map<String, dynamic> user) {
    setState(() {
      switch (user['status']) {
        case 'none':
          user['status'] = 'following';
          break;
        case 'followsYou':
          user['status'] = 'friends';
          break;
        case 'following':
          user['status'] = 'none';
          break;
      }
    });
  }

  void _handleUnfriend(Map<String, dynamic> user) {
  setState(() {
    user['status'] = 'none';
  });
}

  void _openFriendDetail(Map<String, dynamic> user) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => FriendDetailScreen(
        friendName: user['name'],
        friendUsername: user['username'],
        onUnfriend: () => _handleUnfriend(user),
      ),
    ),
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
          bottom: TabBar(
            indicatorColor: AppColors.primary,
            indicatorWeight: 3,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.grey,
            tabs: [
              const Tab(
                icon: Icon(Icons.explore_rounded),
                text: 'Discover',
              ),
              Tab(
                icon: const Icon(Icons.people_rounded),
                text: 'My Friends (${_users.where((u) => u['status'] == 'friends').length})',
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _DiscoverTab(
              users: _users,
              onFollow: _handleFollow,
            ),
            _MyFriendsTab(
              users: _users,
              onFriendTap: _openFriendDetail,
            ),
          ],
        ),
      ),
    );
  }
}

// DISCOVER TAB

class _DiscoverTab extends StatefulWidget {
  final List<Map<String, dynamic>> users;
  final Function(Map<String, dynamic>) onFollow;

  const _DiscoverTab({
    required this.users,
    required this.onFollow,
  });

  @override
  State<_DiscoverTab> createState() => _DiscoverTabState();
}

class _DiscoverTabState extends State<_DiscoverTab> {
  final TextEditingController _searchController =
      TextEditingController();

  List<Map<String, dynamic>> get _filteredUsers {
    final query = _searchController.text.toLowerCase();

    return widget.users.where((user) {
      final isNotFriend = user['status'] != 'friends';

      final matchesSearch =
          user['name'].toString().toLowerCase().contains(query) ||
          user['username'].toString().toLowerCase().contains(query);

      return isNotFriend && matchesSearch;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildFollowButton(Map<String, dynamic> user) {
    final status = user['status'];

    if (status == 'following') {
      return OutlinedButton(
        onPressed: () => widget.onFollow(user),
        child: const Text('Following'),
      );
    }

    return ElevatedButton(
      onPressed: () => widget.onFollow(user),
      child: Text(
        status == 'followsYou' ? 'Follow Back' : 'Follow',
      ),
    );
  }

  Widget _buildUserCard(Map<String, dynamic> user) {
    return _UserCard(
      user: user,
      trailing: _buildFollowButton(user),
    );
  }

  @override
  Widget build(BuildContext context) {
    final users = _filteredUsers;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Find Friends',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Connect with other WeatherSip users!',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.grey,
            ),
          ),
          const SizedBox(height: 20),

          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search by name or username...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    )
                  : null,
              filled: true,
              fillColor: AppColors.grey.withValues(alpha: 0.08),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 28),

          Text(
            _searchController.text.isEmpty
                ? 'Suggested People'
                : 'Search Results',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.darkText,
            ),
          ),

          const SizedBox(height: 16),

          if (users.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(30),
                child: Text(
                  'No users found.',
                  style: TextStyle(color: AppColors.grey),
                ),
              ),
            )
          else
            ...users.map(_buildUserCard),
        ],
      ),
    );
  }
}

// MY FRIENDS TAB

class _MyFriendsTab extends StatelessWidget {
  final List<Map<String, dynamic>> users;
  final Function(Map<String, dynamic>) onFriendTap;

  const _MyFriendsTab({
    required this.users,
    required this.onFriendTap,
  });

  @override
  Widget build(BuildContext context) {
    final friends = users
        .where((user) => user['status'] == 'friends')
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'My Friends',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'See your WeatherSip friends here.',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.grey,
            ),
          ),
          const SizedBox(height: 24),

          if (friends.isEmpty)
            _buildEmptyState()
          else
            ...friends.map(
              (friend) => InkWell(
                onTap: () => onFriendTap(friend),
                borderRadius: BorderRadius.circular(14),
                child: _UserCard(
                  user: friend,
                  trailing: const Chip(
                    avatar: Icon(
                      Icons.check_circle,
                      size: 16,
                    ),
                    label: Text('Friends'),
                    backgroundColor: Color(0xFFE0F2F1),
                    labelStyle: TextStyle(
                      color: Color(0xFF00897B),
                    ),
                  ),
                  showTapHint: true,
                ),
              ),
            ),
        ],
      ),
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
}

// REUSABLE USER CARD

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
                  user['name'],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user['username'],
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.grey,
                  ),
                ),
                if (showTapHint)
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text(
                      'Tap to view profile',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}
