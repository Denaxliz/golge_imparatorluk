import 'package:material_ui/material_ui.dart';
import '../models/message_model.dart';

/// Koyu temalı, uçtan uca şifreli "GÖLGE HAT" mesaj kutusu penceresi.
/// Mesajları listeler ve hızlı yanıt butonlarıyla anlık stratejik etki verir.
class ShadowChatDialog extends StatefulWidget {
  final List<ShadowMessageModel> messages;
  final void Function(ShadowMessageModel message, MessageQuickReply reply)
      onQuickReply;

  const ShadowChatDialog({
    super.key,
    required this.messages,
    required this.onQuickReply,
  });

  static Future<void> show(
    BuildContext context, {
    required List<ShadowMessageModel> messages,
    required void Function(ShadowMessageModel message, MessageQuickReply reply)
        onQuickReply,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => ShadowChatDialog(
        messages: messages,
        onQuickReply: onQuickReply,
      ),
    );
  }

  @override
  State<ShadowChatDialog> createState() => _ShadowChatDialogState();
}

class _ShadowChatDialogState extends State<ShadowChatDialog> {
  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF0E121B),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: const Color(0xFF2DD4BF).withValues(alpha: 0.72),
          width: 1.4,
        ),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440, maxHeight: 620),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Üst Şifreli Hat Başlığı
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 14, 12),
              decoration: BoxDecoration(
                color: const Color(0xFF131926),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(17),
                ),
                border: Border(
                  bottom: BorderSide(
                    color: const Color(0xFF2DD4BF).withValues(alpha: 0.35),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2DD4BF).withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFF2DD4BF).withValues(alpha: 0.65),
                      ),
                    ),
                    child: const Icon(
                      Icons.phone_locked_rounded,
                      size: 19,
                      color: Color(0xFF2DD4BF),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'GÖLGE HAT • ŞİFRELİ MESAJLAR',
                          style: TextStyle(
                            fontSize: 12.5,
                            letterSpacing: 1.0,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF2DD4BF),
                          ),
                        ),
                        Text(
                          'Uçtan uca şifreli kanal • Hızlı yanıtlar anında etki eder',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4ADE80).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'GÜVENLİ',
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF4ADE80),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Mesaj Listesi
            Flexible(
              child: widget.messages.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Henüz gelen şifreli mesaj yok. Hafta ilerledikçe muhbirlerden ve cemiyetten mesajlar düşecek.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white54,
                          height: 1.4,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(14),
                      itemCount: widget.messages.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) =>
                          _buildMessageCard(widget.messages[index]),
                    ),
            ),

            // Alt Kapat Butonu
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white70,
                  side: const BorderSide(color: Color(0xFF30394D)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  'Hattı Kapat',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageCard(ShadowMessageModel msg) {
    final accent = msg.category.color;

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFF141925),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: msg.hasPendingReplies
              ? accent.withValues(alpha: 0.72)
              : const Color(0xFF252E40),
          width: msg.hasPendingReplies ? 1.2 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _buildAvatar(msg, accent),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            msg.senderName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            'HF ${msg.week} • ${msg.category.labelTr}',
                            style: TextStyle(
                              fontSize: 8.2,
                              fontWeight: FontWeight.w900,
                              color: accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      msg.senderRole,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white54,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: const Color(0xFF0E121B),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF232B3A)),
            ),
            child: Text(
              '"${msg.body}"',
              style: const TextStyle(
                fontSize: 11.8,
                height: 1.4,
                color: Colors.white,
              ),
            ),
          ),
          if (msg.quickReplies.isNotEmpty) ...[
            const SizedBox(height: 8),
            if (msg.chosenReplyId != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFF14241B),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFF4ADE80).withValues(alpha: 0.55),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF4ADE80).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(
                              color: const Color(0xFF4ADE80)
                                  .withValues(alpha: 0.7),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.done_all_rounded,
                                size: 11,
                                color: Color(0xFF4ADE80),
                              ),
                              SizedBox(width: 3),
                              Text(
                                'YANITLANDI',
                                style: TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.7,
                                  color: Color(0xFF4ADE80),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (msg.chosenReplyEffect != null &&
                            msg.chosenReplyEffect!.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              msg.chosenReplyEffect!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFD4AF37),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (msg.chosenReplyLabel != null &&
                        msg.chosenReplyLabel!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Seçilen: ${msg.chosenReplyLabel}',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                    if (msg.chosenReplyFeedback != null &&
                        msg.chosenReplyFeedback!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        msg.chosenReplyFeedback!,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF86EFAC),
                        ),
                      ),
                    ],
                  ],
                ),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int i = 0; i < msg.quickReplies.length; i++) ...[
                    _buildQuickReplyButton(msg, msg.quickReplies[i], accent),
                    if (i < msg.quickReplies.length - 1)
                      const SizedBox(height: 6),
                  ],
                ],
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildAvatar(ShadowMessageModel msg, Color accent) {
    final path = msg.avatarImagePath;
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: accent.withValues(alpha: 0.7)),
      ),
      clipBehavior: Clip.antiAlias,
      child: path != null
          ? Image.asset(
              path,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  Icon(msg.category.icon, size: 18, color: accent),
            )
          : Icon(msg.category.icon, size: 18, color: accent),
    );
  }

  Widget _buildQuickReplyButton(
    ShadowMessageModel msg,
    MessageQuickReply reply,
    Color accent,
  ) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () {
          widget.onQuickReply(msg, reply);
          setState(() {});
        },
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFF1A2232),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: accent.withValues(alpha: 0.55)),
          ),
          child: Row(
            children: [
              Icon(Icons.reply_rounded, size: 13, color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  reply.label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              if (reply.effectHint.isNotEmpty) ...[
                const SizedBox(width: 6),
                Text(
                  reply.effectHint,
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    color: accent,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
