// lib/screens/chat_screen.dart

import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../services/openai_service.dart';
import '../widgets/message_bubble.dart';
import '../widgets/typing_indicator.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final OpenAIService _openaiService = OpenAIService();
  final FocusNode _focusNode = FocusNode();

  bool _isLoading = false;

  final List<Map<String, String>> _suggestions = [
    {'emoji': '🌿', 'text': 'How do I care for aloe vera?'},
    {'emoji': '🐛', 'text': 'My plant has yellow leaves, why?'},
    {'emoji': '🌱', 'text': 'Best herbs to grow indoors?'},
    {'emoji': '💧', 'text': 'How often should I water succulents?'},
    {'emoji': '🌸', 'text': 'Which plants bloom in winter?'},
    {'emoji': '🪴', 'text': 'How to repot a plant?'},
  ];

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 120), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isLoading) return;

    _controller.clear();
    _focusNode.unfocus();

    setState(() {
      _messages.add(ChatMessage(text: trimmed, role: MessageRole.user));
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      final reply = await _openaiService.sendMessage(_messages);
      setState(() {
        _messages.add(ChatMessage(text: reply, role: MessageRole.assistant));
      });
    } catch (e) {
      String errorMsg;
      if (e is OpenAIException) {
        if (e.statusCode == 401) {
          errorMsg =
              '⚠️ Invalid API key. Please check your AI API key in openai_service.dart.';
        } else if (e.statusCode == 429) {
          errorMsg =
              '⚠️ Rate limit exceeded. Please wait a moment and try again.';
        } else {
          errorMsg = '⚠️ API Error ${e.statusCode}: ${e.message}';
        }
      } else {
        errorMsg =
            '⚠️ Network error. Please check your internet connection.\n\nDetails: $e';
      }
      setState(() {
        _messages.add(
          ChatMessage(text: errorMsg, role: MessageRole.assistant),
        );
      });
    } finally {
      setState(() => _isLoading = false);
      _scrollToBottom();
    }
  }

  void _clearChat() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear chat?'),
        content: const Text('This will delete the entire conversation.'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() => _messages.clear());
              Navigator.pop(ctx);
            },
            style:
                TextButton.styleFrom(foregroundColor: const Color(0xFF2E7D32)),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F9F0),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(child: _buildMessageList()),
          _buildInputBar(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFF2E7D32),
      foregroundColor: Colors.white,
      elevation: 0,
      title: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.eco_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 10),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Plantora Assistant',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              Text(
                'Plant & Agriculture AI',
                style: TextStyle(fontSize: 10.5, color: Colors.white70),
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.delete_outline_rounded),
          tooltip: 'Clear chat',
          onPressed: _messages.isEmpty ? null : _clearChat,
        ),
      ],
    );
  }

  Widget _buildMessageList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: _messages.isEmpty
          ? 2 // welcome card + suggestions
          : _messages.length + (_isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        if (_messages.isEmpty) {
          if (index == 0) return _buildWelcomeCard();
          return _buildSuggestions();
        }
        if (_isLoading && index == _messages.length) {
          return const TypingIndicator();
        }
        return MessageBubble(message: _messages[index]);
      },
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1B5E20), Color(0xFF43A047)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2E7D32).withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '🌿 Hello there!',
            style: TextStyle(
              fontSize: 22,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            "I am your Plantora.I have been deaigned to help you with plant care,disease identification and gardening tips.ask me anything!",
            style: TextStyle(
              color: Colors.white,
              fontSize: 13.5,
              height: 1.55,
            ),
          ),
          SizedBox(height: 10),
          Row(
            children: [
              _WelcomeBadge(icon: Icons.local_florist, label: 'Plant Expert'),
              SizedBox(width: 8),
              _WelcomeBadge(icon: Icons.healing, label: 'Health Check'),
              SizedBox(width: 8),
              _WelcomeBadge(icon: Icons.water_drop, label: 'Care Tips'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 2, bottom: 10),
            child: Text(
              'Suggested questions',
              style: TextStyle(
                color: Color(0xFF558B2F),
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _suggestions.map((s) {
              return InkWell(
                onTap: () => _sendMessage('${s['emoji']} ${s['text']}'),
                borderRadius: BorderRadius.circular(22),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFF81C784),
                      width: 1.2,
                    ),
                    borderRadius: BorderRadius.circular(22),
                    color: Colors.white,
                  ),
                  child: Text(
                    '${s['emoji']} ${s['text']}',
                    style: const TextStyle(
                      color: Color(0xFF2E7D32),
                      fontSize: 12.5,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      padding: EdgeInsets.only(
        left: 14,
        right: 10,
        top: 10,
        bottom: MediaQuery.of(context).viewInsets.bottom + 10,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              minLines: 1,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              style: const TextStyle(fontSize: 14.5),
              decoration: InputDecoration(
                hintText: 'Ask about any plant…',
                hintStyle: const TextStyle(color: Colors.grey, fontSize: 14.5),
                filled: true,
                fillColor: const Color(0xFFF1F8E9),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 11,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(26),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(26),
                  borderSide: const BorderSide(
                    color: Color(0xFF81C784),
                    width: 1.5,
                  ),
                ),
              ),
              onSubmitted: _sendMessage,
            ),
          ),
          const SizedBox(width: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: _isLoading
                ? Container(
                    key: const ValueKey('loading'),
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      shape: BoxShape.circle,
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                  )
                : Material(
                    key: const ValueKey('send'),
                    color: const Color(0xFF2E7D32),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => _sendMessage(_controller.text),
                      child: const SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ── Small badge used in the welcome card ─────────────────────────────────────
class _WelcomeBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  const _WelcomeBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 13),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
