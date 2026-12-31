import 'dart:async';
import 'package:flutter/material.dart';

typedef _StreamTick = ({int count, DateTime timestamp});

class StreamBuilderExample extends StatefulWidget {
  const StreamBuilderExample({super.key});

  @override
  State<StreamBuilderExample> createState() => _StreamBuilderExampleState();
}

class _StreamBuilderExampleState extends State<StreamBuilderExample> {
  // Create the stream controller in State (never inside build).
  final StreamController<_StreamTick> _controller =
      StreamController<_StreamTick>();
  Timer? _timer;
  int _count = 0;

  @override
  void initState() {
    super.initState();
    // Automatically emit a new value every second.
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _emitTick());
  }

  void _emitTick() {
    if (!_controller.isClosed) {
      _controller.sink.add((count: ++_count, timestamp: DateTime.now()));
    }
  }

  void _startLiveUpdates() {
    if (_controller.isClosed || _timer != null) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _emitTick());
    setState(() {});
  }

  void _pauseLiveUpdates() {
    _timer?.cancel();
    _timer = null;
    setState(() {});
  }

  void _addError() {
    if (!_controller.isClosed) {
      _controller.sink.addError('Something went wrong!');
    }
  }

  void _closeStream() {
    _timer?.cancel();
    _timer = null;
    if (!_controller.isClosed) {
      _controller.close();
      setState(() {}); // Disable buttons once closed.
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
    // Cancel timer and close controller to avoid memory leaks.
    _timer?.cancel();
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isClosed = _controller.isClosed;
    final isLive = _timer != null;

    return Scaffold(
      appBar: AppBar(title: const Text('StreamBuilder Example')),
      body: Center(
        child: StreamBuilder<_StreamTick>(
          stream: _controller.stream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Text(
                'Error: ${snapshot.error}',
                style: const TextStyle(color: Colors.red, fontSize: 20),
              );
            }

            return switch (snapshot.connectionState) {
              ConnectionState.none => const Text('No stream connected'),
              ConnectionState.waiting => const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Waiting for first live update...'),
                ],
              ),
              ConnectionState.active => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Count: ${snapshot.data!.count}',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Updated at ${_formatTime(snapshot.data!.timestamp)}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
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
                style: Theme.of(context).textTheme.titleLarge,
              ),
            };
          },
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          children: [
            ElevatedButton(
              onPressed: isClosed
                  ? null
                  : (isLive ? _pauseLiveUpdates : _startLiveUpdates),
              child: Text(isLive ? 'Pause' : 'Resume'),
            ),
            ElevatedButton(
              onPressed: isClosed ? null : _emitTick,
              child: const Text('Add Event'),
            ),
            ElevatedButton(
              onPressed: isClosed ? null : _addError,
              child: const Text('Add Error'),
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
