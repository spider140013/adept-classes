class Course {
  final int id;
  final String title;
  final String? description;
  final String? image;
  final double price;
  final double mrp;
  final String? category;
  final bool isFree;
  final String? status;
  final int? teacherId;
  final String? demoVideoUrl;
  final int? validityDays;
  final DateTime? createdAt;
  
  // Additional fields for purchased courses
  final int? totalVideos;
  final int? completedVideos;
  final DateTime? purchaseDate;
  final DateTime? expiresAt;

  Course({
    required this.id,
    required this.title,
    this.description,
    this.image,
    required this.price,
    required this.mrp,
    this.category,
    this.isFree = false,
    this.status,
    this.teacherId,
    this.demoVideoUrl,
    this.validityDays,
    this.createdAt,
    this.totalVideos,
    this.completedVideos,
    this.purchaseDate,
    this.expiresAt,
  });

  int get discountPercentage {
    if (mrp <= 0 || price >= mrp) return 0;
    return ((mrp - price) / mrp * 100).round();
  }

  int get progressPercentage {
    if (totalVideos == null || totalVideos == 0) return 0;
    return ((completedVideos ?? 0) / totalVideos! * 100).round();
  }

  String get imageUrl {
    if (image == null || image!.isEmpty) {
      return 'https://via.placeholder.com/400x225/0ea5e9/ffffff?text=${Uri.encodeComponent(title.substring(0, title.length > 15 ? 15 : title.length))}';
    }
    if (image!.startsWith('http')) {
      return image!;
    }
    return 'uploads/courses/$image';
  }

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      title: json['title'] ?? '',
      description: json['description'],
      image: json['image'],
      price: (json['price'] ?? 0).toDouble(),
      mrp: (json['mrp'] ?? json['price'] ?? 0).toDouble(),
      category: json['category'],
      isFree: json['is_free'] == 1 || json['is_free'] == true || (json['price'] ?? 0) == 0,
      status: json['status'],
      teacherId: json['teacher_id'] is int ? json['teacher_id'] : (json['teacher_id'] != null ? int.tryParse(json['teacher_id'].toString()) : null),
      demoVideoUrl: json['demo_video_url'],
      validityDays: json['validity_days'] is int ? json['validity_days'] : (json['validity_days'] != null ? int.tryParse(json['validity_days'].toString()) : null),
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
      totalVideos: json['total_videos'] is int ? json['total_videos'] : (json['total_videos'] != null ? int.tryParse(json['total_videos'].toString()) : null),
      completedVideos: json['completed_videos'] is int ? json['completed_videos'] : (json['completed_videos'] != null ? int.tryParse(json['completed_videos'].toString()) : null),
      purchaseDate: json['purchase_date'] != null ? DateTime.tryParse(json['purchase_date']) : null,
      expiresAt: json['expires_at'] != null ? DateTime.tryParse(json['expires_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'image': image,
      'price': price,
      'mrp': mrp,
      'category': category,
      'is_free': isFree,
      'status': status,
      'teacher_id': teacherId,
      'demo_video_url': demoVideoUrl,
      'validity_days': validityDays,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}

class Chapter {
  final int id;
  final int courseId;
  final String title;
  final String? description;
  final int sortOrder;
  final bool isDemo;
  final String? notesContent;
  final String? notesLink;
  final String? pdfFile;
  final List<Video> videos;
  final List<Quiz> quizzes;
  final bool isCompleted;

  Chapter({
    required this.id,
    required this.courseId,
    required this.title,
    this.description,
    this.sortOrder = 0,
    this.isDemo = false,
    this.notesContent,
    this.notesLink,
    this.pdfFile,
    this.videos = const [],
    this.quizzes = const [],
    this.isCompleted = false,
  });

  factory Chapter.fromJson(Map<String, dynamic> json) {
    return Chapter(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      courseId: json['course_id'] is int ? json['course_id'] : int.parse(json['course_id'].toString()),
      title: json['title'] ?? '',
      description: json['description'],
      sortOrder: json['sort_order'] is int ? json['sort_order'] : (json['sort_order'] != null ? int.tryParse(json['sort_order'].toString()) ?? 0 : 0),
      isDemo: json['is_demo'] == 1 || json['is_demo'] == true,
      notesContent: json['notes_content'],
      notesLink: json['notes_link'],
      pdfFile: json['pdf_file'],
      videos: json['videos'] != null 
          ? (json['videos'] as List).map((v) => Video.fromJson(v)).toList() 
          : [],
      quizzes: json['quizzes'] != null 
          ? (json['quizzes'] as List).map((q) => Quiz.fromJson(q)).toList() 
          : [],
      isCompleted: json['is_completed'] == 1 || json['is_completed'] == true,
    );
  }
}

class Video {
  final int id;
  final int chapterId;
  final String title;
  final String videoUrl;
  final String? description;
  final int sortOrder;
  final bool isWatched;

  Video({
    required this.id,
    required this.chapterId,
    required this.title,
    required this.videoUrl,
    this.description,
    this.sortOrder = 0,
    this.isWatched = false,
  });

  String? get youtubeVideoId {
    final regExp = RegExp(
      r'(?:youtube\.com\/(?:[^\/]+\/.+\/|(?:v|e(?:mbed)?)\/|.*[?&]v=)|youtu\.be\/)([^"&?\/\s]{11})',
    );
    final match = regExp.firstMatch(videoUrl);
    return match?.group(1);
  }

  factory Video.fromJson(Map<String, dynamic> json) {
    return Video(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      chapterId: json['chapter_id'] is int ? json['chapter_id'] : int.parse(json['chapter_id'].toString()),
      title: json['title'] ?? '',
      videoUrl: json['video_url'] ?? '',
      description: json['description'],
      sortOrder: json['sort_order'] is int ? json['sort_order'] : (json['sort_order'] != null ? int.tryParse(json['sort_order'].toString()) ?? 0 : 0),
      isWatched: json['is_watched'] == 1 || json['is_watched'] == true,
    );
  }
}

class Quiz {
  final int id;
  final int courseId;
  final int? chapterId;
  final String title;
  final String? description;
  final int passPercentage;
  final int marksPerQuestion;
  final bool negativeMarking;
  final double negativeMarks;
  final int? timeLimit;
  final String? instructions;
  final List<QuizQuestion> questions;
  final bool isPassed;

  Quiz({
    required this.id,
    required this.courseId,
    this.chapterId,
    required this.title,
    this.description,
    this.passPercentage = 50,
    this.marksPerQuestion = 1,
    this.negativeMarking = false,
    this.negativeMarks = 0,
    this.timeLimit,
    this.instructions,
    this.questions = const [],
    this.isPassed = false,
  });

  factory Quiz.fromJson(Map<String, dynamic> json) {
    return Quiz(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      courseId: json['course_id'] is int ? json['course_id'] : int.parse(json['course_id'].toString()),
      chapterId: json['chapter_id'] is int ? json['chapter_id'] : (json['chapter_id'] != null ? int.tryParse(json['chapter_id'].toString()) : null),
      title: json['title'] ?? '',
      description: json['description'],
      passPercentage: json['pass_percentage'] is int ? json['pass_percentage'] : (json['pass_percentage'] != null ? int.tryParse(json['pass_percentage'].toString()) ?? 50 : 50),
      marksPerQuestion: json['marks_per_question'] is int ? json['marks_per_question'] : (json['marks_per_question'] != null ? int.tryParse(json['marks_per_question'].toString()) ?? 1 : 1),
      negativeMarking: json['negative_marking'] == 1 || json['negative_marking'] == true,
      negativeMarks: (json['negative_marks'] ?? 0).toDouble(),
      timeLimit: json['time_limit'] is int ? json['time_limit'] : (json['time_limit'] != null ? int.tryParse(json['time_limit'].toString()) : null),
      instructions: json['instructions'],
      questions: json['questions'] != null 
          ? (json['questions'] as List).map((q) => QuizQuestion.fromJson(q)).toList() 
          : [],
      isPassed: json['is_passed'] == 1 || json['is_passed'] == true,
    );
  }
}

class QuizQuestion {
  final int id;
  final int quizId;
  final String question;
  final String optionA;
  final String optionB;
  final String optionC;
  final String optionD;
  final String correctAnswer;
  final String? explanation;
  final int sortOrder;

  QuizQuestion({
    required this.id,
    required this.quizId,
    required this.question,
    required this.optionA,
    required this.optionB,
    required this.optionC,
    required this.optionD,
    required this.correctAnswer,
    this.explanation,
    this.sortOrder = 0,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      quizId: json['quiz_id'] is int ? json['quiz_id'] : int.parse(json['quiz_id'].toString()),
      question: json['question'] ?? '',
      optionA: json['option_a'] ?? '',
      optionB: json['option_b'] ?? '',
      optionC: json['option_c'] ?? '',
      optionD: json['option_d'] ?? '',
      correctAnswer: (json['correct_answer'] ?? '').toString().toLowerCase(),
      explanation: json['explanation'],
      sortOrder: json['sort_order'] is int ? json['sort_order'] : (json['sort_order'] != null ? int.tryParse(json['sort_order'].toString()) ?? 0 : 0),
    );
  }

  String getOptionText(String option) {
    switch (option.toLowerCase()) {
      case 'a':
        return optionA;
      case 'b':
        return optionB;
      case 'c':
        return optionC;
      case 'd':
        return optionD;
      default:
        return '';
    }
  }
}

class Banner {
  final int id;
  final String image;
  final String? link;

  Banner({
    required this.id,
    required this.image,
    this.link,
  });

  factory Banner.fromJson(Map<String, dynamic> json) {
    return Banner(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      image: json['image'] ?? '',
      link: json['link'],
    );
  }
}
