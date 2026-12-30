import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:mockapp/models/learner_profile.dart';
import 'package:mockapp/models/learning_streak.dart';
import 'package:mockapp/models/quiz_attempt.dart';
import 'package:mockapp/models/quiz_question.dart';
import 'package:mockapp/theme/theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists learner profiles, active user identity, study progress, quiz
/// history, mistakes, XP, streaks, theme mode, and timer durations in
/// [SharedPreferences].
class ProgressStorageService {
  /// Creates a [ProgressStorageService] backed by [SharedPreferences].
  ProgressStorageService(this._prefs);

  /// Loads [SharedPreferences] and returns an initialized service.
  static Future<ProgressStorageService> create() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return ProgressStorageService(prefs);
  }

  final SharedPreferences _prefs;

  static const String _profilesKey = 'learner_profiles';
  static const String _activeUserIdKey = 'active_user_id';
  static const String _bookmarksPrefix = 'bookmarks_';
  static const String _studiedTopicsPrefix = 'studied_topics_';
  static const String _quizAttemptsPrefix = 'quiz_attempts_';
  static const String _mistakesPrefix = 'mistakes_';
  static const String _xpPrefix = 'xp_';
  static const String _streakPrefix = 'streak_';
  static const String _timerDurationSecondsKey = 'timer_duration_seconds';
  static const String _perQuestionSecondsKey = 'per_question_seconds';
  static const String _timerDurationsMapKey = 'timer_durations_by_difficulty';
  static const String _fallbackScope = 'guest';

  /// Default timed-quiz duration in seconds when none is stored.
  static const int defaultTimerDurationSeconds = 300;

  /// Default per-question countdown seconds when none is stored.
  static const int defaultPerQuestionSeconds = 30;

  /// Default per-difficulty timer durations in seconds.
  static const Map<QuizDifficulty, int> defaultDifficultyTimerDurations =
      <QuizDifficulty, int>{
    QuizDifficulty.easy: 180,
    QuizDifficulty.medium: 300,
    QuizDifficulty.hard: 420,
  };

  String _scope(String? userId) {
    final String? candidate = userId ?? loadActiveUserId();
    if (candidate == null || candidate.trim().isEmpty) {
      return _fallbackScope;
    }
    return candidate.trim();
  }

  String _scopedKey(String prefix, String? userId) => '$prefix${_scope(userId)}';

  List<Map<String, dynamic>> _readJsonMapList(String key) {
    final String? raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) {
      return const <Map<String, dynamic>>[];
    }
    try {
      final dynamic decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) {
        return const <Map<String, dynamic>>[];
      }
      return decoded.whereType<Map<String, dynamic>>().toList(growable: false);
    } on FormatException {
      return const <Map<String, dynamic>>[];
    }
  }

  Future<void> _writeJsonMapList(
    String key,
    List<Map<String, dynamic>> items,
  ) {
    return _prefs.setString(key, jsonEncode(items));
  }

  List<String> _readUniqueStringList(String key) {
    final List<String> raw = _prefs.getStringList(key) ?? const <String>[];
    return raw.toSet().toList(growable: false);
  }

  Future<void> _writeUniqueStringList(String key, Iterable<String> values) {
    return _prefs.setStringList(key, values.toSet().toList(growable: false));
  }

  // ---------------------------------------------------------------------------
  // Profiles & Active User ID
  // ---------------------------------------------------------------------------

  /// Returns all saved [LearnerProfile] records.
  List<LearnerProfile> loadProfiles() {
    return _readJsonMapList(_profilesKey)
        .map(LearnerProfile.fromJson)
        .toList(growable: false);
  }

  /// Overwrites the saved [LearnerProfile] list.
  Future<void> saveProfiles(List<LearnerProfile> profiles) {
    return _writeJsonMapList(
      _profilesKey,
      profiles.map((LearnerProfile p) => p.toJson()).toList(growable: false),
    );
  }

  /// Inserts or replaces [profile] by [LearnerProfile.id].
  Future<void> upsertProfile(LearnerProfile profile) {
    final List<LearnerProfile> current = List<LearnerProfile>.of(loadProfiles());
    final int index =
        current.indexWhere((LearnerProfile p) => p.id == profile.id);
    if (index >= 0) {
      current[index] = profile;
    } else {
      current.add(profile);
    }
    return saveProfiles(current);
  }

  /// Removes the profile matching [profileId] and clears its active flag if set.
  Future<void> deleteProfile(String profileId) async {
    final List<LearnerProfile> remaining = loadProfiles()
        .where((LearnerProfile p) => p.id != profileId)
        .toList(growable: false);
    await saveProfiles(remaining);
    if (loadActiveUserId() == profileId) {
      await saveActiveUserId(null);
    }
  }

  /// Looks up a saved profile by [id], or returns `null`.
  LearnerProfile? getProfileById(String id) {
    for (final LearnerProfile profile in loadProfiles()) {
      if (profile.id == id) {
        return profile;
      }
    }
    return null;
  }

  /// Returns the currently active learner ID, or `null` if none is set.
  String? loadActiveUserId() => _prefs.getString(_activeUserIdKey);

  /// Persists [userId] as the active learner ID, or clears it when `null`.
  Future<void> saveActiveUserId(String? userId) {
    if (userId == null || userId.trim().isEmpty) {
      return _prefs.remove(_activeUserIdKey);
    }
    return _prefs.setString(_activeUserIdKey, userId.trim());
  }

  /// Returns the [LearnerProfile] corresponding to [loadActiveUserId], or `null`.
  LearnerProfile? getActiveProfile() {
    final String? id = loadActiveUserId();
    return id == null ? null : getProfileById(id);
  }

  // ---------------------------------------------------------------------------
  // Bookmarks
  // ---------------------------------------------------------------------------

  /// Returns bookmarked topic IDs for [userId] (or active user).
  List<String> loadBookmarks({String? userId}) =>
      _readUniqueStringList(_scopedKey(_bookmarksPrefix, userId));

  /// Saves the complete bookmarked topic ID list for [userId].
  Future<void> saveBookmarks(Iterable<String> topicIds, {String? userId}) =>
      _writeUniqueStringList(_scopedKey(_bookmarksPrefix, userId), topicIds);

  /// Returns whether [topicId] is currently bookmarked for [userId].
  bool isBookmarked(String topicId, {String? userId}) =>
      loadBookmarks(userId: userId).contains(topicId);

  /// Toggles [topicId] in bookmarks and returns the resulting bookmarked state.
  Future<bool> toggleBookmark(String topicId, {String? userId}) async {
    final Set<String> bookmarks = loadBookmarks(userId: userId).toSet();
    final bool added;
    if (bookmarks.contains(topicId)) {
      bookmarks.remove(topicId);
      added = false;
    } else {
      bookmarks.add(topicId);
      added = true;
    }
    await saveBookmarks(bookmarks, userId: userId);
    return added;
  }

  // ---------------------------------------------------------------------------
  // Studied Topics
  // ---------------------------------------------------------------------------

  /// Returns studied topic IDs for [userId] (or active user).
  List<String> loadStudiedTopics({String? userId}) =>
      _readUniqueStringList(_scopedKey(_studiedTopicsPrefix, userId));

  /// Saves studied topic IDs for [userId].
  Future<void> saveStudiedTopics(Iterable<String> topicIds, {String? userId}) =>
      _writeUniqueStringList(
        _scopedKey(_studiedTopicsPrefix, userId),
        topicIds,
      );

  /// Marks [topicId] as studied for [userId].
  Future<void> markTopicStudied(String topicId, {String? userId}) {
    final Set<String> studied = loadStudiedTopics(userId: userId).toSet()
      ..add(topicId);
    return saveStudiedTopics(studied, userId: userId);
  }

  // ---------------------------------------------------------------------------
  // Quiz Attempts & Mistakes
  // ---------------------------------------------------------------------------

  /// Returns saved [QuizAttempt] history for [userId].
  List<QuizAttempt> loadQuizAttempts({String? userId}) {
    return _readJsonMapList(_scopedKey(_quizAttemptsPrefix, userId))
        .map(QuizAttempt.fromJson)
        .toList(growable: false);
  }

  /// Overwrites saved [QuizAttempt] history for [userId].
  Future<void> saveQuizAttempts(
    List<QuizAttempt> attempts, {
    String? userId,
  }) {
    return _writeJsonMapList(
      _scopedKey(_quizAttemptsPrefix, userId),
      attempts.map((QuizAttempt a) => a.toJson()).toList(growable: false),
    );
  }

  /// Appends [attempt] to history, records newly mistaken question IDs, and
  /// resolves any previously mistaken question answered correctly.
  Future<void> recordQuizAttempt(QuizAttempt attempt, {String? userId}) async {
    final List<QuizAttempt> history =
        List<QuizAttempt>.of(loadQuizAttempts(userId: userId))..add(attempt);
    await saveQuizAttempts(history, userId: userId);

    final Set<String> mistakes = loadMistakes(userId: userId).toSet();
    for (final QuizAnswer answer in attempt.answers) {
      if (answer.isCorrect) {
        mistakes.remove(answer.questionId);
      } else {
        mistakes.add(answer.questionId);
      }
    }
    await saveMistakes(mistakes, userId: userId);
  }

  /// Returns saved mistaken question IDs for [userId].
  List<String> loadMistakes({String? userId}) =>
      _readUniqueStringList(_scopedKey(_mistakesPrefix, userId));

  /// Saves the mistaken question ID list for [userId].
  Future<void> saveMistakes(Iterable<String> questionIds, {String? userId}) =>
      _writeUniqueStringList(_scopedKey(_mistakesPrefix, userId), questionIds);

  /// Adds [questionIds] to the mistake review pool for [userId].
  Future<void> addMistakes(Iterable<String> questionIds, {String? userId}) {
    final Set<String> mistakes = loadMistakes(userId: userId).toSet()
      ..addAll(questionIds);
    return saveMistakes(mistakes, userId: userId);
  }

  /// Removes [questionId] from the mistake review pool for [userId].
  Future<void> resolveMistake(String questionId, {String? userId}) {
    final Set<String> mistakes = loadMistakes(userId: userId).toSet()
      ..remove(questionId);
    return saveMistakes(mistakes, userId: userId);
  }

  /// Clears all saved mistakes for [userId].
  Future<void> clearMistakes({String? userId}) =>
      _prefs.remove(_scopedKey(_mistakesPrefix, userId));

  // ---------------------------------------------------------------------------
  // XP & Streaks
  // ---------------------------------------------------------------------------

  /// Returns accumulated XP for [userId].
  int loadXp({String? userId}) =>
      _prefs.getInt(_scopedKey(_xpPrefix, userId)) ?? 0;

  /// Sets accumulated XP for [userId] (clamped at zero minimum).
  Future<void> saveXp(int xp, {String? userId}) =>
      _prefs.setInt(_scopedKey(_xpPrefix, userId), xp < 0 ? 0 : xp);

  /// Adds [delta] XP for [userId] and returns the updated total.
  Future<int> addXp(int delta, {String? userId}) async {
    final int next = (loadXp(userId: userId) + delta).clamp(0, 1 << 30);
    await saveXp(next, userId: userId);
    return next;
  }

  /// Returns the [LearningStreak] for [userId].
  LearningStreak loadStreak({String? userId}) {
    final String? raw = _prefs.getString(_scopedKey(_streakPrefix, userId));
    if (raw == null || raw.isEmpty) {
      return LearningStreak.empty;
    }
    try {
      final dynamic decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return LearningStreak.fromJson(decoded);
      }
    } on FormatException {
      return LearningStreak.empty;
    }
    return LearningStreak.empty;
  }

  /// Persists [streak] for [userId].
  Future<void> saveStreak(LearningStreak streak, {String? userId}) {
    return _prefs.setString(
      _scopedKey(_streakPrefix, userId),
      jsonEncode(streak.toJson()),
    );
  }

  /// Records activity on [date] for [userId], updates the persisted streak,
  /// and returns the updated [LearningStreak].
  Future<LearningStreak> recordDailyActivity({
    DateTime? date,
    String? userId,
  }) async {
    final LearningStreak updated =
        loadStreak(userId: userId).recordActivity(date);
    await saveStreak(updated, userId: userId);
    return updated;
  }

  // ---------------------------------------------------------------------------
  // Theme & Timer Durations
  // ---------------------------------------------------------------------------

  /// Reads the persisted [ThemeMode], defaulting to [ThemeMode.system].
  ThemeMode loadThemeMode() {
    final String? stored = _prefs.getString(ThemeController.themeModeKey);
    return ThemeMode.values.firstWhere(
      (ThemeMode mode) => mode.name == stored,
      orElse: () => ThemeMode.system,
    );
  }

  /// Persists [mode] under [ThemeController.themeModeKey].
  Future<void> saveThemeMode(ThemeMode mode) =>
      _prefs.setString(ThemeController.themeModeKey, mode.name);

  /// Returns the default timed-quiz duration in seconds.
  int loadTimerDurationSeconds() =>
      _prefs.getInt(_timerDurationSecondsKey) ?? defaultTimerDurationSeconds;

  /// Persists the default timed-quiz duration in seconds (minimum 10s).
  Future<void> saveTimerDurationSeconds(int seconds) => _prefs.setInt(
        _timerDurationSecondsKey,
        seconds < 10 ? 10 : seconds,
      );

  /// Returns the default per-question timed duration in seconds.
  int loadPerQuestionSeconds() =>
      _prefs.getInt(_perQuestionSecondsKey) ?? defaultPerQuestionSeconds;

  /// Persists the per-question timed duration in seconds (minimum 5s).
  Future<void> savePerQuestionSeconds(int seconds) => _prefs.setInt(
        _perQuestionSecondsKey,
        seconds < 5 ? 5 : seconds,
      );

  /// Returns persisted per-difficulty timer durations in seconds.
  Map<QuizDifficulty, int> loadTimerDurations() {
    final Map<QuizDifficulty, int> result =
        Map<QuizDifficulty, int>.of(defaultDifficultyTimerDurations);
    final String? raw = _prefs.getString(_timerDurationsMapKey);
    if (raw == null || raw.isEmpty) {
      return Map<QuizDifficulty, int>.unmodifiable(result);
    }
    try {
      final dynamic decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        for (final MapEntry<String, dynamic> entry in decoded.entries) {
          if (entry.value is int) {
            final QuizDifficulty difficulty =
                QuizDifficulty.fromName(entry.key);
            final int seconds = entry.value as int;
            if (seconds >= 10) {
              result[difficulty] = seconds;
            }
          }
        }
      }
    } on FormatException {
      // Return defaults if stored JSON is malformed.
    }
    return Map<QuizDifficulty, int>.unmodifiable(result);
  }

  /// Persists per-difficulty timer durations in seconds.
  Future<void> saveTimerDurations(Map<QuizDifficulty, int> durations) {
    final Map<String, int> encoded = <String, int>{
      for (final MapEntry<QuizDifficulty, int> entry in durations.entries)
        entry.key.name: entry.value < 10 ? 10 : entry.value,
    };
    return _prefs.setString(_timerDurationsMapKey, jsonEncode(encoded));
  }

  /// Returns the configured timer duration in seconds for [difficulty].
  int timerDurationForDifficulty(QuizDifficulty difficulty) =>
      loadTimerDurations()[difficulty] ?? defaultTimerDurationSeconds;

  // ---------------------------------------------------------------------------
  // Maintenance
  // ---------------------------------------------------------------------------

  /// Clears all user-scoped progress keys for [userId].
  Future<void> clearUserProgress(String userId) async {
    await Future.wait<bool>(<Future<bool>>[
      _prefs.remove(_scopedKey(_bookmarksPrefix, userId)),
      _prefs.remove(_scopedKey(_studiedTopicsPrefix, userId)),
      _prefs.remove(_scopedKey(_quizAttemptsPrefix, userId)),
      _prefs.remove(_scopedKey(_mistakesPrefix, userId)),
      _prefs.remove(_scopedKey(_xpPrefix, userId)),
      _prefs.remove(_scopedKey(_streakPrefix, userId)),
    ]);
  }
}
