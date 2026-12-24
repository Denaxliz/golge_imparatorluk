import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../services/localization_service.dart';
import 'tactile_card.dart';

/// Profil sekmesinde yer alan "Kayıt Yedekleme & Kurtarma" (Base64) kartı.
class SaveBackupSection extends StatelessWidget {
  final Future<String?> Function() onExportBackupCode;
  final Future<String?> Function(String code) onImportBackupCode;

  const SaveBackupSection({
    super.key,
    required this.onExportBackupCode,
    required this.onImportBackupCode,
  });

  Future<void> _handleCopy(BuildContext context) async {
    final en = LocalizationService.instance.isEnglish;
    AppHaptics.medium();
    final code = await onExportBackupCode();
    if (!context.mounted) return;
    if (code == null || code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            en
                ? 'No active save data found to export.'
                : 'Dışa aktarılacak aktif kayıt bulunamadı.',
          ),
          backgroundColor: const Color(0xFFB91C1C),
        ),
      );
      return;
    }

    await Clipboard.setData(ClipboardData(text: code));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          en
              ? 'Save code copied to clipboard (${code.length} chars)!'
              : 'Kayıt kodu panoya kopyalandı (${code.length} karakter)!',
        ),
        backgroundColor: const Color(0xFF15803D),
      ),
    );
  }

  Future<void> _openRestoreDialog(BuildContext context) async {
    final en = LocalizationService.instance.isEnglish;
    AppHaptics.light();
    final controller = TextEditingController();
    String? errorMsg;

    final restored = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => Dialog(
          backgroundColor: const Color(0xFF121620),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: const Color(0xFFD4AF37).withValues(alpha: 0.65),
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.restore_rounded,
                        size: 20,
                        color: Color(0xFFD4AF37),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          en
                              ? 'Restore Save From Code'
                              : 'Kayıttan Geri Yükle',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFF3E5AB),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    en
                        ? 'Paste your Base64 backup code (GI-SAVE1:...) to restore your empire state.'
                        : 'Daha önce kopyaladığınız Base64 kayıt kodunu (GI-SAVE1:...) yapıştırarak oyuna kaldığınız yerden devam edin.',
                    style: const TextStyle(
                      fontSize: 11.2,
                      color: Colors.white60,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF38BDF8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                      ),
                      onPressed: () async {
                        AppHaptics.light();
                        final clip = await Clipboard.getData('text/plain');
                        final text = clip?.text ?? '';
                        if (text.isNotEmpty) {
                          controller.text = text;
                          setDialogState(() => errorMsg = null);
                        }
                      },
                      icon: const Icon(Icons.content_paste_rounded, size: 15),
                      label: Text(
                        en ? 'Paste From Clipboard' : 'Panodan Yapıştır',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  TextField(
                    controller: controller,
                    maxLines: 4,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      color: Colors.white,
                    ),
                    decoration: InputDecoration(
                      hintText: 'GI-SAVE1:eyJ2Ijox...',
                      hintStyle: const TextStyle(color: Colors.white30),
                      filled: true,
                      fillColor: const Color(0xFF0C1018),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Color(0xFF2B3244)),
                      ),
                    ),
                  ),
                  if (errorMsg != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      errorMsg!,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFFFF6B6B),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white70,
                            side: const BorderSide(color: Color(0xFF31394D)),
                          ),
                          onPressed: () => Navigator.of(ctx).pop(false),
                          child: Text(en ? 'Cancel' : 'Vazgeç'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD4AF37),
                            foregroundColor: Colors.black,
                          ),
                          onPressed: () async {
                            AppHaptics.medium();
                            final err =
                                await onImportBackupCode(controller.text);
                            if (!ctx.mounted) return;
                            if (err != null) {
                              setDialogState(() => errorMsg = err);
                            } else {
                              Navigator.of(ctx).pop(true);
                            }
                          },
                          child: Text(
                            en ? 'Restore' : 'Geri Yükle',
                            style: const TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    controller.dispose();

    if (restored == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            en
                ? 'Save restored successfully!'
                : 'Kayıt başarıyla geri yüklendi!',
          ),
          backgroundColor: const Color(0xFF15803D),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final en = LocalizationService.instance.isEnglish;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF141820),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF38BDF8).withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.cloud_sync_rounded,
                size: 17,
                color: Color(0xFF38BDF8),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  en
                      ? 'SAVE BACKUP & RESTORE'
                      : 'KAYIT YEDEKLEME & KURTARMA',
                  style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.0,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF38BDF8),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            en
                ? 'Export your progress as a Base64 code or restore your empire on any device.'
                : 'İlerlemenizi Base64 kodu olarak kopyalayıp saklayın veya başka cihazdan anında geri yükleyin.',
            style: const TextStyle(
              fontSize: 10.8,
              color: Colors.white60,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              Expanded(
                child: TactileCard(
                  onTap: () => _handleCopy(context),
                  borderRadius: BorderRadius.circular(10),
                  splashColor: const Color(0xFFD4AF37).withValues(alpha: 0.25),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4AF37).withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFFD4AF37).withValues(alpha: 0.72),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.copy_all_rounded,
                          size: 15,
                          color: Color(0xFFD4AF37),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            en ? 'Copy Save Code' : 'Kayıt Kodunu Kopyala',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10.8,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFF3E5AB),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TactileCard(
                  onTap: () => _openRestoreDialog(context),
                  borderRadius: BorderRadius.circular(10),
                  splashColor: const Color(0xFF38BDF8).withValues(alpha: 0.25),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF38BDF8).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFF38BDF8).withValues(alpha: 0.65),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.restore_rounded,
                          size: 15,
                          color: Color(0xFF38BDF8),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            en ? 'Restore Save' : 'Kayıttan Geri Yükle',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10.8,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF7DD3FC),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
