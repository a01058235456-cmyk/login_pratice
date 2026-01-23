import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final idCtrl = TextEditingController(text: 'test@demo.com');
  final pwCtrl = TextEditingController(text: '1234');

  @override
  void dispose() {
    idCtrl.dispose();
    pwCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);

    ref.listen<AuthState>(authControllerProvider, (prev, next) {
      if (next is AuthError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.message),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        );
      }
    });

    final loading = auth is AuthLoading;
    final cs = Theme.of(context).colorScheme;

    // 베이스 톤(화이트/그린 포인트)
    const baseBg = Color(0xFFF5F7FB);
    const textMain = Color(0xFF0F172A); // slate-900
    const textSub = Color(0xFF64748B); // slate-500
    const fieldBg = Color(0xFFF8FAFC); // slate-50

    final cardBorder = cs.outlineVariant.withOpacity(0.65);

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          color: baseBg,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              cs.primary.withOpacity(0.10),
              baseBg,
              cs.primary.withOpacity(0.06),
            ],
            stops: const [0.0, 0.55, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // ===== 배경(고급스러운 블러 느낌 레이어) =====
            Positioned(
              top: -160,
              left: -140,
              child: _GlowBlob(
                size: 420,
                colors: [
                  cs.primary.withOpacity(0.22),
                  cs.primary.withOpacity(0.10),
                  Colors.transparent,
                ],
              ),
            ),
            Positioned(
              bottom: -210,
              right: -210,
              child: _GlowBlob(
                size: 520,
                colors: [
                  cs.primary.withOpacity(0.16),
                  cs.primary.withOpacity(0.06),
                  Colors.transparent,
                ],
              ),
            ),
            Positioned(
              top: 110,
              right: -120,
              child: _GlowBlob(
                size: 320,
                colors: [
                  Colors.white.withOpacity(0.40),
                  Colors.white.withOpacity(0.10),
                  Colors.transparent,
                ],
              ),
            ),

            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1F0B1220),
                            blurRadius: 36,
                            offset: Offset(0, 18),
                          ),
                          BoxShadow(
                            color: Color(0x0F0B1220),
                            blurRadius: 10,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Card(
                        elevation: 0,
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                          side: BorderSide(color: cardBorder),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // ===== 상단 헤더 =====
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 54,
                                    height: 54,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          cs.primary.withOpacity(0.22),
                                          cs.primary.withOpacity(0.10),
                                          Colors.white.withOpacity(0.35),
                                        ],
                                      ),
                                      border: Border.all(color: cardBorder),
                                    ),
                                    child: Stack(
                                      children: [
                                        Positioned(
                                          right: -10,
                                          top: -10,
                                          child: Container(
                                            width: 34,
                                            height: 34,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: cs.primary.withOpacity(0.12),
                                            ),
                                          ),
                                        ),
                                        Center(
                                          child: Icon(Icons.lock_rounded, color: cs.primary, size: 24),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: const [
                                        Text(
                                          '로그인',
                                          style: TextStyle(
                                            fontSize: 24,
                                            height: 1.1,
                                            fontWeight: FontWeight.w900,
                                            color: textMain,
                                            letterSpacing: -0.2,
                                          ),
                                        ),
                                        SizedBox(height: 6),
                                        Text(
                                          '계정으로 접속해 주세요.',
                                          style: TextStyle(
                                            color: textSub,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 14),

                              // ===== 더미 계정 안내 배지 =====
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                                decoration: BoxDecoration(
                                  color: fieldBg,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: cardBorder),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        color: cs.primary.withOpacity(0.10),
                                        border: Border.all(color: cs.primary.withOpacity(0.22)),
                                      ),
                                      child: Icon(Icons.info_outline_rounded, size: 16, color: cs.primary),
                                    ),
                                    const SizedBox(width: 10),
                                    const Expanded(
                                      child: Text(
                                        '더미 계정: test@demo.com / 1234',
                                        style: TextStyle(
                                          color: textSub,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.1,
                                        ),
                                      ),
                                    ),
                                    Icon(Icons.copy_rounded, size: 18, color: cs.primary.withOpacity(0.65)),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 16),

                              _NiceField(
                                label: '이메일(ID)',
                                hint: 'example@domain.com',
                                controller: idCtrl,
                                icon: Icons.alternate_email_rounded,
                                textInputAction: TextInputAction.next,
                                enabled: !loading,
                              ),
                              const SizedBox(height: 12),
                              _NiceField(
                                label: '비밀번호',
                                hint: '비밀번호를 입력해 주세요',
                                controller: pwCtrl,
                                icon: Icons.lock_rounded,
                                obscureText: true,
                                enabled: !loading,
                                onSubmitted: (_) {
                                  if (loading) return;
                                  final id = idCtrl.text.trim();
                                  final pw = pwCtrl.text.trim();
                                  ref.read(authControllerProvider.notifier).login(id, pw);
                                },
                              ),

                              const SizedBox(height: 18),

                              // ===== CTA 버튼(더 고급스럽게) =====
                              SizedBox(
                                height: 52,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(18),
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: loading
                                          ? [
                                        cs.primary.withOpacity(0.30),
                                        cs.primary.withOpacity(0.22),
                                      ]
                                          : [
                                        cs.primary,
                                        cs.primary.withOpacity(0.86),
                                      ],
                                    ),
                                    boxShadow: loading
                                        ? const []
                                        : [
                                      BoxShadow(
                                        color: cs.primary.withOpacity(0.22),
                                        blurRadius: 22,
                                        offset: const Offset(0, 14),
                                      ),
                                      const BoxShadow(
                                        color: Color(0x14000000),
                                        blurRadius: 14,
                                        offset: Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  child: FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      shadowColor: Colors.transparent,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                      textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                                    ),
                                    onPressed: loading
                                        ? null
                                        : () {
                                      final id = idCtrl.text.trim();
                                      final pw = pwCtrl.text.trim();
                                      ref.read(authControllerProvider.notifier).login(id, pw);
                                    },
                                    child: AnimatedSwitcher(
                                      duration: const Duration(milliseconds: 180),
                                      switchInCurve: Curves.easeOut,
                                      switchOutCurve: Curves.easeIn,
                                      child: loading
                                          ? Row(
                                        key: const ValueKey('loading'),
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: const [
                                          SizedBox(
                                            height: 18,
                                            width: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                            ),
                                          ),
                                          SizedBox(width: 10),
                                          Text('로그인 중...', style: TextStyle(color: Colors.white)),
                                        ],
                                      )
                                          : Row(
                                        key: const ValueKey('idle'),
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: const [
                                          Icon(Icons.login_rounded, size: 18, color: Colors.white),
                                          SizedBox(width: 8),
                                          Text('로그인', style: TextStyle(color: Colors.white)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 14),

                              // ===== 아래 링크 =====
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFFFFF),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: cardBorder),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text(
                                      '계정이 없으신가요? ',
                                      style: TextStyle(
                                        color: textSub,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    TextButton(
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                        textStyle: const TextStyle(fontWeight: FontWeight.w900),
                                        foregroundColor: cs.primary,
                                      ),
                                      onPressed: () => context.go('/register'),
                                      child: Row(
                                        children: const [
                                          Text('회원가입'),
                                          SizedBox(width: 6),
                                          Icon(Icons.arrow_forward_rounded, size: 16),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 8),

                              // 아주 얇은 푸터 느낌(과하지 않게)
                              const Center(
                                child: Text(
                                  'Secure Access',
                                  style: TextStyle(
                                    color: Color(0xFF94A3B8),
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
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
  }
}

/// 배경용 글로우 블랍
class _GlowBlob extends StatelessWidget {
  final double size;
  final List<Color> colors;

  const _GlowBlob({
    required this.size,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: colors,
          stops: const [0.0, 0.45, 1.0],
        ),
      ),
    );
  }
}

/// 로그인 UI용 "예쁜" 입력 필드(기능 동일, 디자인만 업그레이드)
class _NiceField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final IconData icon;
  final bool obscureText;
  final TextInputAction? textInputAction;
  final bool enabled;
  final void Function(String)? onSubmitted;

  const _NiceField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.icon,
    this.obscureText = false,
    this.textInputAction,
    this.enabled = true,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final border = cs.outlineVariant.withOpacity(0.70);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0B1220),
            blurRadius: 14,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        enabled: enabled,
        obscureText: obscureText,
        textInputAction: textInputAction,
        onSubmitted: onSubmitted,
        style: const TextStyle(
          color: Color(0xFF0F172A),
          fontWeight: FontWeight.w800,
          letterSpacing: -0.1,
        ),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 4, right: 4),
            child: Icon(icon),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 46),

          filled: true,
          fillColor: const Color(0xFFF8FAFC),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),

          // 라벨/힌트 톤
          labelStyle: const TextStyle(
            color: Color(0xFF64748B),
            fontWeight: FontWeight.w900,
          ),
          hintStyle: const TextStyle(
            color: Color(0xFF94A3B8),
            fontWeight: FontWeight.w700,
          ),

          // 라운드/보더 통일
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: cs.primary, width: 2.0),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: border.withOpacity(0.45)),
          ),

          // 아이콘 컬러
          prefixIconColor: const Color(0xFF64748B),
          floatingLabelStyle: TextStyle(
            color: cs.primary,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}
