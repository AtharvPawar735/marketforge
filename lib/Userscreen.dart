import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

import 'common.dart';
import 'Profilescreen.dart';

/// Bottom-nav home: Home, New analysis, History, Profile.
class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});
  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  int _index = 0;

  static const _titles = ['Launchpad', 'New analysis', 'Your reports', 'Profile'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index], style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: IndexedStack(index: _index, children: [
        HomeScreen(
          onNew: () => setState(() => _index = 1),
          onSeeAll: () => setState(() => _index = 2),
        ),
        const NewProductScreen(),
        const HistoryScreen(),
        const ProfileScreen(),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.add_circle_outline), selectedIcon: Icon(Icons.add_circle), label: 'New'),
          NavigationDestination(icon: Icon(Icons.history), label: 'History'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// New product form
// ---------------------------------------------------------------------------
class NewProductScreen extends StatefulWidget {
  const NewProductScreen({super.key});
  @override
  State<NewProductScreen> createState() => _NewProductScreenState();
}

class _NewProductScreenState extends State<NewProductScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _desc = TextEditingController();
  final _audience = TextEditingController();
  final _price = TextEditingController();
  String _category = 'Gadget';

  static const _categories = ['Gadget', 'Food & drink', 'App / software', 'Fashion', 'Other'];

  @override
  void dispose() {
    for (final c in [_name, _desc, _audience, _price]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    // TODO: POST /api/analysis, then pass the returned reportId to /progress.
    Navigator.pushNamed(context, '/progress', arguments: _name.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: PageWidth(
        child: Form(
          key: _form,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text(
              'Tell us about your product. Three AI agents will study competitors, '
              'find your edge, and write your launch plan.',
              style: TextStyle(color: AppColors.muted, height: 1.45),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Product name'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a product name' : null,
            ),
            const SizedBox(height: 16),
            const Text('Category', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in _categories)
                  ChoiceChip(
                    label: Text(c),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _desc,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'What does it do?',
                hintText: 'Key features, what problem it solves, how it is different',
                alignLabelWithHint: true,
              ),
              validator: (v) =>
                  (v == null || v.trim().length < 20) ? 'Write at least 20 characters' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _audience,
              decoration: const InputDecoration(
                labelText: 'Who is it for?',
                hintText: 'e.g. college students, 18–25',
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Describe your audience' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _price,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Expected price', prefixText: '₹ '),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a price' : null,
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Analyze product'),
            ),
          ]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Agent progress (simulated; replace the timer with polling GET /api/analysis/{id})
// ---------------------------------------------------------------------------
class AgentProgressScreen extends StatefulWidget {
  const AgentProgressScreen({super.key});
  @override
  State<AgentProgressScreen> createState() => _AgentProgressScreenState();
}

class _AgentProgressScreenState extends State<AgentProgressScreen> {
  int _step = 0; // 0..2 = agent running, 3 = finished
  Timer? _timer;

  static const _agents = [
    ('Market researcher', 'Searching the web for competing products'),
    ('Product strategist', 'Finding gaps and features that make you stand out'),
    ('Launch planner', 'Writing your launch and advertising plan'),
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (t) {
      if (!mounted) return;
      setState(() => _step++);
      if (_step >= 3) {
        t.cancel();
        Future.delayed(const Duration(milliseconds: 700), () {
          if (!mounted) return;
          final name = ModalRoute.of(context)?.settings.arguments ?? 'Your product';
          Navigator.pushReplacementNamed(context, '/report', arguments: name);
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = ModalRoute.of(context)?.settings.arguments as String? ?? 'your product';
    return Scaffold(
      appBar: AppBar(title: const Text('Analyzing')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: PageWidth(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Working on $name',
                style: const TextStyle(
                    fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.ink)),
            const SizedBox(height: 6),
            const Text('This usually takes under a minute.',
                style: TextStyle(color: AppColors.muted)),
            const SizedBox(height: 28),
            for (var i = 0; i < _agents.length; i++) ...[
              _AgentStep(
                title: _agents[i].$1,
                detail: _agents[i].$2,
                state: i < _step ? 2 : (i == _step ? 1 : 0),
              ),
              const SizedBox(height: 12),
            ],
          ]),
        ),
      ),
    );
  }
}

class _AgentStep extends StatelessWidget {
  final String title, detail;
  final int state; // 0 waiting, 1 running, 2 done
  const _AgentStep({required this.title, required this.detail, required this.state});

  @override
  Widget build(BuildContext context) {
    final Widget leading = switch (state) {
      2 => const Icon(Icons.check_circle, color: AppColors.success, size: 28),
      1 => const SizedBox(
          width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 3)),
      _ => const Icon(Icons.radio_button_unchecked, color: AppColors.line, size: 28),
    };
    return AppCard(
      child: Row(children: [
        leading,
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: state == 0 ? AppColors.muted : AppColors.ink)),
            const SizedBox(height: 2),
            Text(detail, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          ]),
        ),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// Report: 3 separate screens, one after another (Back / Next buttons)
// ---------------------------------------------------------------------------

/// Route '/report' opens this; it shows step 1 (Competitors).
class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final name = ModalRoute.of(context)?.settings.arguments as String? ?? 'Your product';
    return ReportStepScreen(step: 0, product: name);
  }
}

class ReportStepScreen extends StatelessWidget {
  final int step; // 0 = competitors, 1 = stand out, 2 = launch
  final String product;
  const ReportStepScreen({super.key, required this.step, required this.product});

  static const _steps = [
    ('Competitors', 'Who you are up against', competitorsMd),
    ('How to stand out', 'Gaps to use and features to add', strategyMd),
    ('Launch & ads', 'Your launch plan and advertising', launchMd),
  ];

  bool get _isLast => step == _steps.length - 1;

  void _next(BuildContext context) {
    if (_isLast) {
      Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ReportStepScreen(step: step + 1, product: product)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final (title, subtitle, markdown) = _steps[step];
    return Scaffold(
      appBar: AppBar(
        title: Text(product, style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Download PDF',
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: () => ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('PDF export coming soon'))),
          ),
        ],
      ),
      body: PageWidth(
        maxWidth: 720,
        child: Column(children: [
          // Progress: three segments
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: Row(children: [
              for (var i = 0; i < _steps.length; i++) ...[
                Expanded(
                  child: Container(
                    height: 5,
                    decoration: BoxDecoration(
                      color: i <= step ? AppColors.primary : AppColors.line,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                if (i < _steps.length - 1) const SizedBox(width: 6),
              ],
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Step ${step + 1} of ${_steps.length}',
                    style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                const SizedBox(height: 2),
                Text(title,
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.ink)),
                Text(subtitle, style: const TextStyle(color: AppColors.muted)),
              ]),
            ),
          ),
          Expanded(
            child: Markdown(
              data: markdown,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              styleSheet: MarkdownStyleSheet(
                h3: const TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.ink),
                p: const TextStyle(fontSize: 15, height: 1.5, color: AppColors.ink),
                listBullet: const TextStyle(fontSize: 15, color: AppColors.ink),
              ),
            ),
          ),
          // Navigation buttons
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(children: [
                if (step > 0) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Back'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: () => _next(context),
                    child: Text(_isLast ? 'Finish' : 'Next: ${_steps[step + 1].$1}'),
                  ),
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// History
// ---------------------------------------------------------------------------
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (mockReports.isEmpty) {
      return const Center(child: Text('No reports yet. Analyze your first product.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      itemCount: mockReports.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final r = mockReports[i];
        return PageWidth(
          child: AppCard(
            onTap: r.status == 'DONE'
                ? () => Navigator.pushNamed(context, '/report', arguments: r.product)
                : null,
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(r.product,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(r.date, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                ]),
              ),
              StatusChip(r.status),
            ]),
          ),
        );
      },
    );
  }
}