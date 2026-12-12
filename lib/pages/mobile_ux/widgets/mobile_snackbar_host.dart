import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portfolio/pages/mobile_ux/state/mobile_snackbar.dart';
import 'package:portfolio/pages/mobile_ux/theme/mobile_theme.dart';
import 'package:portfolio/theme/web_style.dart';

/// Floating Material-style snackbar drawn inside the phone screen. Place it as
/// the top layer of the device's Stack.
class MobileSnackbarHost extends ConsumerWidget {
  const MobileSnackbarHost({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final message = ref.watch(mobileSnackbarProvider);

    return Positioned.fill(
      child: IgnorePointer(
        ignoring: message == null,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          switchInCurve: MobileTheme.emphasized,
          switchOutCurve: Curves.easeIn,
          layoutBuilder: (current, previous) =>
              Stack(alignment: Alignment.bottomCenter, children: [...previous, ?current]),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween(begin: const Offset(0, 0.6), end: Offset.zero).animate(animation),
              child: child,
            ),
          ),
          child: message == null
              ? const SizedBox.shrink(key: ValueKey('none'))
              : Padding(
                  key: ValueKey(message.id),
                  padding: EdgeInsets.fromLTRB(12, 0, 12, message.bottomOffset),
                  child: _Snackbar(text: message.text, onDismiss: ref.read(mobileSnackbarProvider.notifier).dismiss),
                ),
        ),
      ),
    );
  }
}

class _Snackbar extends StatelessWidget {
  const _Snackbar({required this.text, required this.onDismiss});

  final String text;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      container: true,
      child: Material(
        color: WebColors.ink,
        elevation: 6,
        shadowColor: Colors.black54,
        borderRadius: BorderRadius.circular(MobileTheme.radiusMedium),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 6, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(text, style: GoogleFonts.inter(fontSize: 14, color: Colors.white)),
              ),
              TextButton(
                onPressed: onDismiss,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFC7C9FF),
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  textStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                child: const Text('Dismiss'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
