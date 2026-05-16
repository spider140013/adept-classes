import 'package:flutter/material.dart';

class AppConstants {
  // API Base URL - Update this to your PHP backend URL
  static const String baseUrl = 'https://adeptclasses.com';
  
  // API Endpoints
  static const String loginEndpoint = '/api/auth.php?action=login';
  static const String signupEndpoint = '/api/auth.php?action=signup';
  static const String coursesEndpoint = '/api/courses.php';
  static const String courseDetailEndpoint = '/api/courses.php?id=';
  static const String myCoursesEndpoint = '/api/my_courses.php';
  static const String chaptersEndpoint = '/api/chapters.php?course_id=';
  static const String videosEndpoint = '/api/videos.php?chapter_id=';
  static const String quizEndpoint = '/api/quiz.php?id=';
  static const String submitQuizEndpoint = '/api/quiz.php?action=submit';
  static const String profileEndpoint = '/api/profile.php';
  static const String progressEndpoint = '/api/progress.php';
  static const String notificationsEndpoint = '/api/notifications.php';
  static const String bannersEndpoint = '/api/banners.php';
  static const String categoriesEndpoint = '/api/categories.php';
  
  // Shared Preferences Keys
  static const String tokenKey = 'auth_token';
  static const String userIdKey = 'user_id';
  static const String userNameKey = 'user_name';
  static const String userEmailKey = 'user_email';
  static const String isLoggedInKey = 'is_logged_in';
  
  // App Info
  static const String appName = 'Adept Classes';
  static const String appVersion = '1.0.0';
}

class AppColors {
  static const Color primary = Color(0xFF0EA5E9);
  static const Color secondary = Color(0xFF6366F1);
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);
  
  static const Color textPrimary = Color(0xFF1F2937);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textMuted = Color(0xFF9CA3AF);
  
  static const Color background = Color(0xFFF3F4F6);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE5E7EB);
}
