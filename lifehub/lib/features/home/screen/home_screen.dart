import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:go_router/go_router.dart';
import '../../../components/app_colors.dart';
import '../../../components/category_pill_button.dart';
import '../../../components/feed_card.dart';
import '../../../components/segmented_tab.dart';

import '../../../api/feat/post_api.dart';
import '../../../models/post_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTabIndex = 0;
  late Future<List<Post>> _postsFuture;

  void refreshPosts() {
    setState(() {
      _postsFuture = PostApi().getPosts();
    });
  }

  @override
  void initState() {
    super.initState();
    _postsFuture = PostApi().getPosts();
  }

  Future<void> _handleLike(Post post) async {
    setState(() {
      post.isLiked = !post.isLiked;
      post.likeCount += post.isLiked ? 1 : -1;
    });

    try {
      await PostApi().toggleLike(post.id);
    } catch (e) {
      setState(() {
        post.isLiked = !post.isLiked;
        post.likeCount += post.isLiked ? 1 : -1;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ไม่สามารถกดไลก์ได้ในขณะนี้')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Row(
                children: [
                  SegmentedTab(
                    tabs: const ['ติดตาม', 'สำหรับคุณ'],
                    selectedIndex: _selectedTabIndex,
                    onChanged: (index) {
                      setState(() {
                        _selectedTabIndex = index;
                      });
                    },
                    selectedColor: Colors.white,
                    unselectedColor: const Color(0xFFE6E6E6),
                    selectedTextColor: AppColors.textPrimary,
                    unselectedTextColor: AppColors.textMuted,
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.search),
                    color: AppColors.textPrimary,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              CategoryPillButton(
                label: 'เลือกหมวดหมู่',
                onPressed: () {},
                backgroundColor: const Color(0xFFE0E0E0),
                textColor: AppColors.textPrimary,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: FutureBuilder<List<Post>>(
                  future: _postsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Text('ข้อผิดพลาด: ${snapshot.error}'),
                      );
                    }
                    final posts = snapshot.data ?? [];
                    return ListView.separated(
                      itemCount: posts.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final post = posts[index];
                        return GestureDetector(
                          onTap: () {
                            context.push('/post-detail', extra: post).then((_) {
                              setState(() {});
                            });
                          },
                          child: FeedCard(
                            height: 260,
                            backgroundColor: Colors.black,
                            isLiked: post.isLiked,
                            likeCount: post.likeCount,
                            commentCount: post.commentCount,

                            onLikePressed: () => _handleLike(post),
                            onCommentPressed: () {
                              context.push('/post-detail', extra: post).then((
                                _,
                              ) {
                                setState(() {});
                              });
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.network(
                                    post.imageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        color: Colors.grey,
                                        child: const Center(
                                          child: Icon(Icons.broken_image),
                                        ),
                                      );
                                    },
                                  ),
                                  Container(
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.bottomCenter,
                                        end: Alignment.topCenter,
                                        colors: [
                                          Colors.black87,
                                          Colors.transparent,
                                        ],
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 15,
                                    left: 52,
                                    right: 12,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          post.username,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
