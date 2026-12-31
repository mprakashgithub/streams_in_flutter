import 'dart:async';
import 'package:flutter/material.dart';

typedef _StreamTick = ({int count, DateTime timestamp});

class SingleSubscriptionStreamExample extends StatefulWidget {
  const SingleSubscriptionStreamExample({super.key});

  @override
  State<SingleSubscriptionStreamExample> createState() =>
      _SingleSubscriptionStreamExampleState();
}

class _SingleSubscriptionStreamExampleState
    extends State<SingleSubscriptionStreamExample> {
  // Single-subscription stream (default). Only ONE listener is allowed.
  final StreamController<_StreamTick> _controller =
      StreamController<_StreamTick>();
  Timer? _timer;
  int _count = 0;
  String? _secondListenerError;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _emitTick());
  }

  void _emitTick() {
    if (!_controller.isClosed) {
      _controller.sink.add((count: ++_count, timestamp: DateTime.now()));
    }
  }

  void _trySecondListener() {
    try {
      // Throws StateError because a StreamBuilder is already listening.
      _controller.stream.listen((_) {});
    } catch (e) {
      setState(() {
        _secondListenerError = e.toString();
      });
    }
  }

  void _togglePause() {
    if (_controller.isClosed) return;
    if (_timer != null) {
      _timer?.cancel();
      _timer = null;
    } else {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _emitTick());
    }
    setState(() {});
  }

  void _closeStream() {
    _timer?.cancel();
    _timer = null;
    if (!_controller.isClosed) {
      _controller.close();
      setState(() {});
    }
  }

  String _formatTime(DateTime time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    final s = time.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isClosed = _controller.isClosed;
    final isLive = _timer != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Single-Subscription Stream')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'A single-subscription stream allows only one listener during its lifetime.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      'Listener 1 (StreamBuilder)',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    StreamBuilder<_StreamTick>(
                      stream: _controller.stream,
                      builder: (context, snapshot) {
                        return switch (snapshot.connectionState) {
                          ConnectionState.none => const Text('No stream'),
                          ConnectionState.waiting =>
                            const CircularProgressIndicator(),
                          ConnectionState.active => Column(
                            children: [
                              Text(
                                'Count: ${snapshot.data!.count}',
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Updated at ${_formatTime(snapshot.data!.timestamp)}',
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isLive ? 'Streaming every 1s...' : 'Paused',
                                style: TextStyle(
                                  color: isLive ? Colors.green : Colors.orange,
                                ),
                              ),
                            ],
                          ),
                          ConnectionState.done => Text(
                            'Stream closed (last value: ${snapshot.data?.count ?? 'none'})',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        };
                      },
                    ),
                  ],
                ),
              ),
            ),
            if (_secondListenerError != null) ...[
              const SizedBox(height: 16),
              Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text(
                        '2nd Listener Failed',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _secondListenerError!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            ElevatedButton(
              onPressed: isClosed ? null : _trySecondListener,
              child: const Text('Try 2nd Listener'),
            ),
            ElevatedButton(
              onPressed: isClosed ? null : _togglePause,
              child: Text(isLive ? 'Pause' : 'Resume'),
            ),
            OutlinedButton(
              onPressed: isClosed ? null : _closeStream,
              child: const Text('Close Stream'),
            ),
          ],
        ),
      ),
    );
  }
}
