// lib/pages/auth/account_page.dart
//
// AccountPage
//
// Responsibilities:
// - Display current user info
// - Allow upgrade from anonymous -> email/password
// - Allow sign out
//
// UX notes:
// - SafeArea + ConstrainedBox
// - Ellipsis for long UID/email
// - Proper confirmation before sign out

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/auth_provider.dart';
import 'upgrade_account_page.dart';
import 'auth_gate.dart';
import '../main_shell/main_shell_page.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Account', overflow: TextOverflow.ellipsis),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _InfoCard(
                    title: 'User ID',
                    value: user?.uid ?? '(not signed in)',
                    icon: Icons.badge_outlined,
                  ),
                  const SizedBox(height: 12),

                  _InfoCard(
                    title: 'Email',
                    value: user?.email ?? 'Guest (anonymous)',
                    icon: Icons.email_outlined,
                  ),
                  const SizedBox(height: 12),

                  _InfoCard(
                    title: 'Account Type',
                    value: auth.isAnonymous ? 'Guest Account' : 'Email Account',
                    icon: Icons.person_outline,
                  ),
                  const SizedBox(height: 24),

                  // Upgrade button only if anonymous
                  if (auth.isAnonymous) ...[
                    ElevatedButton.icon(
                      onPressed: auth.isBusy
                          ? null
                          : () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const UpgradeAccountPage(),
                                ),
                              );
                            },
                      icon: const Icon(Icons.upgrade),
                      label: const Text('Upgrade to Email Account'),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Sign out button
                  if (auth.isAnonymous) ...[
                    Text(
                      'Guest account does not support Sign Out.\n'
                      'Guest data is tied to this session. Upgrade to Email to keep your data permanently.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                  ] else ...[
                    // Sign out button (only for Email account)
                    OutlinedButton.icon(
                      onPressed: auth.isBusy
                          ? null
                          : () async {
                              final confirm = await _confirmSignOut(context);
                              if (confirm != true) return;

                              await auth.signOut();

                              if (!context.mounted) return;

                              // Clear stack -> go to AuthGate (no back to previous pages)
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (_) => AuthGate(
                                    signedInChild: const MainShellPage(),
                                  ),
                                ),
                                (route) => false,
                              );
                            },
                      icon: const Icon(Icons.logout),
                      label: const Text('Sign Out'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<bool?> _confirmSignOut(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out?'),
        content: const Text(
          'After signing out, you will need to sign in again or continue as guest.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _InfoCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.labelLarge,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(value, overflow: TextOverflow.ellipsis, maxLines: 2),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
