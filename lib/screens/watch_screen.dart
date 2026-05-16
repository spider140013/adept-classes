import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../providers/course_provider.dart';
import '../models/course.dart';
import 'quiz_screen.dart';

class WatchScreen extends StatefulWidget {
  final int courseId;
  final int? videoId;

  const WatchScreen({
    super.key,
    required this.courseId,
    this.videoId,
  });

  @override
  State<WatchScreen> createState() => _WatchScreenState();
}

class _WatchScreenState extends State<WatchScreen> {
  YoutubePlayerController? _youtubeController;
  Video? _currentVideo;
  Chapter? _currentChapter;
  bool _isFullScreen = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _loadChapters();
  }

  Future<void> _loadChapters() async {
    await context.read<CourseProvider>().loadChapters(widget.courseId);
    _initializeFirstVideo();
  }

  void _initializeFirstVideo() {
    final chapters = context.read<CourseProvider>().chapters;
    if (chapters.isEmpty) return;

    Video? targetVideo;
    Chapter? targetChapter;

    if (widget.videoId != null) {
      // Find specific video
      for (final chapter in chapters) {
        for (final video in chapter.videos) {
          if (video.id == widget.videoId) {
            targetVideo = video;
            targetChapter = chapter;
            break;
          }
        }
        if (targetVideo != null) break;
      }
    }

    // If no specific video, get first video
    if (targetVideo == null) {
      for (final chapter in chapters) {
        if (chapter.videos.isNotEmpty) {
          targetVideo = chapter.videos.first;
          targetChapter = chapter;
          break;
        }
      }
    }

    if (targetVideo != null) {
      _playVideo(targetVideo, targetChapter!);
    }
  }

  void _playVideo(Video video, Chapter chapter) {
    final videoId = video.youtubeVideoId;
    if (videoId == null) {
      Fluttertoast.showToast(msg: 'Invalid video URL');
      return;
    }

    setState(() {
      _currentVideo = video;
      _currentChapter = chapter;
    });

    _youtubeController?.dispose();
    _youtubeController = YoutubePlayerController(
      initialVideoId: videoId,
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
        enableCaption: false,
        forceHD: true,
      ),
    );
    setState(() {});
  }

  Future<void> _markVideoComplete() async {
    if (_currentVideo == null) return;
    
    final success = await context.read<CourseProvider>().markVideoComplete(_currentVideo!.id);
    if (success) {
      Fluttertoast.showToast(
        msg: 'Video marked as complete',
        backgroundColor: const Color(0xFF22C55E),
      );
      // Reload to update progress
      await _loadChapters();
    }
  }

  @override
  void dispose() {
    _youtubeController?.dispose();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111827),
      body: SafeArea(
        child: Column(
          children: [
            // Video Player
            if (_youtubeController != null)
              YoutubePlayerBuilder(
                onEnterFullScreen: () {
                  setState(() {
                    _isFullScreen = true;
                  });
                },
                onExitFullScreen: () {
                  setState(() {
                    _isFullScreen = false;
                  });
                },
                player: YoutubePlayer(
                  controller: _youtubeController!,
                  showVideoProgressIndicator: true,
                  progressIndicatorColor: const Color(0xFF0EA5E9),
                  progressColors: const ProgressBarColors(
                    playedColor: Color(0xFF0EA5E9),
                    handleColor: Color(0xFF0EA5E9),
                  ),
                ),
                builder: (context, player) {
                  return Column(
                    children: [
                      player,
                      if (!_isFullScreen) _buildVideoInfo(),
                    ],
                  );
                },
              )
            else
              Container(
                height: 200,
                color: Colors.black,
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              ),

            // Content
            if (!_isFullScreen)
              Expanded(
                child: Consumer<CourseProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return _buildChaptersList(provider.chapters);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoInfo() {
    if (_currentVideo == null) return const SizedBox();

    return Container(
      color: const Color(0xFF1F2937),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _currentVideo!.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (_currentChapter != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      _currentChapter!.title,
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 14,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          ElevatedButton.icon(
            onPressed: _markVideoComplete,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF22C55E),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            icon: const Icon(Icons.check, size: 18),
            label: const Text('Complete'),
          ),
        ],
      ),
    );
  }

  Widget _buildChaptersList(List<Chapter> chapters) {
    return Container(
      color: const Color(0xFFF3F4F6),
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: chapters.length,
        itemBuilder: (context, index) {
          final chapter = chapters[index];
          return _buildChapterCard(chapter, index);
        },
      ),
    );
  }

  Widget _buildChapterCard(Chapter chapter, int index) {
    final isCurrentChapter = _currentChapter?.id == chapter.id;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isCurrentChapter
            ? const BorderSide(color: Color(0xFF0EA5E9), width: 2)
            : BorderSide.none,
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: isCurrentChapter,
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isCurrentChapter
                  ? const Color(0xFF0EA5E9)
                  : const Color(0xFF0EA5E9).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  color: isCurrentChapter ? Colors.white : const Color(0xFF0EA5E9),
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
            // Videos
            ...chapter.videos.map((video) {
              final isCurrent = _currentVideo?.id == video.id;
              return ListTile(
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? const Color(0xFF0EA5E9)
                        : video.isWatched
                            ? const Color(0xFF22C55E).withOpacity(0.1)
                            : Colors.grey.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    video.isWatched ? Icons.check_circle : Icons.play_circle_outline,
                    color: isCurrent
                        ? Colors.white
                        : video.isWatched
                            ? const Color(0xFF22C55E)
                            : Colors.grey,
                    size: 20,
                  ),
                ),
                title: Text(
                  video.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isCurrent ? FontWeight.w600 : FontWeight.normal,
                    color: isCurrent ? const Color(0xFF0EA5E9) : null,
                  ),
                ),
                trailing: isCurrent
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0EA5E9),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'Playing',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    : null,
                onTap: () => _playVideo(video, chapter),
              );
            }),
            
            // Quizzes
            ...chapter.quizzes.map((quiz) {
              return ListTile(
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: quiz.isPassed
                        ? const Color(0xFF22C55E).withOpacity(0.1)
                        : Colors.purple.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    quiz.isPassed ? Icons.check_circle : Icons.quiz_outlined,
                    color: quiz.isPassed ? const Color(0xFF22C55E) : Colors.purple,
                    size: 20,
                  ),
                ),
                title: Text(
                  quiz.title,
                  style: const TextStyle(fontSize: 14),
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QuizScreen(quizId: quiz.id),
                    ),
                  );
                },
              );
            }),
            
            // Notes button if available
            if (chapter.notesContent != null && chapter.notesContent!.isNotEmpty)
              ListTile(
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.description_outlined,
                    color: Colors.blue,
                    size: 20,
                  ),
                ),
                title: const Text(
                  'Chapter Notes',
                  style: TextStyle(fontSize: 14),
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  _showNotesBottomSheet(chapter);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showNotesBottomSheet(Chapter chapter) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.description, color: Color(0xFF0EA5E9)),
                          const SizedBox(width: 8),
                          Text(
                            chapter.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const Divider(),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: scrollController,
                      child: SelectableText(
                        chapter.notesContent ?? '',
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
