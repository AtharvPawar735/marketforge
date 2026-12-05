import 'package:flutter/material.dart';

import 'common.dart';

class _SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const _SectionTitle(this.text, {this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 28, bottom: 12),
        child: Row(children: [
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.ink)),
          ),
          if (trailing != null) trailing!,
        ]),
      );
}

// ---------------------------------------------------------------------------
// HOME
// Shows: greeting, main call-to-action, quick stats, how it works,
// recent reports, and a tip.
// ---------------------------------------------------------------------------
class HomeScreen extends StatelessWidget {
  final VoidCallback onNew, onSeeAll;
  const HomeScreen({super.key, required this.onNew, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    final done = mockReports.where((r) => r.status == 'DONE').length;
    final running = mockReports.where((r) => r.status == 'RUNNING').length;
    final recent = mockReports.take(3).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: PageWidth(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Hi, Aarav',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.ink)),
          const SizedBox(height: 4),
          const Text('Ready to launch something new?', style: TextStyle(color: AppColors.muted)),
          const SizedBox(height: 20),

          // Main call to action
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.ink,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.rocket_launch, color: Colors.white, size: 28),
              const SizedBox(height: 14),
              const Text('Plan your next launch',
                  style: TextStyle(
                      color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(
                'Three AI agents research competitors, find your edge and write your launch plan.',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.75), height: 1.45),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: onNew,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.ink,
                ),
                child: const Text('Analyze a product'),
              ),
            ]),
          ),

          // Quick stats
          const SizedBox(height: 16),
          Row(children: [
            _MiniStat('${mockReports.length}', 'Reports'),
            const SizedBox(width: 12),
            _MiniStat('$done', 'Completed'),
            const SizedBox(width: 12),
            _MiniStat('$running', 'In progress'),
          ]),

          // How it works
          const _SectionTitle('How it works'),
          const AppCard(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(children: [
              _HowRow(Icons.travel_explore, 'Market researcher',
                  'Finds competing products, prices and reviews'),
              Divider(height: 1, color: AppColors.line),
              _HowRow(Icons.lightbulb_outline, 'Product strategist',
                  'Spots gaps and suggests features that set you apart'),
              Divider(height: 1, color: AppColors.line),
              _HowRow(Icons.campaign_outlined, 'Launch planner',
                  'Builds your launch timeline and advertising plan'),
            ]),
          ),

          // Recent reports
          _SectionTitle('Recent reports',
              trailing: TextButton(onPressed: onSeeAll, child: const Text('See all'))),
          if (recent.isEmpty)
            AppCard(
              onTap: onNew,
              child: const Text('No reports yet. Tap here to analyze your first product.'),
            )
          else
            for (final r in recent) ...[
              AppCard(
                onTap: r.status == 'DONE'
                    ? () => Navigator.pushNamed(context, '/report', arguments: r.product)
                    : null,
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(r.product,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      const SizedBox(height: 2),
                      Text(r.date,
                          style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                    ]),
                  ),
                  StatusChip(r.status),
                ]),
              ),
              const SizedBox(height: 10),
            ],

          // Tip
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.tips_and_updates_outlined, color: AppColors.primary),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Describe features, audience and price in detail. '
                  'The more you share, the sharper the competitor results.',
                  style: TextStyle(height: 1.45, color: AppColors.ink),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String value, label;
  const _MiniStat(this.value, this.label);

  @override
  Widget build(BuildContext context) => Expanded(
        child: AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value,
                style: const TextStyle(
                    fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.ink)),
            Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          ]),
        ),
      );
}

class _HowRow extends StatelessWidget {
  final IconData icon;
  final String title, detail;
  const _HowRow(this.icon, this.title, this.detail);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(children: [
          CircleAvatar(
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(detail, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
            ]),
          ),
        ]),
      );
}

// ---------------------------------------------------------------------------
// PROFILE
// Shows: avatar, name/email, daily usage, settings, log out.
// ---------------------------------------------------------------------------
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name = 'Aarav Sharma';
  final String _email = 'aarav@mail.com';
  bool _emailAlerts = true;

  static const _usedToday = 2;
  static const _dailyLimit = 5;

  Future<void> _editName() async {
    final c = TextEditingController(text: _name);
    final saved = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit name'),
        content: TextField(controller: c, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, c.text.trim()),
              child: const Text('Save')),
        ],
      ),
    );
    // TODO: PUT /api/users/me
    if (saved != null && saved.isNotEmpty) setState(() => _name = saved);
  }

  Future<void> _changePassword() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Change password'),
        content: const Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(obscureText: true, decoration: InputDecoration(labelText: 'Current password')),
          SizedBox(height: 12),
          TextField(obscureText: true, decoration: InputDecoration(labelText: 'New password')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Update')),
        ],
      ),
    );
    // TODO: PUT /api/users/me/password
    if (ok == true && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Password updated')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final initials = _name.trim().split(' ').map((w) => w[0]).take(2).join().toUpperCase();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: PageWidth(
        child: Column(children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: AppColors.ink,
            child: Text(initials,
                style: const TextStyle(
                    color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 12),
          Text(_name,
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.ink)),
          Text(_email, style: const TextStyle(color: AppColors.muted)),
          const SizedBox(height: 24),

          // Daily usage (matches the per-user daily limit on the backend)
          AppCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Expanded(
                    child: Text('Analyses today',
                        style: TextStyle(fontWeight: FontWeight.w700))),
                Text('$_usedToday of $_dailyLimit',
                    style: const TextStyle(color: AppColors.muted)),
              ]),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: const LinearProgressIndicator(
                  value: _usedToday / _dailyLimit,
                  minHeight: 8,
                  backgroundColor: AppColors.line,
                ),
              ),
              const SizedBox(height: 8),
              const Text('The limit resets every day at midnight.',
                  style: TextStyle(color: AppColors.muted, fontSize: 13)),
            ]),
          ),
          const SizedBox(height: 16),

          // Settings
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(children: [
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: const Text('Edit name'),
                trailing: const Icon(Icons.chevron_right),
                onTap: _editName,
              ),
              const Divider(height: 1, color: AppColors.line),
              ListTile(
                leading: const Icon(Icons.lock_outline),
                title: const Text('Change password'),
                trailing: const Icon(Icons.chevron_right),
                onTap: _changePassword,
              ),
              const Divider(height: 1, color: AppColors.line),
              SwitchListTile(
                secondary: const Icon(Icons.notifications_none),
                title: const Text('Email me when a report is ready'),
                value: _emailAlerts,
                onChanged: (v) => setState(() => _emailAlerts = v),
              ),
              const Divider(height: 1, color: AppColors.line),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('About Launchpad'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showAboutDialog(
                  context: context,
                  applicationName: 'Launchpad',
                  applicationVersion: '1.0.0',
                  children: const [
                    Text('AI-powered product launch assistant. Results come from web data and '
                        'AI models, so please verify important details.'),
                  ],
                ),
              ),
            ]),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false),
            icon: const Icon(Icons.logout),
            label: const Text('Log out'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              foregroundColor: AppColors.danger,
              side: const BorderSide(color: AppColors.danger),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ]),
      ),
    );
  }
}