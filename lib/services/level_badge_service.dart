import 'package:flutter/material.dart';
import '../backend/supabase/database/tables/levels.dart';

class BadgeLevelInfo {
  final String name;
  final int minPoints;
  final int? maxPoints;
  final String tooltipDescription;
  final Color color;
  final IconData iconData;
  final String? badgeIconName;

  const BadgeLevelInfo({
    required this.name,
    required this.minPoints,
    this.maxPoints,
    required this.tooltipDescription,
    required this.color,
    required this.iconData,
    this.badgeIconName,
  });

  bool get isTopLevel => maxPoints == null;
}

class LevelProgress {
  final BadgeLevelInfo currentLevel;
  final BadgeLevelInfo? nextLevel;
  final int currentPoints;
  final int pointsToNext;
  final double progressFraction;

  const LevelProgress({
    required this.currentLevel,
    this.nextLevel,
    required this.currentPoints,
    required this.pointsToNext,
    required this.progressFraction,
  });
}

class LevelBadgeService {
  LevelBadgeService._();
  static final LevelBadgeService instance = LevelBadgeService._();

  List<LevelsRow>? _cachedLevels;
  bool _isLoading = false;

  static final List<BadgeLevelInfo> fallbackLevels = [
    BadgeLevelInfo(
      name: 'Rookie',
      minPoints: 0,
      maxPoints: 10,
      tooltipDescription: 'New to the game',
      color: Color(0xFF78909C),
      iconData: Icons.sports_golf,
      badgeIconName: 'sports_golf',
    ),
    BadgeLevelInfo(
      name: 'High Handicapper',
      minPoints: 11,
      maxPoints: 15,
      tooltipDescription: 'Learning the Fundamentals',
      color: Color(0xFF2E7D32),
      iconData: Icons.military_tech_rounded,
      badgeIconName: 'military_tech',
    ),
    BadgeLevelInfo(
      name: 'Club Golfer',
      minPoints: 16,
      maxPoints: 50,
      tooltipDescription: 'Developing Consistency',
      color: Color(0xFF1976D2),
      iconData: Icons.workspace_premium_rounded,
      badgeIconName: 'workspace_premium',
    ),
    BadgeLevelInfo(
      name: 'Low Handicapper',
      minPoints: 51,
      maxPoints: 100,
      tooltipDescription: 'Demonstrating Strong Ability',
      color: Color(0xFF7B1FA2),
      iconData: Icons.stars_rounded,
      badgeIconName: 'stars',
    ),
    BadgeLevelInfo(
      name: 'Scratch Golfer',
      minPoints: 101,
      maxPoints: 150,
      tooltipDescription: 'Highly skilled and experienced',
      color: Color(0xFFE65100),
      iconData: Icons.shield_rounded,
      badgeIconName: 'shield',
    ),
    BadgeLevelInfo(
      name: 'Tour Pro',
      minPoints: 151,
      maxPoints: null,
      tooltipDescription: 'Elite-level expertise',
      color: Color(0xFFC2185B),
      iconData: Icons.emoji_events_rounded,
      badgeIconName: 'emoji_events',
    ),
  ];

  Future<void> init() async {
    await fetchLevels();
  }

  Future<List<LevelsRow>> fetchLevels({bool forceRefresh = false}) async {
    if (_cachedLevels != null && !forceRefresh) {
      return _cachedLevels!;
    }
    if (_isLoading) {
      return _cachedLevels ?? [];
    }
    _isLoading = true;
    try {
      final rows = await LevelsTable().queryRows(
        queryFn: (q) => q.order('sort_order'),
      );
      if (rows.isNotEmpty) {
        _cachedLevels = rows;
      }
    } catch (e) {
      debugPrint('LevelBadgeService: Error fetching levels from Supabase: $e');
    } finally {
      _isLoading = false;
    }
    return _cachedLevels ?? [];
  }

  BadgeLevelInfo getLevelForPoints(int points) {
    if (_cachedLevels != null && _cachedLevels!.isNotEmpty) {
      for (final row in _cachedLevels!) {
        final min = row.minPoints;
        final max = row.maxPoints;
        if (points >= min && (max == null || points <= max)) {
          return _mapRowToInfo(row);
        }
      }
      // If above all defined ranges, return highest sort order
      return _mapRowToInfo(_cachedLevels!.last);
    }

    // Fallback logic
    for (final info in fallbackLevels) {
      if (points >= info.minPoints &&
          (info.maxPoints == null || points <= info.maxPoints!)) {
        return info;
      }
    }
    return fallbackLevels.last;
  }

  LevelProgress getProgress(int points) {
    final current = getLevelForPoints(points);
    final allLevels = _getAllLevels();
    final currentIndex = allLevels.indexWhere((l) => l.name == current.name);

    if (currentIndex == -1 || currentIndex == allLevels.length - 1) {
      // Top level
      return LevelProgress(
        currentLevel: current,
        nextLevel: null,
        currentPoints: points,
        pointsToNext: 0,
        progressFraction: 1.0,
      );
    }

    final next = allLevels[currentIndex + 1];
    final tierSpan = (next.minPoints - current.minPoints).clamp(1, 999999);
    final pointsIntoTier = (points - current.minPoints).clamp(0, tierSpan);
    final pointsNeeded = (next.minPoints - points).clamp(0, 999999);
    final fraction = (pointsIntoTier / tierSpan).clamp(0.0, 1.0);

    return LevelProgress(
      currentLevel: current,
      nextLevel: next,
      currentPoints: points,
      pointsToNext: pointsNeeded,
      progressFraction: fraction,
    );
  }

  List<BadgeLevelInfo> _getAllLevels() {
    if (_cachedLevels != null && _cachedLevels!.isNotEmpty) {
      return _cachedLevels!.map(_mapRowToInfo).toList();
    }
    return fallbackLevels;
  }

  BadgeLevelInfo _mapRowToInfo(LevelsRow row) {
    return BadgeLevelInfo(
      name: row.name,
      minPoints: row.minPoints,
      maxPoints: row.maxPoints,
      tooltipDescription: row.tooltipDescription.isNotEmpty
          ? row.tooltipDescription
          : 'Golfer Badge',
      color: _parseColor(row.colorHex),
      iconData: _mapIcon(row.badgeIcon),
      badgeIconName: row.badgeIcon,
    );
  }

  Color _parseColor(String? hexString) {
    if (hexString == null || hexString.isEmpty) {
      return Color(0xFF1D6F42);
    }
    try {
      final buffer = StringBuffer();
      if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
      buffer.write(hexString.replaceFirst('#', ''));
      return Color(int.parse(buffer.toString(), radix: 16));
    } catch (_) {
      return Color(0xFF1D6F42);
    }
  }

  IconData _mapIcon(String? iconName) {
    switch (iconName?.toLowerCase()) {
      case 'sports_golf':
        return Icons.sports_golf;
      case 'military_tech':
        return Icons.military_tech_rounded;
      case 'workspace_premium':
        return Icons.workspace_premium_rounded;
      case 'stars':
        return Icons.stars_rounded;
      case 'shield':
        return Icons.shield_rounded;
      case 'emoji_events':
        return Icons.emoji_events_rounded;
      default:
        return Icons.military_tech_rounded;
    }
  }
}
