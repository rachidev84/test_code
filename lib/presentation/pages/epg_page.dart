import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/epg/epg_bloc.dart';
import '../blocs/epg/epg_event.dart';
import '../blocs/epg/epg_state.dart';
import '../../domain/entities/epg_program.dart';

class EpgPage extends StatefulWidget {
  const EpgPage({super.key});

  @override
  State<EpgPage> createState() => _EpgPageState();
}

class _EpgPageState extends State<EpgPage> {
  DateTime _selectedDate = DateTime.now();
  String _selectedChannelId = 'all'; // Default to show all channels

  @override
  void initState() {
    super.initState();
    // Load EPG data for today with a default channel
    context.read<EpgBloc>().add(
      LoadEpgEvent(channelId: 'default', date: _selectedDate),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Electronic Program Guide'),
        backgroundColor: Colors.blue[900],
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: _selectDate,
            tooltip: 'Select Date',
          ),
        ],
      ),
      body: BlocBuilder<EpgBloc, EpgState>(
        builder: (context, state) {
          if (state is EpgLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Loading EPG data...',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            );
          }

          if (state is EpgError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                  const SizedBox(height: 16),
                  Text(
                    'Failed to load EPG',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.message,
                    style: TextStyle(color: Colors.grey[400]),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<EpgBloc>().add(
                        LoadEpgEvent(channelId: 'default', date: _selectedDate),
                      );
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is EpgLoaded) {
            if (state.channelPrograms.isEmpty) {
              return _buildEmptyEpgState();
            }

            return _buildEpgContent(state);
          }

          return _buildEmptyState();
        },
      ),
    );
  }

  Widget _buildEmptyEpgState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.schedule, size: 80, color: Colors.blue[300]),
          const SizedBox(height: 24),
          Text(
            'No EPG Data Available',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'EPG data is not available for the selected date',
            style: TextStyle(fontSize: 16, color: Colors.blue[200]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () {
              context.read<EpgBloc>().add(
                LoadEpgEvent(channelId: 'default', date: DateTime.now()),
              );
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Load Today\'s EPG'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[600],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEpgContent(EpgLoaded state) {
    final allPrograms = <EpgProgram>[];
    state.channelPrograms.values.forEach(allPrograms.addAll);

    return Column(
      children: [
        // Date selector
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, color: Colors.white),
                onPressed: () {
                  setState(() {
                    _selectedDate = _selectedDate.subtract(
                      const Duration(days: 1),
                    );
                  });
                  context.read<EpgBloc>().add(
                    LoadEpgEvent(channelId: 'default', date: _selectedDate),
                  );
                },
              ),
              Expanded(
                child: Center(
                  child: Text(
                    _formatDate(_selectedDate),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right, color: Colors.white),
                onPressed: () {
                  setState(() {
                    _selectedDate = _selectedDate.add(const Duration(days: 1));
                  });
                  context.read<EpgBloc>().add(
                    LoadEpgEvent(channelId: 'default', date: _selectedDate),
                  );
                },
              ),
            ],
          ),
        ),

        // Channel selector
        if (state.channelIds.length > 1)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButtonFormField<String>(
              value: _selectedChannelId,
              decoration: InputDecoration(
                labelText: 'Select Channel',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.white.withOpacity(0.1),
              ),
              dropdownColor: Colors.grey[900],
              style: const TextStyle(color: Colors.white),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() {
                    _selectedChannelId = newValue;
                  });
                }
              },
              items: [
                const DropdownMenuItem<String>(
                  value: 'all',
                  child: Text(
                    'All Channels',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
                ...state.channelIds.map<DropdownMenuItem<String>>((channelId) {
                  return DropdownMenuItem<String>(
                    value: channelId,
                    child: Text(
                      'Channel $channelId',
                      style: const TextStyle(color: Colors.white),
                    ),
                  );
                }).toList(),
              ],
            ),
          ),

        // EPG Programs List
        Expanded(child: _buildProgramsList(state)),
      ],
    );
  }

  Widget _buildProgramsList(EpgLoaded state) {
    List<EpgProgram> programsToShow;

    if (_selectedChannelId == 'all') {
      programsToShow = <EpgProgram>[];
      state.channelPrograms.values.forEach(programsToShow.addAll);
    } else {
      programsToShow = state.getProgramsForChannel(_selectedChannelId);
    }

    if (programsToShow.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.tv_off, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No programs found',
              style: TextStyle(fontSize: 18, color: Colors.grey[400]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: programsToShow.length,
      itemBuilder: (context, index) {
        final program = programsToShow[index];
        final hasReminder = state.hasReminder(program.id);
        final isPlaying = state.isCurrentlyPlaying(program.id);

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          color: isPlaying
              ? Colors.green.withOpacity(0.25)
              : hasReminder
              ? Colors.blue.withOpacity(0.15)
              : Colors.white.withOpacity(0.1),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.blue[700],
              child: Icon(
                isPlaying ? Icons.play_arrow : Icons.schedule,
                color: Colors.white,
                size: 20,
              ),
            ),
            title: Text(
              program.title ?? 'Unknown Program',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (program.description != null)
                  Text(
                    program.description!,
                    style: TextStyle(color: Colors.blue[200]),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: 4),
                Text(
                  '${_formatTime(program.startTime)} - ${_formatTime(program.endTime)}',
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (hasReminder)
                  Icon(
                    Icons.notifications_active,
                    color: Colors.blue[300],
                    size: 20,
                  ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.info_outline, color: Colors.white),
                  onPressed: () => _showProgramDetails(program),
                ),
              ],
            ),
            onTap: () => _showProgramDetails(program),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.schedule, size: 80, color: Colors.blue[300]),
          const SizedBox(height: 24),
          Text(
            'Electronic Program Guide',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'View TV schedules and program information',
            style: TextStyle(fontSize: 16, color: Colors.blue[200]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () {
              context.read<EpgBloc>().add(
                LoadEpgEvent(channelId: 'default', date: DateTime.now()),
              );
            },
            icon: const Icon(Icons.schedule),
            label: const Text('Load EPG'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[600],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  void _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 7)),
      lastDate: DateTime.now().add(const Duration(days: 7)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: Colors.blue[600]!,
              onPrimary: Colors.white,
              surface: Colors.grey[900]!,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      context.read<EpgBloc>().add(
        LoadEpgEvent(channelId: 'default', date: _selectedDate),
      );
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return 'Today';
    }
    final yesterday = now.subtract(const Duration(days: 1));
    if (date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day) {
      return 'Yesterday';
    }
    final tomorrow = now.add(const Duration(days: 1));
    if (date.year == tomorrow.year &&
        date.month == tomorrow.month &&
        date.day == tomorrow.day) {
      return 'Tomorrow';
    }
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatTime(DateTime? time) {
    if (time == null) return '--:--';
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  void _showProgramDetails(EpgProgram program) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(program.title ?? 'Program Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (program.description != null) ...[
              const Text(
                'Description:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(program.description!),
              const SizedBox(height: 16),
            ],
            if (program.startTime != null) ...[
              const Text(
                'Start Time:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(_formatTime(program.startTime)),
              const SizedBox(height: 8),
            ],
            if (program.endTime != null) ...[
              const Text(
                'End Time:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(_formatTime(program.endTime)),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
