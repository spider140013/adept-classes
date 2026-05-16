import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import '../providers/course_provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import 'watch_screen.dart';
import 'login_screen.dart';

class CourseDetailScreen extends StatefulWidget {
  final int courseId;

  const CourseDetailScreen({super.key, required this.courseId});

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  bool _purchased = false;

  @override
  void initState() {
    super.initState();
    _loadCourseDetail();
  }

  Future<void> _loadCourseDetail() async {
    await context.read<CourseProvider>().loadCourseDetail(widget.courseId);
    // Check if user has purchased this course
    final course = context.read<CourseProvider>().currentCourse;
    if (course != null && (course.isFree || course.price == 0)) {
      setState(() {
        _purchased = true;
      });
    }
  }

  void _shareCourse() {
    final course = context.read<CourseProvider>().currentCourse;
    if (course != null) {
      Share.share(
        'Check out this course: ${course.title}\n${ApiService.baseUrl}/course_detail.php?id=${widget.courseId}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<CourseProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final course = provider.currentCourse;
          if (course == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('Course not found'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Go Back'),
                  ),
                ],
              ),
            );
          }

          final chapters = provider.chapters;
          final videosCount = chapters.fold<int>(0, (sum, ch) => sum + ch.videos.length);
          final quizzesCount = chapters.fold<int>(0, (sum, ch) => sum + ch.quizzes.length);

          return CustomScrollView(
            slivers: [
              // App Bar with Image
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.share),
                    onPressed: _shareCourse,
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: course.imageUrl.startsWith('http')
                            ? course.imageUrl
                            : '${ApiService.baseUrl}/${course.imageUrl}',
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: Colors.grey.shade200,
                          child: const Center(child: CircularProgressIndicator()),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.image_not_supported, size: 64),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.7),
                            ],
                          ),
                        ),
                      ),
                      // Free badge
                      if (course.isFree)
                        Positioned(
                          top: 80,
                          left: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF22C55E),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'FREE COURSE',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Course Info
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        course.title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Price
                      Row(
                        children: [
                          if (course.isFree)
                            const Text(
                              'FREE',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF22C55E),
                              ),
                            )
                          else ...[
                            Text(
                              'Rs. ${NumberFormat('#,##0').format(course.price)}',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0EA5E9),
                              ),
                            ),
                            if (course.mrp > course.price) ...[
                              const SizedBox(width: 12),
                              Text(
                                'Rs. ${NumberFormat('#,##0').format(course.mrp)}',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey.shade500,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF22C55E),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '${course.discountPercentage}% OFF',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Stats
                      Row(
                        children: [
                          _buildStatChip(Icons.book, '${chapters.length} Chapters'),
                          const SizedBox(width: 12),
                          _buildStatChip(Icons.play_circle, '$videosCount Videos'),
                          if (quizzesCount > 0) ...[
                            const SizedBox(width: 12),
                            _buildStatChip(Icons.quiz, '$quizzesCount Quizzes'),
                          ],
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Description
                      const Text(
                        'Description',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        course.description ?? 'No description available.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade700,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Course Content
                      const Text(
                        'Course Content',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),

              // Chapters List
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final chapter = chapters[index];
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0EA5E9).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                color: Color(0xFF0EA5E9),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          chapter.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        subtitle: Text(
                          '${chapter.videos.length} videos${chapter.quizzes.isNotEmpty ? ' • ${chapter.quizzes.length} quiz' : ''}',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                        children: [
                          ...chapter.videos.map((video) => ListTile(
                            leading: Icon(
                              video.isWatched ? Icons.check_circle : Icons.play_circle_outline,
                              color: video.isWatched ? const Color(0xFF22C55E) : Colors.grey,
                            ),
                            title: Text(
                              video.title,
                              style: const TextStyle(fontSize: 14),
                            ),
                            dense: true,
                            onTap: _purchased || chapter.isDemo
                                ? () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => WatchScreen(
                                          courseId: widget.courseId,
                                          videoId: video.id,
                                        ),
                                      ),
                                    );
                                  }
                                : null,
                            trailing: chapter.isDemo
                                ? Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF0EA5E9).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      'Demo',
                                      style: TextStyle(
                                        color: Color(0xFF0EA5E9),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  )
                                : (!_purchased
                                    ? const Icon(Icons.lock, size: 18, color: Colors.grey)
                                    : null),
                          )),
                          ...chapter.quizzes.map((quiz) => ListTile(
                            leading: Icon(
                              quiz.isPassed ? Icons.check_circle : Icons.quiz_outlined,
                              color: quiz.isPassed ? const Color(0xFF22C55E) : Colors.purple,
                            ),
                            title: Text(
                              quiz.title,
                              style: const TextStyle(fontSize: 14),
                            ),
                            dense: true,
                            trailing: !_purchased
                                ? const Icon(Icons.lock, size: 18, color: Colors.grey)
                                : null,
                          )),
                        ],
                      ),
                    );
                  },
                  childCount: chapters.length,
                ),
              ),

              const SliverToBoxAdapter(
                child: SizedBox(height: 100),
              ),
            ],
          );
        },
      ),

      // Bottom Bar
      bottomNavigationBar: Consumer<CourseProvider>(
        builder: (context, provider, _) {
          final course = provider.currentCourse;
          if (course == null) return const SizedBox();

          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: _purchased || course.isFree
                  ? SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => WatchScreen(courseId: widget.courseId),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF22C55E),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.play_circle_fill),
                            SizedBox(width: 8),
                            Text(
                              'Start Learning',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    )
                  : SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          final authProvider = context.read<AuthProvider>();
                          if (!authProvider.isLoggedIn) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const LoginScreen()),
                            );
                            return;
                          }
                          // Show payment info (skipped as per requirements)
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Payment integration is disabled in this version'),
                            ),
                          );
                        },
                        child: Text(
                          'Buy Now - Rs. ${NumberFormat('#,##0').format(course.price)}',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade600),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}
