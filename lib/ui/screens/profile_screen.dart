import 'package:flutter/material.dart';
import '../../data/models/player_profile_model.dart';

class ProfileScreen extends StatefulWidget {
  final PlayerProfileModel? initialProfile;
  final ValueChanged<PlayerProfileModel> onSave;
  final bool isEditing;

  const ProfileScreen({
    super.key,
    this.initialProfile,
    required this.onSave,
    this.isEditing = false,
  });

  static const List<IconData> avatarIcons = [
    Icons.person_outline,
    Icons.shield_outlined,
    Icons.visibility_outlined,
    Icons.account_balance_outlined,
    Icons.business_center_outlined,
    Icons.local_fire_department_outlined,
  ];

  static const List<Color> avatarColors = [
    Color(0xFFD4AF37),
    Color(0xFFE74C3C),
    Color(0xFF3498DB),
    Color(0xFF4ADE80),
    Color(0xFF9B59B6),
    Color(0xFFF39C12),
  ];

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _fullNameController;
  late final TextEditingController _codenameController;
  late int _selectedAvatar;

  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController(
      text: widget.initialProfile?.fullName ?? '',
    );
    _codenameController = TextEditingController(
      text: widget.initialProfile?.codename ?? '',
    );
    _selectedAvatar = widget.initialProfile?.avatarIndex ?? 0;
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _codenameController.dispose();
    super.dispose();
  }

  void _submit() {
    final fullName = _fullNameController.text.trim().isEmpty
        ? 'Sıradan Vatandaş'
        : _fullNameController.text.trim();
    final codename = _codenameController.text.trim().isEmpty
        ? 'Gölge'
        : _codenameController.text.trim();

    widget.onSave(
      PlayerProfileModel(
        fullName: fullName,
        codename: codename,
        avatarIndex: _selectedAvatar,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedIcon = ProfileScreen.avatarIcons[
        _selectedAvatar.clamp(0, ProfileScreen.avatarIcons.length - 1)];
    final selectedColor = ProfileScreen.avatarColors[
        _selectedAvatar.clamp(0, ProfileScreen.avatarColors.length - 1)];

    return Scaffold(
      backgroundColor: const Color(0xFF0D0F14),
      appBar: widget.isEditing
          ? AppBar(
              backgroundColor: const Color(0xFF141820),
              title: const Text(
                'Oyuncu Profili',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            )
          : null,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!widget.isEditing) ...[
                const SizedBox(height: 16),
                const Text(
                  'GÖLGE İMPARATORLUK',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 2.0,
                    color: Color(0xFFD4AF37),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Kimliğini Oluştur',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Resmi kayıtlarda sıradan biri, yeraltında ise yeni bir isim.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Colors.white54),
                ),
                const SizedBox(height: 24),
              ],
              Center(
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: selectedColor.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: selectedColor, width: 2),
                  ),
                  child: Icon(selectedIcon, size: 42, color: selectedColor),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Avatar Seç',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.white70),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(ProfileScreen.avatarIcons.length, (i) {
                  final isSelected = i == _selectedAvatar;
                  final color = ProfileScreen.avatarColors[i];
                  return GestureDetector(
                    onTap: () => setState(() => _selectedAvatar = i),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? color.withValues(alpha: 0.25)
                            : const Color(0xFF161A22),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? color : const Color(0xFF262C3A),
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Icon(
                        ProfileScreen.avatarIcons[i],
                        size: 20,
                        color: isSelected ? color : Colors.white54,
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 28),
              TextField(
                controller: _fullNameController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Ad Soyad (Resmi Kimlik)',
                  hintText: 'Örn: Ahmet Yılmaz',
                  prefixIcon: const Icon(Icons.badge_outlined, color: Color(0xFFD4AF37)),
                  filled: true,
                  fillColor: const Color(0xFF161A22),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFF262C3A)),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _codenameController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Takma Ad / Kod Adı (Yeraltı)',
                  hintText: 'Örn: KARA ŞAHİN',
                  prefixIcon: const Icon(Icons.masks_outlined, color: Color(0xFFC0392B)),
                  filled: true,
                  fillColor: const Color(0xFF161A22),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFF262C3A)),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4AF37),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  widget.isEditing ? 'PROFİLİ KAYDET' : 'OYUNA BAŞLA',
                  style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.0),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}