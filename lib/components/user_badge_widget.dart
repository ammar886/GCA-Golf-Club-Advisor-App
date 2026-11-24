import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../flutter_flow/flutter_flow_theme.dart';
import '../services/level_badge_service.dart';

enum BadgeDisplayMode { compact, expanded, pillOnly }

class UserBadgeWidget extends StatelessWidget {
  const UserBadgeWidget({
    super.key,
    required this.points,
    this.mode = BadgeDisplayMode.compact,
    this.onTap,
  });

  final int points;
  final BadgeDisplayMode mode;
  final VoidCallback? onTap;

  void _showBadgeInfo(BuildContext context, BadgeLevelInfo level) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (bottomSheetContext) {
        final progress = LevelBadgeService.instance.getProgress(points);
        return Container(
          decoration: BoxDecoration(
            color: FlutterFlowTheme.of(context).secondaryBackground,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24.0),
              topRight: Radius.circular(24.0),
            ),
          ),
          padding: EdgeInsets.fromLTRB(24.0, 16.0, 24.0, 32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Grab handle
              Container(
                width: 40.0,
                height: 4.0,
                decoration: BoxDecoration(
                  color: FlutterFlowTheme.of(context).alternate,
                  borderRadius: BorderRadius.circular(2.0),
                ),
              ),
              SizedBox(height: 20.0),

              // Badge Icon Circle
              Container(
                width: 72.0,
                height: 72.0,
                decoration: BoxDecoration(
                  color: level.color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: level.color.withValues(alpha: 0.4),
                    width: 2.0,
                  ),
                ),
                child: Icon(
                  level.iconData,
                  color: level.color,
                  size: 38.0,
                ),
              ),
              SizedBox(height: 16.0),

