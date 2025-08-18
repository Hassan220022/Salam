import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

class PerformanceMonitor {
  static final PerformanceMonitor _instance = PerformanceMonitor._internal();
  factory PerformanceMonitor() => _instance;
  PerformanceMonitor._internal();

  final Map<String, Stopwatch> _timers = {};
  final Map<String, List<double>> _metrics = {};
  bool _isMonitoring = false;

  /// Start monitoring performance
  void startMonitoring() {
    if (!kDebugMode) return;
    _isMonitoring = true;
    _setupFrameCallback();
  }

  /// Stop monitoring performance
  void stopMonitoring() {
    _isMonitoring = false;
  }

  /// Start timing an operation
  void startTimer(String operation) {
    if (!_isMonitoring || !kDebugMode) return;
    _timers[operation] = Stopwatch()..start();
  }

  /// End timing an operation and record the duration
  Duration? endTimer(String operation) {
    if (!_isMonitoring || !kDebugMode) return null;
    
    final stopwatch = _timers[operation];
    if (stopwatch == null) return null;
    
    stopwatch.stop();
    final duration = stopwatch.elapsed;
    
    // Record metric
    _metrics[operation] ??= [];
    _metrics[operation]!.add(duration.inMicroseconds / 1000.0); // Convert to milliseconds
    
    // Keep only last 100 measurements
    if (_metrics[operation]!.length > 100) {
      _metrics[operation]!.removeAt(0);
    }
    
    _timers.remove(operation);
    
    if (kDebugMode) {
      debugPrint('[Performance] $operation: ${duration.inMilliseconds}ms');
    }
    
    return duration;
  }

  /// Get average duration for an operation
  double? getAverageDuration(String operation) {
    final measurements = _metrics[operation];
    if (measurements == null || measurements.isEmpty) return null;
    
    final sum = measurements.reduce((a, b) => a + b);
    return sum / measurements.length;
  }

  /// Get performance report
  Map<String, Map<String, dynamic>> getPerformanceReport() {
    final report = <String, Map<String, dynamic>>{};
    
    for (final entry in _metrics.entries) {
      final measurements = entry.value;
      if (measurements.isEmpty) continue;
      
      measurements.sort();
      final average = measurements.reduce((a, b) => a + b) / measurements.length;
      final median = measurements[measurements.length ~/ 2];
      final p95 = measurements[(measurements.length * 0.95).floor()];
      
      report[entry.key] = {
        'average': average.toStringAsFixed(2),
        'median': median.toStringAsFixed(2),
        'p95': p95.toStringAsFixed(2),
        'samples': measurements.length,
      };
    }
    
    return report;
  }

  /// Setup frame callback to monitor frame rendering
  void _setupFrameCallback() {
    if (!_isMonitoring) return;
    
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (_isMonitoring) {
        _setupFrameCallback();
      }
    });
  }

  /// Clear all metrics
  void clearMetrics() {
    _timers.clear();
    _metrics.clear();
  }
}

/// Widget to measure build performance
class PerformanceWidget extends StatefulWidget {
  final String name;
  final Widget child;

  const PerformanceWidget({
    Key? key,
    required this.name,
    required this.child,
  }) : super(key: key);

  @override
  State<PerformanceWidget> createState() => _PerformanceWidgetState();
}

class _PerformanceWidgetState extends State<PerformanceWidget> {
  final _monitor = PerformanceMonitor();

  @override
  Widget build(BuildContext context) {
    _monitor.startTimer('build_${widget.name}');
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _monitor.endTimer('build_${widget.name}');
    });
    
    return widget.child;
  }
}

/// Debouncer for search and other frequent operations
class Debouncer {
  final Duration delay;
  Timer? _timer;

  Debouncer({required this.delay});

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  void cancel() {
    _timer?.cancel();
  }
}

/// Throttler for scroll and other continuous operations
class Throttler {
  final Duration interval;
  Timer? _timer;
  bool _isReady = true;

  Throttler({required this.interval});

  void run(VoidCallback action) {
    if (!_isReady) return;
    
    _isReady = false;
    action();
    
    _timer?.cancel();
    _timer = Timer(interval, () {
      _isReady = true;
    });
  }

  void cancel() {
    _timer?.cancel();
    _isReady = true;
  }
}