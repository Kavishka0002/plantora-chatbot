// lib/widgets/message_bubble.dart

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../models/chat_message.dart';

class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  const MessageBubble({super.key, required this.message});

  bool get _isUser => message.role == MessageRole.user;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      child: Row(
        mainAxisAlignment:
            _isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!_isUser) _buildAvatar(),
          if (!_isUser) const SizedBox(width: 8),
          Flexible(
            child: _isUser ? _buildUserBubble() : _buildAssistantBubble(),
          ),
          if (_isUser) const SizedBox(width: 8),
          if (_isUser) _buildUserAvatar(),
        ],
      ),
    );
  }

  // ── User bubble: plain colored pill ──────────────────────────────────────
  Widget _buildUserBubble() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFF2E7D32),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(4),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2E7D32).withOpacity(0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        message.text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14.5,
          height: 1.4,
        ),
      ),
    );
  }

  // ── Assistant bubble: white card with markdown ────────────────────────────
  Widget _buildAssistantBubble() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(4),
          topRight: Radius.circular(20),
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: MarkdownBody(
        data: message.text,
        styleSheet: _markdownStyle(),
        shrinkWrap: true,
        softLineBreak: true,
      ),
    );
  }

  // ── Markdown style sheet ──────────────────────────────────────────────────
  MarkdownStyleSheet _markdownStyle() {
    return MarkdownStyleSheet(
      // Normal paragraph text
      p: const TextStyle(
        fontSize: 14.5,
        color: Color(0xFF1B2A1B),
        height: 1.55,
      ),
      // Bold text
      strong: const TextStyle(
        fontSize: 14.5,
        color: Color(0xFF1B5E20),
        fontWeight: FontWeight.w700,
      ),
      // Italic text
      em: const TextStyle(
        fontSize: 14.5,
        color: Color(0xFF2E7D32),
        fontStyle: FontStyle.italic,
      ),
      // H1
      h1: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        color: Color(0xFF1B5E20),
        height: 1.3,
      ),
      // H2
      h2: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: Color(0xFF2E7D32),
        height: 1.3,
      ),
      // H3
      h3: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: Color(0xFF388E3C),
        height: 1.3,
      ),
      // Inline code
      code: const TextStyle(
        fontSize: 13,
        fontFamily: 'monospace',
        color: Color(0xFF1B5E20),
        backgroundColor: Color(0xFFE8F5E9),
      ),
      // Code block background
      codeblockDecoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(10),
      ),
      // Blockquote
      blockquote: const TextStyle(
        fontSize: 14,
        color: Color(0xFF558B2F),
        fontStyle: FontStyle.italic,
      ),
      blockquoteDecoration: BoxDecoration(
        color: const Color(0xFFF1F8E9),
        borderRadius: BorderRadius.circular(6),
        border: const Border(
          left: BorderSide(color: Color(0xFF81C784), width: 4),
        ),
      ),
      blockquotePadding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      // Horizontal rule
      horizontalRuleDecoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Color(0xFFE0E0E0), width: 1),
        ),
      ),
      // Table header
      tableHead: const TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: 13.5,
        color: Color(0xFF1B5E20),
      ),
      // Table body
      tableBody: const TextStyle(
        fontSize: 13.5,
        color: Color(0xFF1B2A1B),
      ),
      tableBorder: TableBorder.all(
        color: const Color(0xFFB2DFDB),
        width: 1,
        borderRadius: BorderRadius.circular(8),
      ),
      tableHeadAlign: TextAlign.left,
      tableColumnWidth: const FlexColumnWidth(),
      tableCellsPadding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      // Lists
      listBullet: const TextStyle(
        fontSize: 14.5,
        color: Color(0xFF2E7D32),
      ),
      listIndent: 18,
      listBulletPadding: const EdgeInsets.only(right: 6),
      // Spacing
      blockSpacing: 10,
      h1Padding: const EdgeInsets.only(bottom: 4),
      h2Padding: const EdgeInsets.only(bottom: 2),
      h3Padding: EdgeInsets.zero,
    );
  }

  // ── Avatars ───────────────────────────────────────────────────────────────
  Widget _buildAvatar() {
    return Container(
      width: 32,
      height: 32,
      decoration: const BoxDecoration(
        color: Color(0xFF2E7D32),
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.eco_rounded, color: Colors.white, size: 18),
    );
  }

  Widget _buildUserAvatar() {
    return Container(
      width: 32,
      height: 32,
      decoration: const BoxDecoration(
        color: Color(0xFFE8F5E9),
        shape: BoxShape.circle,
      ),
      child:
          const Icon(Icons.person_rounded, color: Color(0xFF2E7D32), size: 18),
    );
  }
}
