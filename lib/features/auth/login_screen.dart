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

    return Scaffold(
      body: Container(
        // ✅ 배경: 아주 은은한 그라데이션 + 노이즈 느낌(단색보다 훨씬 “앱” 같아짐)
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              cs.primary.withOpacity(0.08),
              const Color(0xFFF6F7FB),
              cs.primary.withOpacity(0.05),
            ],
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              child: Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                  side: BorderSide(color: cs.outlineVariant.withOpacity(0.9)),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ✅ 상단 헤더(아이콘 + 타이틀)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: cs.primaryContainer,
                              borderRadius: BorderRadius.circular(16),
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
                                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  '계정으로 접속해 주세요.',
                                  style: TextStyle(color: Color(0xFF6B7280), fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // ✅ 더미 계정 안내(칩 느낌)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: cs.outlineVariant.withOpacity(0.9)),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.info_outline, size: 18, color: Color(0xFF6B7280)),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '더미 계정: test@demo.com / 1234',
                                style: TextStyle(
                                  color: Color(0xFF6B7280),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ✅ 입력창 스타일(배경+라운드+보더)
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

                      // ✅ 메인 CTA 버튼
                      FilledButton(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                              const SizedBox(width: 10),
                              const Text('로그인 중...'),
                            ] else ...[
                              const Icon(Icons.login_rounded, size: 18),
                              const SizedBox(width: 8),
                              const Text('로그인'),
                            ]
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // ✅ 하단: 회원가입 링크(텍스트버튼이지만 “링크”처럼)
                      TextButton(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          textStyle: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                        onPressed: () => context.go('/register'),
                        child: const Text('회원가입'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 로그인 UI용 "예쁜" 입력 필드(기능은 동일, 디자인만 통일)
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

    return TextField(
      controller: controller,
      enabled: enabled,
      obscureText: obscureText,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: cs.outlineVariant.withOpacity(0.9)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: cs.outlineVariant.withOpacity(0.9)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: cs.primary, width: 1.6),
        ),
      ),
    );
  }
}
