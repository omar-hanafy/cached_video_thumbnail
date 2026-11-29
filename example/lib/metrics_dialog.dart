import 'package:cached_video_thumbnail/cached_video_thumbnail.dart';
import 'package:material_ui/material_ui.dart';

String _ms(Duration? d) => d == null ? '-' : '${d.inMilliseconds}ms';

/// Shows the engine's current metrics snapshot in a dialog.
void showMetricsDialog(BuildContext context, ThumbnailMetrics metrics) {
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Engine metrics'),
      content: SingleChildScrollView(
        child: Text(
          'requests: ${metrics.requests}\n'
          'cacheHits: ${metrics.cacheHits}\n'
          'coalescedJoins: ${metrics.coalescedJoins}\n'
          'extractions: ${metrics.extractions}\n'
          'cancellations: ${metrics.cancellations}\n'
          'timeouts: ${metrics.timeouts}\n'
          'failures: ${metrics.failures}\n'
          'queueDepth: ${metrics.queueDepth}\n'
          'activeJobs: ${metrics.activeJobs}\n'
          'extract p50/p95: ${_ms(metrics.extractP50)} / ${_ms(metrics.extractP95)}\n'
          'queue wait p50/p95: '
          '${_ms(metrics.queueWaitP50)} / ${_ms(metrics.queueWaitP95)}',
          style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
        ),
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
