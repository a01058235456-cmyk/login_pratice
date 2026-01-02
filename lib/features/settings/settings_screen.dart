import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../auth/auth_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<bool> _confirm(
      BuildContext context, {
        required String title,
        required String body,
        required String okText,
      }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
        content: Text(body, style: const TextStyle(height: 1.4)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('취소')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(okText)),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final loading = auth is AuthLoading;

    ref.listen<AuthState>(authControllerProvider, (prev, next) {
      if (next is AuthError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.message)),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('설정')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('세션', style: TextStyle(fontWeight: FontWeight.w900)),
                        const SizedBox(height: 10),
                        FilledButton.tonalIcon(
                          onPressed: loading
                              ? null
                              : () async {
                            final ok = await _confirm(
                              context,
                              title: '로그아웃 하시겠습니까?',
                              body: '토큰과 로컬 캐시가 삭제되고 로그인 화면으로 이동합니다.',
                              okText: '로그아웃',
                            );
                            if (!ok) return;
                            await ref.read(authControllerProvider.notifier).logout();
                          },
                          icon: const Icon(Icons.logout),
                          label: const Text('로그아웃'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('계정', style: TextStyle(fontWeight: FontWeight.w900)),
                        const SizedBox(height: 10),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFDC2626),
                            foregroundColor: Colors.white,
                          ),
                          onPressed: loading
                              ? null
                              : () async {
                            final ok = await _confirm(
                              context,
                              title: '회원탈퇴 하시겠습니까?',
                              body: '계정이 삭제되며 복구할 수 없습니다. 계속하시겠습니까?',
                              okText: '탈퇴',
                            );
                            if (!ok) return;
                            await ref.read(authControllerProvider.notifier).deleteAccount();
                          },
                          icon: const Icon(Icons.person_off_outlined),
                          label: const Text('회원탈퇴'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
