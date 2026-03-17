import 'package:microquest/models/lesson_model.dart';

/// Result of matching a lesson against topics/keywords
class LessonMatchResult {
  final LessonModel lesson;
  final double score;
  final List<String> matchedKeywords;

  LessonMatchResult({
    required this.lesson,
    required this.score,
    required this.matchedKeywords,
  });

  @override
  String toString() {
    return 'LessonMatchResult(lesson: ${lesson.title}, score: $score, matchedKeywords: $matchedKeywords)';
  }
}

/// Helper class for matching lessons against topics/keywords
/// Used by AI suggestion system to find existing lessons that match content
class LessonMatcher {
  /// Matching threshold - lessons with score >= this are considered "existing"
  /// Lessons with score < this should be created as new
  static const double matchingThreshold = 70.0;

  /// Extract keywords from content text
  /// Returns a list of normalized keywords (lowercase, trimmed)
  static List<String> extractKeywords(String content) {
    if (content.trim().isEmpty) {
      return [];
    }

    // Split by common delimiters and filter
    final words = content
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\sàáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ]'), ' ')
        .split(RegExp(r'\s+'))
        .where((word) => word.length >= 2) // Filter short words
        .toSet() // Remove duplicates
        .toList();

    return words;
  }

  /// Calculate match score between a keyword and a lesson
  /// Returns score 0-100 based on title and tag matching
  static double calculateMatchScore(
    String keyword,
    LessonModel lesson,
  ) {
    final normalizedKeyword = keyword.toLowerCase().trim();
    if (normalizedKeyword.isEmpty) {
      return 0.0;
    }

    final normalizedTitle = lesson.title.toLowerCase();
    final normalizedTags = lesson.tags.map((t) => t.toLowerCase()).toList();

    double score = 0.0;

    // Title matching (higher weight)
    if (normalizedTitle == normalizedKeyword) {
      // Exact title match
      score += 100.0;
    } else if (normalizedTitle.contains(normalizedKeyword)) {
      // Partial title match - score based on how much of title is matched
      final matchRatio = normalizedKeyword.length / normalizedTitle.length;
      score += 60.0 + (matchRatio * 30.0); // 60-90 points
    }


    // Tag matching
    for (final tag in normalizedTags) {
      if (tag == normalizedKeyword) {
        // Exact tag match
        score += 80.0;
        break; // Only count once
      } else if (tag.contains(normalizedKeyword) ||
          normalizedKeyword.contains(tag)) {
        // Partial tag match
        score += 40.0;
        break;
      }
    }

    // Cap at 100
    return score.clamp(0.0, 100.0);
  }

  /// Match a single lesson against multiple keywords
  /// Returns the best match result with highest score
  static LessonMatchResult? matchLesson(
    LessonModel lesson,
    List<String> keywords,
  ) {
    if (keywords.isEmpty) {
      return null;
    }

    double bestScore = 0.0;
    final matchedKeywords = <String>[];

    for (final keyword in keywords) {
      final score = calculateMatchScore(keyword, lesson);
      if (score > 0) {
        matchedKeywords.add(keyword);
        if (score > bestScore) {
          bestScore = score;
        }
      }
    }

    if (matchedKeywords.isEmpty) {
      return null;
    }

    return LessonMatchResult(
      lesson: lesson,
      score: bestScore,
      matchedKeywords: matchedKeywords,
    );
  }

  /// Find all matching lessons from a list
  /// Returns matches sorted by score (highest first)
  static List<LessonMatchResult> findMatches(
    List<LessonModel> lessons,
    List<String> keywords,
  ) {
    if (lessons.isEmpty || keywords.isEmpty) {
      return [];
    }

    final results = <LessonMatchResult>[];

    for (final lesson in lessons) {
      final match = matchLesson(lesson, keywords);
      if (match != null && match.score > 0) {
        results.add(match);
      }
    }

    // Sort by score descending
    results.sort((a, b) => b.score.compareTo(a.score));

    return results;
  }

  /// Find the best matching lesson for a specific topic
  /// Returns the lesson with highest score, or null if no match
  /// Requirement 5.3: Select lesson with highest relevance score
  static LessonMatchResult? findBestMatch(
    List<LessonModel> lessons,
    String topic,
  ) {
    final keywords = extractKeywords(topic);
    if (keywords.isEmpty) {
      return null;
    }

    final matches = findMatches(lessons, keywords);
    if (matches.isEmpty) {
      return null;
    }

    // Return the highest scoring match
    return matches.first;
  }

  /// Check if a match score qualifies as "existing" lesson
  /// Requirement 5.2: Score >= 70% means existing
  static bool isExistingMatch(double score) {
    return score >= matchingThreshold;
  }

  /// Find best matches for multiple topics
  /// Returns a map of topic -> best matching lesson (if any)
  /// Only includes matches that meet the threshold
  static Map<String, LessonMatchResult> findBestMatchesForTopics(
    List<LessonModel> lessons,
    List<String> topics,
  ) {
    final results = <String, LessonMatchResult>{};

    for (final topic in topics) {
      final bestMatch = findBestMatch(lessons, topic);
      if (bestMatch != null && isExistingMatch(bestMatch.score)) {
        results[topic] = bestMatch;
      }
    }

    return results;
  }

  /// Match lessons against content and return categorized results
  /// Returns lessons that should be reused (existing) vs created (new)
  static LessonMatchSummary matchLessonsForContent(
    List<LessonModel> existingLessons,
    List<String> topics,
  ) {
    final existingMatches = <LessonMatchResult>[];
    final newTopics = <String>[];

    for (final topic in topics) {
      final bestMatch = findBestMatch(existingLessons, topic);
      
      if (bestMatch != null && isExistingMatch(bestMatch.score)) {
        // Check if this lesson is already in existingMatches
        final alreadyMatched = existingMatches.any(
          (m) => m.lesson.id == bestMatch.lesson.id,
        );
        if (!alreadyMatched) {
          existingMatches.add(bestMatch);
        }
      } else {
        newTopics.add(topic);
      }
    }

    return LessonMatchSummary(
      existingMatches: existingMatches,
      newTopics: newTopics,
    );
  }
}

/// Summary of lesson matching results
class LessonMatchSummary {
  final List<LessonMatchResult> existingMatches;
  final List<String> newTopics;

  LessonMatchSummary({
    required this.existingMatches,
    required this.newTopics,
  });

  /// Get IDs of existing lessons to reuse
  List<String> get existingLessonIds =>
      existingMatches.map((m) => m.lesson.id).toList();

  @override
  String toString() {
    return 'LessonMatchSummary(existing: ${existingMatches.length}, new: ${newTopics.length})';
  }
}
