import 'package:flutter/material.dart';

import '../core/palette.dart';
import '../services/audio.dart';
import '../services/storage.dart';
import '../widgets/ui.dart';
import 'tutorial_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Storage get s => Storage.instance;

  Future<void> _reset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Reset all progress?'),
        content: const Text('Levels, stars, hints and daily wins will be erased. This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Reset', style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await s.resetProgress();
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Progress reset')));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: GameBackground(
          child: Column(
            children: [
              const ScreenHeader('Settings'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Panel(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(children: [
                        SoundToggles(onChanged: () => setState(() {})),
                        _Switch('Vibration', Icons.vibration_rounded, s.haptics, (v) => setState(() => s.haptics = v)),
                      ]),
                    ),
                    const SizedBox(height: 16),
                    BigButton('How to play',
                        small: true,
                        icon: Icons.school_rounded,
                        color: AppColors.green,
                        onTap: () => Navigator.push(context, fadeRoute(const TutorialScreen()))),
                    const SizedBox(height: 12),
                    BigButton('Reset progress',
                        small: true, icon: Icons.restart_alt_rounded, color: AppColors.red, onTap: _reset),
                    const SizedBox(height: 20),
                    const Panel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Icon(Icons.shield_rounded, color: AppColors.green),
                            SizedBox(width: 8),
                            Text('Your privacy', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                          ]),
                          SizedBox(height: 8),
                          Text(
                            'Ant Feast is free, has no ads, no accounts and no in-app purchases. '
                            'It works fully offline and never collects, tracks or shares any data. '
                            'Your progress is saved only on this device.',
                            style: TextStyle(height: 1.4),
                          ),
                          SizedBox(height: 8),
                          SelectableText('Privacy policy: sameer348.github.io/FOOD-HUNT-GAME/privacy-policy.html',
                              style: TextStyle(color: AppColors.purple, fontSize: 13)),
                          SizedBox(height: 12),
                          Text('Version 1.0.0', style: TextStyle(color: Colors.black45)),
                        ],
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

/// Music and sound switches, shared with the pause screen.
class SoundToggles extends StatelessWidget {
  const SoundToggles({super.key, required this.onChanged});
  final VoidCallback onChanged;
  @override
  Widget build(BuildContext context) {
    final s = Storage.instance;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      _Switch('Music', Icons.music_note_rounded, s.music, (v) {
        s.music = v;
        Audio.instance.refreshMusic();
        onChanged();
      }),
      _Switch('Sound effects', Icons.volume_up_rounded, s.sfx, (v) {
        s.sfx = v;
        onChanged();
      }),
    ]);
  }
}

class _Switch extends StatelessWidget {
  const _Switch(this.label, this.icon, this.value, this.onChanged);
  final String label;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => SwitchListTile(
        secondary: Icon(icon, color: AppColors.purple),
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
        value: value,
        activeThumbColor: Colors.white,
        activeTrackColor: AppColors.green,
        onChanged: onChanged,
      );
}
