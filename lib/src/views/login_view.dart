import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key, required this.appState});

  final AppState appState;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.appState,
      builder: (context, _) {
        final size = MediaQuery.sizeOf(context);
        final cardWidth = size.width.clamp(320.0, 560.0);

        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFF3F7EE), Color(0xFFFFFEFB), Color(0xFFEAF2E3)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                const Positioned(
                  top: -100,
                  left: -60,
                  child: _GlowOrb(
                    size: 260,
                    colors: [Color(0x3378B946), Colors.transparent],
                  ),
                ),
                const Positioned(
                  right: -80,
                  bottom: -120,
                  child: _GlowOrb(
                    size: 320,
                    colors: [Color(0x22B89D66), Colors.transparent],
                  ),
                ),
                SafeArea(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: cardWidth),
                        child: Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(36),
                            border: Border.all(color: Colors.white),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x14000000),
                                blurRadius: 32,
                                offset: Offset(0, 20),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Align(
                                alignment: Alignment.center,
                                child: Container(
                                  width: 72,
                                  height: 72,
                                  decoration: BoxDecoration(
                                    color: AppTheme.primary.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                  child: const Icon(
                                    Icons.forest_outlined,
                                    color: AppTheme.primary,
                                    size: 34,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 22),
                              Align(
                                alignment: Alignment.center,
                                child: Text(
                                  'Kamakura Connect',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.outfit(
                                    fontSize: 44,
                                    fontWeight: FontWeight.w700,
                                    height: 1.0,
                                    letterSpacing: -0.8,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Align(
                                alignment: Alignment.center,
                                child: Text(
                                  'Google または Slack でログインして始めます。',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                        color: Colors.black54,
                                        height: 1.7,
                                      ),
                                ),
                              ),
                              if (widget.appState.authErrorMessage != null) ...[
                                const SizedBox(height: 12),
                                Text(
                                  widget.appState.authErrorMessage!,
                                  style: const TextStyle(
                                    color: Color(0xFFC03C3C),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 20),
                              _LoginButton(
                                color: const Color(0xFF1A73E8),
                                icon: Icons.account_circle_outlined,
                                label: 'Googleでログイン',
                                onPressed: _submitGoogleDemo,
                              ),
                              const SizedBox(height: 12),
                              _LoginButton(
                                color: const Color(0xFF4A154B),
                                icon: Icons.tag,
                                label: 'Slackでログイン',
                                onPressed: _submitSlackDemo,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _submitSlackDemo() {
    widget.appState.loginWithSlackDemo(widget.appState.members.first.id);
  }

  void _submitGoogleDemo() {
    widget.appState.loginWithGoogleDemo(widget.appState.members.first.id);
  }
}

class _LoginButton extends StatelessWidget {
  const _LoginButton({
    required this.color,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final Color color;
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.colors});

  final double size;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: colors),
        ),
      ),
    );
  }
}