              // Level Name
              Text(
                level.name,
                style: FlutterFlowTheme.of(context).headlineSmall.override(
                      font: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                      ),
                      letterSpacing: 0.0,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              SizedBox(height: 6.0),

              // Tooltip description
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                decoration: BoxDecoration(
                  color: FlutterFlowTheme.of(context).primaryBackground,
                  borderRadius: BorderRadius.circular(12.0),
                  border: Border.all(
                    color: FlutterFlowTheme.of(context).alternate,
                  ),
                ),
                child: Text(
                  '${level.name}: ${level.tooltipDescription}',
                  textAlign: TextAlign.center,
                  style: FlutterFlowTheme.of(context).bodyMedium.override(
                        font: GoogleFonts.inter(
                          fontWeight: FontWeight.w600,
                        ),
                        color: FlutterFlowTheme.of(context).primaryText,
                        fontSize: 14.0,
                        letterSpacing: 0.0,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              SizedBox(height: 20.0),

              // Current Points & Range
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.star_rounded,
                    color: level.color,
                    size: 20.0,
                  ),
                  SizedBox(width: 6.0),
                  Text(
                    '$points Total Review Points',
                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                          font: GoogleFonts.inter(
                            fontWeight: FontWeight.w700,
                          ),
                          letterSpacing: 0.0,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
              SizedBox(height: 8.0),
              Text(
                level.isTopLevel
                    ? 'Threshold: ${level.minPoints}+ points (Top Level Golfer)'
                    : 'Threshold: ${level.minPoints} – ${level.maxPoints} points',
                style: FlutterFlowTheme.of(context).labelMedium.override(
                      font: GoogleFonts.inter(),
                      color: FlutterFlowTheme.of(context).secondaryText,
                      letterSpacing: 0.0,
                    ),
              ),
              SizedBox(height: 20.0),

              // Progress toward next level
              if (progress.nextLevel != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.0),
                  child: LinearProgressIndicator(
                    value: progress.progressFraction,
                    minHeight: 10.0,
                    backgroundColor: FlutterFlowTheme.of(context).alternate,
                    valueColor: AlwaysStoppedAnimation<Color>(level.color),
                  ),
                ),
                SizedBox(height: 8.0),
                Text(
                  '${progress.pointsToNext} more review ${progress.pointsToNext == 1 ? 'point' : 'points'} to reach ${progress.nextLevel!.name}',
                  style: FlutterFlowTheme.of(context).bodySmall.override(
                        font: GoogleFonts.inter(),
                        color: FlutterFlowTheme.of(context).secondaryText,
                        letterSpacing: 0.0,
                      ),
                ),
              ],
              SizedBox(height: 24.0),

              // Close button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(bottomSheetContext),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: level.color,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(vertical: 14.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                  ),
                  child: Text(
                    'Got It',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14.0,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final level = LevelBadgeService.instance.getLevelForPoints(points);

    if (mode == BadgeDisplayMode.expanded) {
      final progress = LevelBadgeService.instance.getProgress(points);
      return InkWell(
        onTap: () {
          if (onTap != null) {
            onTap!();
          } else {
            _showBadgeInfo(context, level);
          }
        },
        borderRadius: BorderRadius.circular(16.0),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: level.color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(
              color: level.color.withValues(alpha: 0.3),
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44.0,
                    height: 44.0,
                    decoration: BoxDecoration(
                      color: level.color.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      level.iconData,
                      color: level.color,
                      size: 24.0,
                    ),
                  ),
                  SizedBox(width: 12.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'GOLFER RANK',
                          style:
                              FlutterFlowTheme.of(context).labelSmall.override(
                                    font: GoogleFonts.inter(
                                      fontWeight: FontWeight.w600,
                                    ),
                                    color: level.color,
                                    fontSize: 10.0,
                                    letterSpacing: 0.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                        SizedBox(height: 2.0),
                        Row(
                          children: [
                            Text(
                              level.name,
                              style: FlutterFlowTheme.of(context)
                                  .titleMedium
                                  .override(
                                    font: GoogleFonts.plusJakartaSans(
                                      fontWeight: FontWeight.bold,
                                    ),
                                    fontSize: 16.0,
                                    letterSpacing: 0.0,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            SizedBox(width: 6.0),
                            Icon(
                              Icons.info_outline_rounded,
                              size: 16.0,
                              color: FlutterFlowTheme.of(context).secondaryText,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$points',
                        style:
                            FlutterFlowTheme.of(context).headlineSmall.override(
                                  font: GoogleFonts.inter(
                                    fontWeight: FontWeight.w800,
                                  ),
                                  color: level.color,
                                  fontSize: 22.0,
                                  letterSpacing: 0.0,
                                  fontWeight: FontWeight.w800,
                                ),
                      ),
                      Text(
                        'Points',
                        style:
                            FlutterFlowTheme.of(context).labelSmall.override(
                                  font: GoogleFonts.inter(),
                                  color: FlutterFlowTheme.of(context)
                                      .secondaryText,
                                  fontSize: 10.0,
                                  letterSpacing: 0.0,
                                ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 12.0),
              Text(
                '${level.name}: ${level.tooltipDescription}',
                style: FlutterFlowTheme.of(context).bodySmall.override(
                      font: GoogleFonts.inter(),
                      color: FlutterFlowTheme.of(context).secondaryText,
                      letterSpacing: 0.0,
                    ),
              ),
              if (progress.nextLevel != null) ...[
                SizedBox(height: 10.0),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4.0),
                  child: LinearProgressIndicator(
                    value: progress.progressFraction,
                    minHeight: 6.0,
                    backgroundColor: FlutterFlowTheme.of(context).alternate,
                    valueColor: AlwaysStoppedAnimation<Color>(level.color),
                  ),
                ),
                SizedBox(height: 6.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${progress.currentPoints} pts',
                      style: FlutterFlowTheme.of(context).labelSmall.override(
                            font: GoogleFonts.inter(),
                            color: FlutterFlowTheme.of(context).secondaryText,
                            fontSize: 10.0,
                            letterSpacing: 0.0,
                          ),
                    ),
                    Text(
                      'Next: ${progress.nextLevel!.name} (${progress.pointsToNext} pts left)',
                      style: FlutterFlowTheme.of(context).labelSmall.override(
                            font: GoogleFonts.inter(
                              fontWeight: FontWeight.w600,
                            ),
                            color: level.color,
                            fontSize: 10.0,
                            letterSpacing: 0.0,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      );
    }

    // Compact mode (for reviews)
    final chip = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          if (onTap != null) {
            onTap!();
          } else {
            _showBadgeInfo(context, level);
          }
        },
        borderRadius: BorderRadius.circular(20.0),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
          decoration: BoxDecoration(
            color: level.color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20.0),
            border: Border.all(
              color: level.color.withValues(alpha: 0.4),
              width: 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                level.iconData,
                color: level.color,
                size: 13.0,
              ),
              SizedBox(width: 4.0),
              Text(
                level.name,
                style: FlutterFlowTheme.of(context).labelSmall.override(
                      font: GoogleFonts.inter(
                        fontWeight: FontWeight.w700,
                      ),
                      color: level.color,
                      fontSize: 11.0,
                      letterSpacing: 0.0,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ),
      ),
    );

    return Tooltip(
      message: '${level.name}: ${level.tooltipDescription}',
      triggerMode: TooltipTriggerMode.tap,
      preferBelow: false,
      textStyle: GoogleFonts.inter(
        color: Colors.white,
        fontSize: 12.0,
        fontWeight: FontWeight.w600,
      ),
      decoration: BoxDecoration(
        color: Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: chip,
    );
  }
}
