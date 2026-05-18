import 'package:flutter/material.dart';

import 'package:aether_project/core/models/chat_message.dart';

class ChatSection extends StatefulWidget {
  const ChatSection({super.key});

  @override
  State<ChatSection> createState() => _ChatSectionState();
}

class _ChatSectionState extends State<ChatSection> {
  static const int _messageWindowSize = 24;
  static const List<Color> _authorColors = <Color>[
    Color(0xFF7DD3FC),
    Color(0xFFF9A8D4),
    Color(0xFFFCD34D),
    Color(0xFF86EFAC),
    Color(0xFFC4B5FD),
    Color(0xFFFCA5A5),
  ];

  late final TextEditingController _composerController;
  late final ValueNotifier<List<ChatMessage>> _messagesNotifier;

  @override
  void initState() {
    super.initState();
    _composerController = TextEditingController();
    _messagesNotifier = ValueNotifier<List<ChatMessage>>(
      List<ChatMessage>.unmodifiable(_seedMessages()),
    );
  }

  @override
  void dispose() {
    _composerController.dispose();
    _messagesNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Engagement Chat',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          'Local-first chat UI with a bounded live window. It feels realtime now and stays ready for paged history later.',
          style: textTheme.bodySmall?.copyWith(color: Colors.white70),
        ),
        const SizedBox(height: 16),
        ValueListenableBuilder<List<ChatMessage>>(
          valueListenable: _messagesNotifier,
          builder: (
            BuildContext context,
            List<ChatMessage> messages,
            Widget? child,
          ) {
            return ListView.separated(
              shrinkWrap: true,
              primary: false,
              physics: const NeverScrollableScrollPhysics(),
              reverse: true,
              itemCount: messages.length,
              separatorBuilder: (BuildContext context, int index) {
                return const SizedBox(height: 12);
              },
              itemBuilder: (BuildContext context, int index) {
                final ChatMessage message = messages[index];
                return _ChatBubble(
                  message: message,
                  authorColor: _authorColors[
                      message.author.hashCode.abs() % _authorColors.length],
                );
              },
            );
          },
        ),
        const SizedBox(height: 16),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _composerController,
          builder: (
            BuildContext context,
            TextEditingValue value,
            Widget? child,
          ) {
            final bool canSend = value.text.trim().isNotEmpty;

            return SizedBox(
              height: 54,
              child: TextField(
                controller: _composerController,
                maxLines: 1,
                textInputAction: TextInputAction.send,
                onSubmitted: (String submittedValue) => _sendMessage(),
                decoration: InputDecoration(
                  labelText: 'Broadcast to the raid group',
                  hintText: 'Call targets, timers, or formation swaps',
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  suffixIcon: IconButton(
                    onPressed: canSend ? _sendMessage : null,
                    icon: Icon(
                      Icons.send_rounded,
                      color: canSend
                          ? Theme.of(context).colorScheme.primary
                          : Colors.white38,
                    ),
                    tooltip: 'Send',
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 2),
      ],
    );
  }

  void _sendMessage() {
    final String body = _composerController.text.trim();
    if (body.isEmpty) {
      return;
    }

    final ChatMessage nextMessage = ChatMessage(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      author: 'You',
      body: body,
      sentAt: DateTime.now(),
      isLocalUser: true,
    );

    // @AETHER: The chat surface keeps only a bounded recent window in memory so
    // a future Firebase listener can subscribe to "latest N" messages and page
    // older history separately, which limits read amplification at scale.
    final List<ChatMessage> nextMessages = <ChatMessage>[
      nextMessage,
      ..._messagesNotifier.value,
    ].take(_messageWindowSize).toList(growable: false);

    _messagesNotifier.value = List<ChatMessage>.unmodifiable(nextMessages);
    _composerController.clear();
  }

  List<ChatMessage> _seedMessages() {
    final DateTime now = DateTime.now();

    return <ChatMessage>[
      ChatMessage(
        id: 'seed_3',
        author: 'Quartermaster',
        body: 'Comms are live. Keep chat concise once the spawn window opens.',
        sentAt: now.subtract(const Duration(seconds: 18)),
        isLocalUser: false,
      ),
      ChatMessage(
        id: 'seed_2',
        author: 'Vanguard',
        body: 'North flank will stack first. Save cooldowns for phase two.',
        sentAt: now.subtract(const Duration(seconds: 42)),
        isLocalUser: false,
      ),
      ChatMessage(
        id: 'seed_1',
        author: 'System',
        body: 'Shard latency stable. World boss route is locked in.',
        sentAt: now.subtract(const Duration(minutes: 1, seconds: 12)),
        isLocalUser: false,
      ),
    ];
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.message,
    required this.authorColor,
  });

  final ChatMessage message;
  final Color authorColor;

  @override
  Widget build(BuildContext context) {
    final CrossAxisAlignment alignment = message.isLocalUser
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start;
    final AlignmentGeometry bubbleAlignment = message.isLocalUser
        ? Alignment.centerRight
        : Alignment.centerLeft;
    final Color bubbleColor = message.isLocalUser
        ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.24)
        : const Color(0xFF132130);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Align(
      alignment: bubbleAlignment,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF223445)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: alignment,
              children: <Widget>[
                Text(
                  message.author,
                  style: textTheme.labelLarge?.copyWith(
                    color: authorColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(message.body, style: textTheme.bodyMedium),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.bottomRight,
                  child: Text(
                    _formatTime(message.sentAt),
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 11,
                      color: Colors.white54,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    final String hours = timestamp.hour.toString().padLeft(2, '0');
    final String minutes = timestamp.minute.toString().padLeft(2, '0');

    return '$hours:$minutes';
  }
}
