import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../ui/core/theme/coople_theme.dart';
import '../../../../domain/models/encounter_state.dart';
import '../view_models/encounter_view_model.dart';

class ChatUnlockedScreen extends StatefulWidget {
  const ChatUnlockedScreen({super.key});

  @override
  State<ChatUnlockedScreen> createState() => _ChatUnlockedScreenState();
}

class _ChatUnlockedScreenState extends State<ChatUnlockedScreen> {
  final TextEditingController _msgController = TextEditingController();

  @override
  void dispose() {
    _msgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EncounterViewModel>();

    // If Silent Expire branch
    if (!vm.isMatchConfirmed) {
      return Scaffold(
        appBar: AppBar(
          title: Image.asset('assets/images/coople_logo.png', height: 26),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.06),
                  ),
                  child: const Center(
                    child: Icon(Icons.nightlight_round, size: 36, color: CoopleTheme.textMuted),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Session Concluded',
                  style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white),
                ),
                const SizedBox(height: 8),
                Text(
                  'Thank you for meeting at The Roastery! Your session has silently wrapped up with zero exposure.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(fontSize: 13, color: CoopleTheme.textMuted, height: 1.45),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.shield_outlined, color: CoopleTheme.purple, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Double-Blind Guarantee: Neither party receives a rejection notice. Safe and pressure-free real encounters.',
                          style: TextStyle(fontSize: 12, color: CoopleTheme.textSecondary, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () => vm.resetEncounter(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CoopleTheme.purple,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('Return to Discovery Feed', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // MATCH CONFIRMED: CHAT & PERK
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: CoopleTheme.cyan,
              child: Text(
                vm.peerName.substring(0, 1),
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              vm.peerName,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, size: 20),
            onPressed: () => vm.resetEncounter(),
            tooltip: 'Reset Encounter',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Perk Coupon Header Banner
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: CoopleTheme.emerald.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: CoopleTheme.emerald.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.local_offer_rounded, color: CoopleTheme.emerald, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '15% Off Barista Bill Unlocked',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: CoopleTheme.emerald),
                        ),
                        Text(
                          'Code: COOPLE-ROAST-15 • Show to server',
                          style: TextStyle(fontSize: 10, color: CoopleTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: CoopleTheme.emerald,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'ACTIVE',
                      style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),

            // Message List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: vm.messages.length,
                itemBuilder: (context, index) {
                  final msg = vm.messages[index];
                  final isMe = msg.sender == 'me';
                  final isSystem = msg.sender == 'system';

                  if (isSystem) {
                    return Center(
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '🔒 ${msg.text}',
                          style: TextStyle(fontSize: 11, color: CoopleTheme.textDim),
                        ),
                      ),
                    );
                  }

                  return Align(
                    alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                      decoration: BoxDecoration(
                        gradient: isMe ? CoopleTheme.brandGradient : null,
                        color: isMe ? null : Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(16).copyWith(
                          bottomRight: isMe ? const Radius.circular(2) : const Radius.circular(16),
                          bottomLeft: isMe ? const Radius.circular(16) : const Radius.circular(2),
                        ),
                      ),
                      child: Text(
                        msg.text,
                        style: const TextStyle(fontSize: 13, color: Colors.white, height: 1.4),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Chat Input Box
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: CoopleTheme.bgSurface,
                border: Border(top: BorderSide(color: Colors.white.withOpacity(0.08))),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgController,
                      style: const TextStyle(fontSize: 14, color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Message ${vm.peerName}...',
                        hintStyle: TextStyle(fontSize: 13, color: CoopleTheme.textDim),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.05),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(color: CoopleTheme.pink),
                        ),
                      ),
                      onSubmitted: (val) {
                        vm.sendChatMessage(val);
                        _msgController.clear();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: CoopleTheme.pink,
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded, size: 18, color: Colors.white),
                      onPressed: () {
                        vm.sendChatMessage(_msgController.text);
                        _msgController.clear();
                      },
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
