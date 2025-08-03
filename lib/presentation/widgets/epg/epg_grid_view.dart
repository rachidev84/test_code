import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/epg_program.dart';
import '../../../domain/entities/channel.dart';
import '../../blocs/epg/epg_bloc.dart';
import '../../blocs/epg/epg_event.dart';
import '../../blocs/epg/epg_state.dart';
import 'epg_program_cell.dart';

class EpgGridView extends StatefulWidget {
  final List<Channel> channels;
  final DateTime selectedDate;
  final bool isExpandedMode;
  final String? currentPlayingChannelId;
  final String? currentPlayingProgramId;
  final VoidCallback? onProgramTap;
  final VoidCallback? onProgramLongPress;

  const EpgGridView({
    super.key,
    required this.channels,
    required this.selectedDate,
    this.isExpandedMode = false,
    this.currentPlayingChannelId,
    this.currentPlayingProgramId,
    this.onProgramTap,
    this.onProgramLongPress,
  });

  @override
  State<EpgGridView> createState() => _EpgGridViewState();
}

class _EpgGridViewState extends State<EpgGridView> {
  final ScrollController _horizontalController = ScrollController();
  final ScrollController _verticalController = ScrollController();
  final ScrollController _timeController = ScrollController();

  static const double timeSlotWidth = 120.0;
  static const double channelColumnWidth = 150.0;
  static const double programCellHeight = 80.0;

  @override
  void initState() {
    super.initState();
    _loadEpgData();
  }

  @override
  void didUpdateWidget(EpgGridView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDate != widget.selectedDate ||
        oldWidget.channels != widget.channels) {
      _loadEpgData();
    }
  }

  void _loadEpgData() {
    final epgBloc = context.read<EpgBloc>();
    final channelIds = widget.channels.map((c) => c.id).toList();

    if (widget.isExpandedMode) {
      epgBloc.add(
        RefreshEpgEvent(channelIds: channelIds, date: widget.selectedDate),
      );
    } else {
      // Load EPG for first channel in minimal mode
      if (channelIds.isNotEmpty) {
        epgBloc.add(
          LoadEpgEvent(channelId: channelIds.first, date: widget.selectedDate),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EpgBloc, EpgState>(
      builder: (context, state) {
        if (state is EpgLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is EpgError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 48, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'Failed to load EPG data',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  state.message,
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        if (state is EpgLoaded) {
          return _buildEpgGrid(state);
        }

        return const Center(child: Text('No EPG data available'));
      },
    );
  }

  Widget _buildEpgGrid(EpgLoaded state) {
    return Column(
      children: [
        // Time header
        _buildTimeHeader(),

        // Main grid
        Expanded(
          child: Row(
            children: [
              // Channel column
              _buildChannelColumn(state),

              // Program grid
              Expanded(child: _buildProgramGrid(state)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimeHeader() {
    final timeSlots = _generateTimeSlots();

    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
      ),
      child: ListView.builder(
        controller: _timeController,
        scrollDirection: Axis.horizontal,
        itemCount: timeSlots.length,
        itemBuilder: (context, index) {
          final timeSlot = timeSlots[index];
          final isCurrentTime = _isCurrentTimeSlot(timeSlot);

          return Container(
            width: timeSlotWidth,
            decoration: BoxDecoration(
              border: Border(right: BorderSide(color: Colors.grey[300]!)),
            ),
            child: Stack(
              children: [
                Center(
                  child: Text(
                    _formatTimeSlot(timeSlot),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (isCurrentTime)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: Container(height: 2, color: Colors.red),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildChannelColumn(EpgLoaded state) {
    return Container(
      width: channelColumnWidth,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(right: BorderSide(color: Colors.grey[300]!)),
      ),
      child: ListView.builder(
        controller: _verticalController,
        itemCount: widget.channels.length,
        itemBuilder: (context, index) {
          final channel = widget.channels[index];
          final isCurrentChannel = channel.id == widget.currentPlayingChannelId;

          return Container(
            height: programCellHeight,
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
              color: isCurrentChannel
                  ? Colors.green.withValues(alpha: 0.1)
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  // Channel logo
                  if (channel.logoUrl != null)
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        image: DecorationImage(
                          image: NetworkImage(channel.logoUrl!),
                          fit: BoxFit.cover,
                        ),
                      ),
                    )
                  else
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Icon(Icons.tv, size: 16, color: Colors.grey[600]),
                    ),

                  const SizedBox(width: 8),

                  // Channel name
                  Expanded(
                    child: Text(
                      channel.name,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: isCurrentChannel
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProgramGrid(EpgLoaded state) {
    final timeSlots = _generateTimeSlots();

    return SingleChildScrollView(
      controller: _verticalController,
      child: SingleChildScrollView(
        controller: _horizontalController,
        scrollDirection: Axis.horizontal,
        child: Column(
          children: widget.channels.map((channel) {
            return _buildChannelRow(channel, state, timeSlots);
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildChannelRow(
    Channel channel,
    EpgLoaded state,
    List<DateTime> timeSlots,
  ) {
    final channelPrograms = state.getProgramsForChannel(channel.id);

    return Container(
      height: programCellHeight,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Row(
        children: timeSlots.map((timeSlot) {
          final program = _findProgramInTimeSlot(channelPrograms, timeSlot);

          if (program != null) {
            final hasReminder = state.hasReminder(program.id);
            final isCurrentlyPlaying = state.isCurrentlyPlaying(program.id);

            return EpgProgramCell(
              program: program,
              hasReminder: hasReminder,
              isCurrentlyPlaying: isCurrentlyPlaying,
              width: _calculateProgramWidth(program),
              height: programCellHeight,
              onTap: widget.onProgramTap,
              onLongPress: widget.onProgramLongPress,
            );
          } else {
            return Container(
              width: timeSlotWidth,
              decoration: BoxDecoration(
                border: Border(right: BorderSide(color: Colors.grey[300]!)),
              ),
            );
          }
        }).toList(),
      ),
    );
  }

  EpgProgram? _findProgramInTimeSlot(
    List<EpgProgram> programs,
    DateTime timeSlot,
  ) {
    try {
      return programs.firstWhere(
        (program) => program.startTime.hour == timeSlot.hour,
      );
    } catch (e) {
      return null;
    }
  }

  double _calculateProgramWidth(EpgProgram program) {
    final duration = program.endTime.difference(program.startTime);
    final hours = duration.inHours + (duration.inMinutes % 60) / 60.0;
    return hours * timeSlotWidth;
  }

  List<DateTime> _generateTimeSlots() {
    final slots = <DateTime>[];
    final startHour = 0;
    final endHour = 24;

    for (int hour = startHour; hour < endHour; hour++) {
      slots.add(
        DateTime(
          widget.selectedDate.year,
          widget.selectedDate.month,
          widget.selectedDate.day,
          hour,
        ),
      );
    }

    return slots;
  }

  String _formatTimeSlot(DateTime timeSlot) {
    return '${timeSlot.hour.toString().padLeft(2, '0')}:00';
  }

  bool _isCurrentTimeSlot(DateTime timeSlot) {
    final now = DateTime.now();
    return timeSlot.hour == now.hour &&
        timeSlot.day == now.day &&
        timeSlot.month == now.month &&
        timeSlot.year == now.year;
  }

  @override
  void dispose() {
    _horizontalController.dispose();
    _verticalController.dispose();
    _timeController.dispose();
    super.dispose();
  }
}
