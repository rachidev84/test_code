import 'package:flutter/material.dart';
import '../../../domain/entities/epg_program.dart';

class EpgProgramCell extends StatelessWidget {
  final EpgProgram program;
  final bool hasReminder;
  final bool isCurrentlyPlaying;
  final bool isSelected;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double width;
  final double height;

  const EpgProgramCell({
    super.key,
    required this.program,
    required this.hasReminder,
    required this.isCurrentlyPlaying,
    this.isSelected = false,
    this.onTap,
    this.onLongPress,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: _getBackgroundColor(theme),
          borderRadius: BorderRadius.circular(8),
          border: isSelected
              ? Border.all(color: theme.primaryColor, width: 2)
              : null,
          boxShadow: hasReminder
              ? [
                  BoxShadow(
                    color: Colors.blue.withValues(alpha: 0.3),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Stack(
          children: [
            // Main content
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Program title
                  Expanded(
                    flex: 2,
                    child: Text(
                      program.title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  const SizedBox(height: 4),

                  // Time range
                  Text(
                    _formatTimeRange(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),

                  const SizedBox(height: 2),

                  // Duration badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      _formatDuration(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 9,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),

                  // Description (if available)
                  if (program.description != null &&
                      program.description!.isNotEmpty)
                    Expanded(
                      flex: 1,
                      child: Text(
                        program.description!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 9,
                          color: Colors.grey[600],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ),

            // Visual indicators (top right corner)
            Positioned(
              top: 4,
              right: 4,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Reminder indicator
                  if (hasReminder)
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.notifications,
                        color: Colors.white,
                        size: 8,
                      ),
                    ),

                  const SizedBox(width: 2),

                  // Catchup indicator
                  if (program.hasArchive)
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.orange,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.replay,
                        color: Colors.white,
                        size: 8,
                      ),
                    ),
                ],
              ),
            ),

            // Currently playing indicator (top right corner)
            if (isCurrentlyPlaying)
              Positioned(
                top: 4,
                right: hasReminder || program.hasArchive ? 20 : 4,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Get background color based on program state
  Color _getBackgroundColor(ThemeData theme) {
    if (isCurrentlyPlaying) {
      return Colors.green.withValues(alpha: 0.25);
    } else if (hasReminder) {
      return Colors.blue.withValues(alpha: 0.15);
    } else {
      return theme.cardColor;
    }
  }

  /// Format time range as "12:00 - 13:00"
  String _formatTimeRange() {
    final startTime = program.startTime;
    final endTime = program.endTime;

    final startFormat =
        '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}';
    final endFormat =
        '${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}';

    return '$startFormat - $endFormat';
  }

  /// Format duration as "90min"
  String _formatDuration() {
    final duration = program.endTime.difference(program.startTime);
    final minutes = duration.inMinutes;

    if (minutes >= 60) {
      final hours = minutes ~/ 60;
      final remainingMinutes = minutes % 60;
      return remainingMinutes > 0
          ? '${hours}h${remainingMinutes}m'
          : '${hours}h';
    } else {
      return '${minutes}min';
    }
  }
}
