import 'dart:async';
import 'package:flutter/material.dart';

typedef _StreamTick = ({int count, DateTime timestamp});

class BroadcastStreamExample extends StatefulWidget {
  const BroadcastStreamExample({super.key});

  @override
  State<BroadcastStreamExample> createState() => _BroadcastStreamExampleState();
}

class _BroadcastStreamExampleState extends State<BroadcastStreamExample> {
  // Broadcast stream: allows multiple simultaneous listeners.
  // Late listeners only receive events emitted AFTER they subscribe.
  final StreamController<_StreamTick> _controller =
      StreamController<_StreamTick>.broadcast();
  Timer? _timer;
  int _count = 0;
  bool _showListener2 = false;
  bool _showListener3 = false;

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

  Widget _buildListenerCard(String label, {required bool isLive}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(label, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            StreamBuilder<_StreamTick>(
              stream: _controller.stream,
              builder: (context, snapshot) {
                return switch (snapshot.connectionState) {
                  ConnectionState.none => const Text('No stream'),
                  ConnectionState.waiting => const Text(
                    'Waiting for next event...',
                  ),
                  ConnectionState.active => Column(
                    children: [
                      Text(
                        'Count: ${snapshot.data!.count}',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Updated at ${_formatTime(snapshot.data!.timestamp)}',
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isLive ? 'Receiving live events' : 'Paused',
                        style: TextStyle(
                          color: isLive ? Colors.green : Colors.orange,
                        ),
                      ),
                    ],
                  ),
                  ConnectionState.done => Text(
                    'Stream closed (last value: ${snapshot.data?.count ?? 'none'})',
                  ),
                };
              },
            ),
          ],
        ),
      ),
    );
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
      appBar: AppBar(title: const Text('Broadcast Stream')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'A broadcast stream allows multiple listeners at the same time. '
            'Listeners attached later only receive new events.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          _buildListenerCard('Listener 1 (Always On)', isLive: isLive),
          if (_showListener2) ...[
            const SizedBox(height: 12),
            _buildListenerCard('Listener 2', isLive: isLive),
          ],
          if (_showListener3) ...[
            const SizedBox(height: 12),
            _buildListenerCard('Listener 3', isLive: isLive),
          ],
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            ElevatedButton(
              onPressed: () => setState(() => _showListener2 = !_showListener2),
              child: Text(_showListener2 ? 'Remove L2' : 'Add L2'),
            ),
            ElevatedButton(
              onPressed: () => setState(() => _showListener3 = !_showListener3),
              child: Text(_showListener3 ? 'Remove L3' : 'Add L3'),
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
