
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
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_rounded, size: 16),
            SizedBox(width: 5),
            Text(
              'Following',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      );
    }

    return ElevatedButton(
      onPressed: () => widget.onFollow(user),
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
            status == 'followsYou'
              ? Icons.person_add_alt_1_rounded
              : Icons.add_rounded,
            size: 16,
          ),
          const SizedBox(width: 5),
          Text(
            status == 'followsYou' ? 'Follow Back' : 'Follow',
            style: const TextStyle(fontSize: 12),
          ),
        ],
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
          
          Container(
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
                    const Text(
                      'Find Friends',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                    'Connect with other WeatherSip users '
                    'and build healthy habits together!',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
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
              child: const Icon(
                Icons.people_alt_rounded,
                color: Colors.white,
                size: 34,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 22),


          
    Container(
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
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: 'Search by name or username...',
          hintStyle: const TextStyle(
            color: AppColors.grey,
            fontSize: 13,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.primary,
          ),
          suffixIcon: _searchController.text.isNotEmpty
            ? IconButton(
              icon: const Icon(
                Icons.close_rounded,
                color: AppColors.grey,
              ),
              onPressed: () {
                _searchController.clear();
                setState(() {});
              },
            )
          : null,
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
          
          Container(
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
                  const Text(
                    'My Friends',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Stay connected and motivate '
                    'each other to stay hydrated!',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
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
              child: const Icon(
                Icons.diversity_3_rounded,
                color: Colors.white,
                size: 34,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),


          if (friends.isEmpty)
            _buildEmptyState()
          else
            
          ...friends.map(
            (friend) => InkWell(
              onTap: () => onFriendTap(friend),
              borderRadius: BorderRadius.circular(18),
              child: _UserCard(
                user: friend,
                trailing: Row(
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
                                '${friend['name']}?',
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

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Reminder UI is ready. '
                                          'Notification delivery requires FCM integration.',
                                        ),
                                      ),
                                    );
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
                  user['name'],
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
                  user['username'],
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
