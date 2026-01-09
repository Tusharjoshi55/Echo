import 'package:flutter/material.dart';
import '../services/intent_service.dart';
import '../services/reply_service.dart';
import 'chat_bubble.dart';
import 'chat_message.dart';
import 'chat_session.dart';
import 'app_theme.dart';
import 'history_screen.dart';

enum BrainMode { intent, chat }

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();

  BrainMode _mode = BrainMode.intent;

  /// Current visible messages
  List<ChatMessage> _currentMessages = [];

  /// Stored chat sessions
  final List<ChatSession> _history = [];

  /// Flag to prevent re-saving history chats
  bool _viewingHistory = false;

  // ───────────────── SEND MESSAGE ─────────────────

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _currentMessages.add(
        ChatMessage(text: text, sender: Sender.user),
      );
    });

    _controller.clear();

    String reply;

    if (_mode == BrainMode.intent) {
      final intent = IntentService().detectIntent(text);
      reply = await ReplyService.generate(intent, text);
    } else {
      reply = "Chat model selected. LLM not loaded yet.";
    }

    setState(() {
      _currentMessages.add(
        ChatMessage(text: reply, sender: Sender.bot),
      );
    });
  }

  // ───────────────── NEW CHAT ─────────────────

  void _startNewChat() {
    // Save only real active chats
    if (_currentMessages.isNotEmpty && !_viewingHistory) {
      _history.add(
        ChatSession(
          createdAt: DateTime.now(),
          mode: _mode,
          messages: List.from(_currentMessages),
        ),
      );
    }

    setState(() {
      _currentMessages.clear();
      _viewingHistory = false;
    });
  }

  // ───────────────── MODEL CHANGE ─────────────────

  void _changeMode(BrainMode newMode) {
    if (newMode == _mode) return;

    _startNewChat();
    setState(() {
      _mode = newMode;
      _viewingHistory = false;
    });
  }

  // ───────────────── UI ─────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(child: _buildChat()),
              _buildInputBar(),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────── HEADER ─────────────────

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Row(
        children: [
          // App title
          const Text(
            "Echo",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 6),

          // Mode badge
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFF2A2F3A),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _mode == BrainMode.intent ? "Intent" : "Chat",
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white70,
              ),
            ),
          ),

          const Spacer(),

          // New chat
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            tooltip: "New chat",
            onPressed: _startNewChat,
          ),

          // History
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white),
            tooltip: "History",
            onPressed: () async {
              final selectedSession =
              await Navigator.push<ChatSession>(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      HistoryScreen(sessions: _history),
                ),
              );

              if (selectedSession != null) {
                setState(() {
                  _mode = selectedSession.mode;
                  _currentMessages =
                      List.from(selectedSession.messages);
                  _viewingHistory = true;
                });
              }
            },
          ),

          // Model selector
          PopupMenuButton<BrainMode>(
            onSelected: _changeMode,
            icon: const Icon(Icons.expand_more, color: Colors.white),
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: BrainMode.intent,
                child: Text("Intent Brain"),
              ),
              PopupMenuItem(
                value: BrainMode.chat,
                child: Text("Chat Brain"),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ───────────────── CHAT LIST ─────────────────

  Widget _buildChat() {
    if (_currentMessages.isEmpty) {
      return const Center(
        child: Text(
          "Start typing to begin a new chat",
          style: TextStyle(color: Colors.white54),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _currentMessages.length,
      itemBuilder: (context, index) {
        return ChatBubble(message: _currentMessages[index]);
      },
    );
  }

  // ───────────────── INPUT BAR ─────────────────

  Widget _buildInputBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Type here…",
                hintStyle:
                const TextStyle(color: Colors.white54),
                filled: true,
                fillColor: const Color(0xFF1F2933),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
                contentPadding:
                const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
          ),
          _iconButton(Icons.mic, () {}),
          _iconButton(Icons.send, _send),
        ],
      ),
    );
  }

  Widget _iconButton(IconData icon, VoidCallback onPressed) {
    return Container(
      margin: const EdgeInsets.only(left: 6),
      decoration: const BoxDecoration(
        color: Color(0xFF2A2F3A),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white),
        onPressed: onPressed,
      ),
    );
  }
}
