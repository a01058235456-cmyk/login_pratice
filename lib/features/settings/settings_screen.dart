import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart';
import '../../app/theme/theme_mode_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final cs = Theme.of(context).colorScheme;
    final isAuthed = auth is Authed;

    final mode = ref.watch(themeModeProvider);
    final themeCtrl = ref.read(themeModeProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('설정')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ✅ 테마(다크모드) 카드
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: cs.outlineVariant.withOpacity(0.9)),
                ),
                child: Column(
                  children: [
                    const ListTile(
                      leading: Icon(Icons.dark_mode_outlined),
                      title: Text('테마'),
                      subtitle: Text('시스템/라이트/다크 모드'),
                    ),
                    RadioListTile<ThemeMode>(
                      value: ThemeMode.system,
                      groupValue: mode,
                      onChanged: (v) => themeCtrl.setMode(v!),
                      title: const Text('시스템 설정 따르기'),
                    ),
                    RadioListTile<ThemeMode>(
                      value: ThemeMode.light,
                      groupValue: mode,
                      onChanged: (v) => themeCtrl.setMode(v!),
                      title: const Text('라이트 모드'),
                    ),
                    RadioListTile<ThemeMode>(
                      value: ThemeMode.dark,
                      groupValue: mode,
                      onChanged: (v) => themeCtrl.setMode(v!),
                      title: const Text('다크 모드'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // ✅ 계정 카드
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: cs.outlineVariant.withOpacity(0.9)),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.lock_reset_outlined),
                      title: const Text('비밀번호 변경'),
                      subtitle: Text(isAuthed ? '현재 계정의 비밀번호를 변경합니다.' : '로그인 후 이용할 수 있습니다.'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: !isAuthed
                          ? null
                          : () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (_) => const _ChangePasswordDialog(),
                        );

                        if (ok == true && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('비밀번호가 변경되었습니다.'),
                              behavior: SnackBarBehavior.floating,
                              margin: const EdgeInsets.all(12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          );
                        }
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: const Text('안내'),
                      subtitle: const Text('Mock 모드에서는 앱 실행 중에만 변경 사항이 유지될 수 있습니다.'),
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChangePasswordDialog extends ConsumerStatefulWidget {
  const _ChangePasswordDialog();

  @override
  ConsumerState<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends ConsumerState<_ChangePasswordDialog> {
  final curCtrl = TextEditingController();
  final newCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();

  bool loading = false;
  String? err;

  @override
  void dispose() {
    curCtrl.dispose();
    newCtrl.dispose();
    confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      err = null;
      loading = true;
    });

    final cur = curCtrl.text.trim();
    final next = newCtrl.text.trim();
    final confirm = confirmCtrl.text.trim();

    if (cur.isEmpty || next.isEmpty || confirm.isEmpty) {
      setState(() {
        err = '모든 칸을 입력해 주세요.';
        loading = false;
      });
      return;
    }
    if (next.length < 4) {
      setState(() {
        err = '새 비밀번호는 4자리 이상으로 입력해 주세요.';
        loading = false;
      });
      return;
    }
    if (next != confirm) {
      setState(() {
        err = '새 비밀번호 확인이 일치하지 않습니다.';
        loading = false;
      });
      return;
    }

    final ok = await ref.read(authControllerProvider.notifier).changePassword(
      currentPw: cur,
      newPw: next,
    );

    if (!mounted) return;

    setState(() => loading = false);

    if (!ok) {
      setState(() => err = '현재 비밀번호가 올바르지 않습니다.');
      return;
    }

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('비밀번호 변경', style: TextStyle(fontWeight: FontWeight.w900)),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: curCtrl,
              obscureText: true,
              enabled: !loading,
              decoration: const InputDecoration(
                labelText: '현재 비밀번호',
                prefixIcon: Icon(Icons.lock_outline),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: newCtrl,
              obscureText: true,
              enabled: !loading,
              decoration: const InputDecoration(
                labelText: '새 비밀번호',
                prefixIcon: Icon(Icons.lock_reset_outlined),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: confirmCtrl,
              obscureText: true,
              enabled: !loading,
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: '새 비밀번호 확인',
                prefixIcon: Icon(Icons.check_circle_outline),
              ),
            ),
            if (err != null) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  err!,
                  style: TextStyle(color: cs.error, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      actions: [
        TextButton(
          onPressed: loading ? null : () => Navigator.pop(context, false),
          child: const Text('취소'),
        ),
        FilledButton(
          onPressed: loading ? null : _submit,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            child: loading
                ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('변경'),
          ),
        ),
      ],
    );
  }
}
