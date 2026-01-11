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
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        );
      }
    });

    final loading = auth is AuthLoading;
    final cs = Theme.of(context).colorScheme;

    final baseBg = const Color(0xFFF6F7FB);
    final cardBorder = cs.outlineVariant.withOpacity(0.75);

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
          ),
        ),
        child: Stack(
          children: [
            // ✅ 은은한 라디얼 하이라이트(배경이 훨씬 고급져 보임)
            Positioned(
              top: -120,
              left: -120,
              child: Container(
                width: 320,
                height: 320,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      cs.primary.withOpacity(0.18),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -160,
              right: -160,
              child: Container(
                width: 380,
                height: 380,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      cs.primary.withOpacity(0.10),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x12000000),
                          blurRadius: 22,
                          offset: Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Card(
                      elevation: 0,
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                        side: BorderSide(color: cardBorder),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // ✅ 상단 헤더
                            Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(18),
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        cs.primary.withOpacity(0.18),
                                        cs.primary.withOpacity(0.10),
                                      ],
                                    ),
                                    border: Border.all(color: cardBorder),
                                  ),
                                  child: Icon(Icons.lock_outline, color: cs.primary),
                                ),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '로그인',
                                        style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFF111827),
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        '계정으로 접속해 주세요.',
                                        style: TextStyle(
                                          color: Color(0xFF6B7280),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 14),

                            // ✅ 더미 계정 안내(정보 배지)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF9FAFB),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: cardBorder),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.info_outline, size: 18, color: Color(0xFF6B7280)),
                                  const SizedBox(width: 8),
                                  const Expanded(
                                    child: Text(
                                      '더미 계정: test@demo.com / 1234',
                                      style: TextStyle(
                                        color: Color(0xFF6B7280),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  // 복사 느낌(기능 추가 원치 않으면 아이콘만)
                                  Icon(Icons.copy_rounded, size: 18, color: cs.primary.withOpacity(0.65)),
                                ],
                              ),
                            ),

                            const SizedBox(height: 16),

                            _NiceField(
                              label: '이메일(ID)',
                              hint: 'example@domain.com',
                              controller: idCtrl,
                              icon: Icons.mail_outline,
                              textInputAction: TextInputAction.next,
                              enabled: !loading,
                            ),
                            const SizedBox(height: 10),
                            _NiceField(
                              label: '비밀번호',
                              hint: '비밀번호를 입력해 주세요',
                              controller: pwCtrl,
                              icon: Icons.lock_outline,
                              obscureText: true,
                              onSubmitted: (_) {
                                if (loading) return;
                                final id = idCtrl.text.trim();
                                final pw = pwCtrl.text.trim();
                                ref.read(authControllerProvider.notifier).login(id, pw);
                              },
                              enabled: !loading,
                            ),

                            const SizedBox(height: 16),

                            // ✅ 그라데이션 CTA 버튼(겉모습만 변경)
                            SizedBox(
                              height: 50,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  gradient: loading
                                      ? LinearGradient(
                                    colors: [
                                      cs.primary.withOpacity(0.30),
                                      cs.primary.withOpacity(0.22),
                                    ],
                                  )
                                      : LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      cs.primary,
                                      cs.primary.withOpacity(0.88),
                                    ],
                                  ),
                                  boxShadow: loading
                                      ? const []
                                      : const [
                                    BoxShadow(
                                      color: Color(0x1A000000),
                                      blurRadius: 16,
                                      offset: Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      if (loading) ...[
                                        const SizedBox(
                                          height: 18,
                                          width: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        const Text('로그인 중...', style: TextStyle(color: Colors.white)),
                                      ] else ...[
                                        const Icon(Icons.login_rounded, size: 18, color: Colors.white),
                                        const SizedBox(width: 8),
                                        const Text('로그인', style: TextStyle(color: Colors.white)),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            // ✅ 하단 링크 영역
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  '계정이 없으신가요? ',
                                  style: TextStyle(
                                    color: Color(0xFF6B7280),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                TextButton(
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    textStyle: const TextStyle(fontWeight: FontWeight.w900),
                                  ),
                                  onPressed: () => context.go('/register'),
                                  child: Text(
                                    '회원가입',
                                    style: TextStyle(color: cs.primary, fontWeight: FontWeight.w900),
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
              ),
            ),
          ],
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
    final border = cs.outlineVariant.withOpacity(0.85);

    return TextField(
      controller: controller,
      enabled: enabled,
      obscureText: obscureText,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      style: const TextStyle(
        color: Color(0xFF111827),
        fontWeight: FontWeight.w700,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),

        // ✅ 라벨/힌트 톤
        labelStyle: const TextStyle(
          color: Color(0xFF6B7280),
          fontWeight: FontWeight.w800,
        ),
        hintStyle: const TextStyle(
          color: Color(0xFF9CA3AF),
          fontWeight: FontWeight.w700,
        ),

        // ✅ 라운드/보더 통일
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: cs.primary, width: 1.8),
        ),

        // ✅ 아이콘 컬러
        prefixIconColor: const Color(0xFF6B7280),
        floatingLabelStyle: TextStyle(
          color: cs.primary,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
