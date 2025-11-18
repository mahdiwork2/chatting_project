import 'package:flutter/material.dart';
import '../../domain/usecases/send_brodcast_message.dart';

class BroadcastPage extends StatefulWidget {
  final int currentUserId;
  final SendBrodcastMessage sendBrodcastMessageUseCase;

  const BroadcastPage({
    super.key,
    required this.currentUserId,
    required this.sendBrodcastMessageUseCase,
  });

  @override
  State<BroadcastPage> createState() => _BroadcastPageState();
}

class _BroadcastPageState extends State<BroadcastPage> {
  final TextEditingController _messageController = TextEditingController();
  bool isSending = false;

  Future<void> _sendBroadcast() async {
    final content = _messageController.text.trim();
    if (content.isEmpty) return;

    setState(() => isSending = true);

    try {
      await widget.sendBrodcastMessageUseCase.sendAll(
        widget.currentUserId,
        content,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Broadcast sent successfully')),
      );

      _messageController.clear();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to send broadcast: $e')));
    } finally {
      setState(() => isSending = false);
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Broadcast Message'),
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: _messageController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Type your broadcast message...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: isSending ? null : _sendBroadcast,
              child: isSending
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Send Broadcast'),
            ),
          ],
        ),
      ),
    );
  }
}
