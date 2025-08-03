import 'package:flutter/material.dart';
import '../../core/services/auto_diagnostic_service.dart';
import '../../core/services/network_diagnostic_service.dart';
import '../widgets/performance/performance_dashboard.dart';

class SmartHelpCenterPage extends StatefulWidget {
  const SmartHelpCenterPage({super.key});

  @override
  State<SmartHelpCenterPage> createState() => _SmartHelpCenterPageState();
}

class _SmartHelpCenterPageState extends State<SmartHelpCenterPage>
    with TickerProviderStateMixin {
  late AutoDiagnosticService _autoDiagnosticService;
  // TODO: Replace with Isar-based performance monitoring
  // late PerformanceMonitorService _performanceService;

  AutoDiagnosticResult? _lastDiagnosticResult;
  bool _isDiagnosticRunning = false;
  String _currentProgress = '';

  late AnimationController _progressController;
  // late Animation<double> _progressAnimation;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _initializeServices();
    _setupAnimations();
  }

  void _initializeServices() async {
    // Initialize services (in real app, these would come from dependency injection)
    final networkService = NetworkDiagnosticService();
    // TODO: Replace with Isar-based performance monitoring
    // final prefs = await SharedPreferences.getInstance();

    // _performanceService = PerformanceMonitorService(prefs: prefs);
    _autoDiagnosticService = AutoDiagnosticService(
      networkService: networkService,
      // performanceService: _performanceService,
    );

    // Set up callbacks
    _autoDiagnosticService.onProgressUpdate = (progress) {
      setState(() {
        _currentProgress = progress;
      });
    };

    _autoDiagnosticService.onDiagnosticComplete = (result) {
      setState(() {
        _lastDiagnosticResult = result;
        _isDiagnosticRunning = false;
      });
      _stopProgressAnimation();
    };

    _autoDiagnosticService.onError = (error) {
      setState(() {
        _isDiagnosticRunning = false;
      });
      _stopProgressAnimation();
      _showErrorSnackBar(error);
    };
  }

  void _setupAnimations() {
    _progressController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    // _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
    //   CurvedAnimation(parent: _progressController, curve: Curves.easeInOut),
    // );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  void _startProgressAnimation() {
    _progressController.repeat();
    _pulseController.repeat(reverse: true);
  }

  void _stopProgressAnimation() {
    _progressController.stop();
    _pulseController.stop();
  }

  Future<void> _runSmartDiagnostic() async {
    setState(() {
      _isDiagnosticRunning = true;
      _currentProgress = 'Initializing...';
    });

    _startProgressAnimation();

    try {
      await _autoDiagnosticService.runManualDiagnostic();
    } catch (e) {
      setState(() {
        _isDiagnosticRunning = false;
      });
      _stopProgressAnimation();
      _showErrorSnackBar('Diagnostic failed: ${e.toString()}');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Help Center'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDiagnosticSection(),
            const SizedBox(height: 24),
            if (_lastDiagnosticResult != null) ...[
              _buildResultsSection(),
              const SizedBox(height: 24),
            ],
            _buildTroubleshootingSection(),
            const SizedBox(height: 24),
            _buildPerformanceHistorySection(),
            const SizedBox(height: 24),
            _buildProviderContactSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildDiagnosticSection() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.psychology,
                  color: Theme.of(context).colorScheme.primary,
                  size: 28,
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Smart Diagnostic',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Run a comprehensive network and performance analysis to identify and resolve streaming issues.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            if (_isDiagnosticRunning) ...[
              _buildProgressIndicator(),
              const SizedBox(height: 16),
            ],
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isDiagnosticRunning ? null : _runSmartDiagnostic,
                icon: _isDiagnosticRunning
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Icon(Icons.play_arrow),
                label: Text(
                  _isDiagnosticRunning
                      ? 'Running Diagnostic...'
                      : 'Run Smart Diagnostic',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Column(
      children: [
        AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _pulseAnimation.value,
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.radar, color: Colors.blue, size: 30),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        Text(
          _currentProgress,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          backgroundColor: Colors.grey[300],
          valueColor: AlwaysStoppedAnimation<Color>(
            Theme.of(context).colorScheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildResultsSection() {
    final result = _lastDiagnosticResult!;

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.analytics,
                  color: Theme.of(context).colorScheme.primary,
                  size: 28,
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Last Diagnostic Results',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                Chip(
                  label: Text(
                    result.isAutomatic ? 'Auto' : 'Manual',
                    style: const TextStyle(fontSize: 12),
                  ),
                  backgroundColor: result.isAutomatic
                      ? Colors.orange.withValues(alpha: 0.2)
                      : Colors.blue.withValues(alpha: 0.2),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Completed: ${_formatDateTime(result.timestamp)}',
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            if (result.summary != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _getSummaryColor(result.issues).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _getSummaryColor(
                      result.issues,
                    ).withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _getSummaryIcon(result.issues),
                      color: _getSummaryColor(result.issues),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        result.summary!,
                        style: TextStyle(
                          fontSize: 16,
                          color: _getSummaryColor(result.issues),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
            _buildNetworkMetrics(result.networkResult),
            const SizedBox(height: 20),
            _buildIssuesList(result.issues),
            const SizedBox(height: 20),
            _buildRecommendationsList(result.recommendations),
          ],
        ),
      ),
    );
  }

  Widget _buildNetworkMetrics(NetworkDiagnosticResult networkResult) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Network Metrics',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                'Ping',
                '${networkResult.pingLatency}ms',
                networkResult.pingLatency < 100 ? Colors.green : Colors.orange,
                Icons.speed,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                'Download',
                '${networkResult.downloadSpeed.toStringAsFixed(1)} Mbps',
                networkResult.downloadSpeed > 5.0
                    ? Colors.green
                    : Colors.orange,
                Icons.download,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                'Upload',
                '${networkResult.uploadSpeed.toStringAsFixed(1)} Mbps',
                networkResult.uploadSpeed > 1.0 ? Colors.green : Colors.orange,
                Icons.upload,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricCard(
    String title,
    String value,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIssuesList(List<DiagnosticIssue> issues) {
    if (issues.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.green.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
        ),
        child: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 12),
            Text(
              'No issues detected',
              style: TextStyle(
                fontSize: 16,
                color: Colors.green,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Issues Found',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...issues.map((issue) => _buildIssueCard(issue)),
      ],
    );
  }

  Widget _buildIssueCard(DiagnosticIssue issue) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        leading: Icon(
          _getSeverityIcon(issue.severity),
          color: _getSeverityColor(issue.severity),
        ),
        title: Text(
          issue.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(issue.description, style: const TextStyle(fontSize: 14)),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Solutions:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                ...issue.solutions.map(
                  (solution) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• ', style: TextStyle(fontSize: 16)),
                        Expanded(child: Text(solution)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationsList(
    List<DiagnosticRecommendation> recommendations,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recommendations',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...recommendations.map((rec) => _buildRecommendationCard(rec)),
      ],
    );
  }

  Widget _buildRecommendationCard(DiagnosticRecommendation recommendation) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        leading: Icon(
          recommendation.requiresUserAction ? Icons.touch_app : Icons.info,
          color: recommendation.requiresUserAction
              ? Colors.orange
              : Colors.blue,
        ),
        title: Text(
          recommendation.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(recommendation.description),
            if (recommendation.estimatedTime != null)
              Text(
                'Estimated time: ${recommendation.estimatedTime}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Steps:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                ...recommendation.steps.asMap().entries.map((entry) {
                  final index = entry.key;
                  final step = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(step)),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTroubleshootingSection() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.help_outline,
                  color: Theme.of(context).colorScheme.primary,
                  size: 28,
                ),
                const SizedBox(width: 12),
                const Text(
                  'Troubleshooting Guides',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildTroubleshootingItem(
              'Buffering Issues',
              'Stream keeps buffering or loading',
              [
                'Check your internet connection speed',
                'Try reducing video quality',
                'Close other applications using internet',
                'Restart your router',
                'Contact your ISP if problems persist',
              ],
              Icons.slow_motion_video,
            ),
            const SizedBox(height: 12),
            _buildTroubleshootingItem(
              'Stream Won\'t Start',
              'Channel fails to load or play',
              [
                'Check if the channel is available',
                'Try switching to a different channel',
                'Restart the application',
                'Check your IPTV provider status',
                'Contact your provider for support',
              ],
              Icons.play_circle_outline,
            ),
            const SizedBox(height: 12),
            _buildTroubleshootingItem(
              'Poor Video Quality',
              'Video appears blurry or pixelated',
              [
                'Check your internet speed',
                'Try a different video quality setting',
                'Move closer to your Wi-Fi router',
                'Use a wired connection if possible',
                'Upgrade your internet plan',
              ],
              Icons.high_quality,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTroubleshootingItem(
    String title,
    String description,
    List<String> steps,
    IconData icon,
  ) {
    return ExpansionTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(description),
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Solution Steps:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              ...steps.asMap().entries.map((entry) {
                final index = entry.key;
                final step = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(step)),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPerformanceHistorySection() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.history,
                  color: Theme.of(context).colorScheme.primary,
                  size: 28,
                ),
                const SizedBox(width: 12),
                const Text(
                  'Performance History',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const PerformanceDashboard(),
          ],
        ),
      ),
    );
  }

  Widget _buildProviderContactSection() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.support_agent,
                  color: Theme.of(context).colorScheme.primary,
                  size: 28,
                ),
                const SizedBox(width: 12),
                const Text(
                  'Need More Help?',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'If you\'re still experiencing issues after trying the troubleshooting steps, contact your IPTV provider for additional support.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // In a real app, this would open email or contact form
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Contact feature would open here'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.email),
                    label: const Text('Contact Support'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // In a real app, this would open live chat
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Live chat would open here'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.chat),
                    label: const Text('Live Chat'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Helper methods
  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} at ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  Color _getSummaryColor(List<DiagnosticIssue> issues) {
    if (issues.any((i) => i.severity == IssueSeverity.critical)) {
      return Colors.red;
    } else if (issues.any((i) => i.severity == IssueSeverity.high)) {
      return Colors.orange;
    } else if (issues.any((i) => i.severity == IssueSeverity.medium)) {
      return Colors.yellow[700]!;
    } else {
      return Colors.green;
    }
  }

  IconData _getSummaryIcon(List<DiagnosticIssue> issues) {
    if (issues.any((i) => i.severity == IssueSeverity.critical)) {
      return Icons.error;
    } else if (issues.any((i) => i.severity == IssueSeverity.high)) {
      return Icons.warning;
    } else if (issues.any((i) => i.severity == IssueSeverity.medium)) {
      return Icons.info;
    } else {
      return Icons.check_circle;
    }
  }

  Color _getSeverityColor(IssueSeverity severity) {
    switch (severity) {
      case IssueSeverity.critical:
        return Colors.red;
      case IssueSeverity.high:
        return Colors.orange;
      case IssueSeverity.medium:
        return Colors.yellow[700]!;
      case IssueSeverity.low:
        return Colors.blue;
    }
  }

  IconData _getSeverityIcon(IssueSeverity severity) {
    switch (severity) {
      case IssueSeverity.critical:
        return Icons.error;
      case IssueSeverity.high:
        return Icons.warning;
      case IssueSeverity.medium:
        return Icons.info;
      case IssueSeverity.low:
        return Icons.help;
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    _pulseController.dispose();
    _autoDiagnosticService.dispose();
    super.dispose();
  }
}
