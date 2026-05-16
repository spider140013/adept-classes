import 'package:flutter/foundation.dart';
import '../models/course.dart';
import '../services/api_service.dart';

class CourseProvider with ChangeNotifier {
  List<Course> _allCourses = [];
  List<Course> _myCourses = [];
  List<String> _categories = [];
  List<Banner> _banners = [];
  Course? _currentCourse;
  List<Chapter> _chapters = [];
  Quiz? _currentQuiz;
  
  bool _isLoading = false;
  String? _error;

  List<Course> get allCourses => _allCourses;
  List<Course> get myCourses => _myCourses;
  List<String> get categories => _categories;
  List<Banner> get banners => _banners;
  Course? get currentCourse => _currentCourse;
  List<Chapter> get chapters => _chapters;
  Quiz? get currentQuiz => _currentQuiz;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Course> get latestCourses => _allCourses.take(10).toList();
  List<Course> get popularCourses => _allCourses; // Could be sorted by enrollments

  Future<void> loadCourses({String? category, String? search}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.getCourses(category: category, search: search);
      
      if (response['success'] == true && response['courses'] != null) {
        _allCourses = (response['courses'] as List)
            .map((c) => Course.fromJson(c))
            .toList();
      } else {
        _error = response['message'] ?? 'Failed to load courses';
      }
    } catch (e) {
      _error = 'Connection error: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadMyCourses() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.getMyCourses();
      
      if (response['success'] == true && response['courses'] != null) {
        _myCourses = (response['courses'] as List)
            .map((c) => Course.fromJson(c))
            .toList();
      } else {
        _error = response['message'] ?? 'Failed to load your courses';
      }
    } catch (e) {
      _error = 'Connection error: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadCourseDetail(int courseId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.getCourseDetail(courseId);
      
      if (response['success'] == true && response['course'] != null) {
        _currentCourse = Course.fromJson(response['course']);
        
        if (response['chapters'] != null) {
          _chapters = (response['chapters'] as List)
              .map((c) => Chapter.fromJson(c))
              .toList();
        }
      } else {
        _error = response['message'] ?? 'Failed to load course details';
      }
    } catch (e) {
      _error = 'Connection error: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadChapters(int courseId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.getChapters(courseId);
      
      if (response['success'] == true && response['chapters'] != null) {
        _chapters = (response['chapters'] as List)
            .map((c) => Chapter.fromJson(c))
            .toList();
      } else {
        _error = response['message'] ?? 'Failed to load chapters';
      }
    } catch (e) {
      _error = 'Connection error: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> markVideoComplete(int videoId) async {
    try {
      final response = await ApiService.markVideoComplete(videoId);
      
      if (response['success'] == true) {
        // Update local state
        for (var chapter in _chapters) {
          for (int i = 0; i < chapter.videos.length; i++) {
            if (chapter.videos[i].id == videoId) {
              // Video found - we'll need to reload to get updated state
              return true;
            }
          }
        }
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<void> loadQuiz(int quizId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.getQuiz(quizId);
      
      if (response['success'] == true && response['quiz'] != null) {
        _currentQuiz = Quiz.fromJson(response['quiz']);
      } else {
        _error = response['message'] ?? 'Failed to load quiz';
      }
    } catch (e) {
      _error = 'Connection error: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<Map<String, dynamic>> submitQuiz(int quizId, Map<String, String> answers, int timeTaken) async {
    try {
      final response = await ApiService.submitQuiz(quizId, answers, timeTaken);
      return response;
    } catch (e) {
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<void> loadBanners() async {
    try {
      final response = await ApiService.getBanners();
      
      if (response['success'] == true && response['banners'] != null) {
        _banners = (response['banners'] as List)
            .map((b) => Banner.fromJson(b))
            .toList();
        notifyListeners();
      }
    } catch (e) {
      // Silently fail for banners
    }
  }

  Future<void> loadCategories() async {
    try {
      final response = await ApiService.getCategories();
      
      if (response['success'] == true && response['categories'] != null) {
        _categories = (response['categories'] as List)
            .map((c) => c.toString())
            .toList();
        notifyListeners();
      }
    } catch (e) {
      // Silently fail for categories
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearCurrentCourse() {
    _currentCourse = null;
    _chapters = [];
    notifyListeners();
  }

  void clearCurrentQuiz() {
    _currentQuiz = null;
    notifyListeners();
  }
}
