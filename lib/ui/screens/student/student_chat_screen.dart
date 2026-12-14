import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/chat_provider.dart';

class StudentChatScreen extends StatefulWidget {
  final String conversationId;
  final String ownerName;
  final String propertyTitle;
  final String ownerPhone;

  const StudentChatScreen({
    super.key,
    this.conversationId = 'conv_01',
    this.ownerName = 'وسيط سكنك المعتمد',
    this.propertyTitle = 'سكن طلابي بالمنيا',
    this.ownerPhone = '01037864619',
  });

  @override
  State<StudentChatScreen> createState() => _StudentChatScreenState();
}

class _StudentChatScreenState extends State<StudentChatScreen> {
  final _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  static const String _sknkMediationPhone = '01037864619';

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  bool _containsContactInfo(String text) {
    final normalized = text.replaceAll(RegExp(r'[\s\-\.\(\)]'), '');
    final phonePattern = RegExp(r'(\+?2?01[0125]\d{8}|\d{8,})');
    final linkPattern = RegExp(
      r'(wa\.me|whatsapp|t\.me|facebook\.com|fb\.com|http://|https://)',
      caseSensitive: false,
    );
    return phonePattern.hasMatch(normalized) || linkPattern.hasMatch(text);
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    if (_containsContactInfo(text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'ممنوع مشاركة أرقام الهواتف أو الروابط الخارجية. يتم التنسيق بالكامل عبر سكنك لضمان حقوق الطرفين.',
            style: GoogleFonts.cairo(fontSize: 12),
          ),
          backgroundColor: const Color(0xFFE11D48),
        ),
      );
      return;
    }

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final senderId = auth.currentUser?.uid ?? '';
    if (senderId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'يرجى تسجيل الدخول أولاً لإرسال الرسائل.',
            style: GoogleFonts.cairo(fontSize: 12),
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final chat = Provider.of<ChatProvider>(context, listen: false);

    chat.sendMessage(
      conversationId: widget.conversationId,
      senderId: senderId,
      receiverId: 'sknk_mediation',
      text: text,
    );

    _messageController.clear();

    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final chat = Provider.of<ChatProvider>(context);
    final messages = chat.getMessages(widget.conversationId);
    final currentUserId = auth.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_forward_ios,
            color: AppColors.dark,
            size: 18,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.cardSoft,
              child: const Icon(
                Icons.support_agent_rounded,
                color: AppColors.dark,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.ownerName,
                    style: GoogleFonts.cairo(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark,
                    ),
                  ),
                  Text(
                    widget.propertyTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.cairo(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'الاتصال بوسيط سكنك',
            icon: const Icon(
              Icons.support_agent_rounded,
              color: AppColors.dark,
              size: 22,
            ),
            onPressed: () async {
              final uri = Uri.parse('tel:$_sknkMediationPhone');
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri);
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Mediation Protection Banner
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.lavenderNotice,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFD8CCF1)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.shield_outlined,
                    size: 16,
                    color: Color(0xFF7C3AED),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'محادثة محمية عبر سكنك — يُمنع تبادل أرقام الهواتف أو الروابط الخارجية.',
                      style: GoogleFonts.cairo(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF4C1D95),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Messages List
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final msg = messages[index];
                  final isMe = msg.senderId == currentUserId;

                  return Align(
                    alignment: isMe
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.75,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isMe ? AppColors.dark : AppColors.cardSoft,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(16),
                          topRight: const Radius.circular(16),
                          bottomLeft: Radius.circular(isMe ? 2 : 16),
                          bottomRight: Radius.circular(isMe ? 16 : 2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: isMe
                            ? CrossAxisAlignment.start
                            : CrossAxisAlignment.end,
                        children: [
                          Text(
                            msg.text,
                            textDirection: TextDirection.rtl,
                            style: GoogleFonts.cairo(
                              fontSize: 13.5,
                              color: isMe ? Colors.white : AppColors.dark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            DateFormat('hh:mm a').format(msg.timestamp),
                            style: GoogleFonts.cairo(
                              fontSize: 9.5,
                              color: isMe
                                  ? Colors.white60
                                  : AppColors.textPlaceholder,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Bottom Input Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.cardBorder)),
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: _sendMessage,
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: AppColors.dark,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppColors.cardSoft,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: TextField(
                        controller: _messageController,
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        style: GoogleFonts.cairo(
                          fontSize: 13.5,
                          color: AppColors.dark,
                        ),
                        decoration: InputDecoration(
                          hintText: 'اكتب رسالة للاستفسار...',
                          hintTextDirection: TextDirection.rtl,
                          hintStyle: GoogleFonts.cairo(
                            color: AppColors.textPlaceholder,
                            fontSize: 13,
                          ),
                          border: InputBorder.none,
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
