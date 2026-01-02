import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../auth/auth_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);

    if (auth is! Authed) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final u = auth.user;
    final name = (u['name'] ?? '').toString();
    final email = (u['email'] ?? '').toString();
    final id = (u['id'] ?? '').toString();

    return Scaffold(
      appBar: AppBar(
        title: const Text('회원정보'),
        actions: [
          IconButton(
            onPressed: () => context.go('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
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
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CircleAvatar(
                          radius: 26,
                          child: Icon(Icons.person_outline),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name.isEmpty ? '이름 없음' : name,
                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                              ),
                              const SizedBox(height: 6),
                              Text('이메일: $email', style: const TextStyle(color: Color(0xFF374151))),
                              const SizedBox(height: 2),
                              Text('ID: $id', style: const TextStyle(color: Color(0xFF6B7280))),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton.icon(
                          onPressed: () => context.go('/edit-profile'),
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('이름 변경'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('빠른 메뉴', style: TextStyle(fontWeight: FontWeight.w900)),
                        const SizedBox(height: 10),
                        FilledButton.tonalIcon(
                          onPressed: () => context.go('/settings'),
                          icon: const Icon(Icons.logout),
                          label: const Text('로그아웃 / 회원탈퇴'),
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
