import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'common.dart';

/// Admin area: side rail on wide screens, bottom bar on phones.
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  static const _titles = ['Overview', 'Reports', 'Users', 'Agent monitor'];
  static const _icons = [
    Icons.dashboard_outlined,
    Icons.description_outlined,
    Icons.people_outline,
    Icons.monitor_heart_outlined,
  ];

  final _pages = const [OverviewPage(), ReportsPage(), UsersPage(), AgentMonitorPage()];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 800;
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index], style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false),
          ),
        ],
      ),
      body: Row(children: [
        if (wide)
          NavigationRail(
            backgroundColor: Colors.white,
            selectedIndex: _index,
            labelType: NavigationRailLabelType.all,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: [
              for (var i = 0; i < _titles.length; i++)
                NavigationRailDestination(icon: Icon(_icons[i]), label: Text(_titles[i])),
            ],
          ),
        Expanded(child: _pages[_index]),
      ]),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: [
                for (var i = 0; i < _titles.length; i++)
                  NavigationDestination(icon: Icon(_icons[i]), label: _titles[i]),
              ],
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// Overview: stat cards + line chart + pie chart
// ---------------------------------------------------------------------------
class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth >= 800;
      final statWidth = wide ? (c.maxWidth - 40 - 36) / 4 : (c.maxWidth - 40 - 12) / 2;

      Widget stat(String label, String value, IconData icon, Color color) => SizedBox(
            width: statWidth,
            child: AppCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(icon, color: color),
                const SizedBox(height: 12),
                Text(value,
                    style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.ink)),
                Text(label, style: const TextStyle(color: AppColors.muted)),
              ]),
            ),
          );

      final lineCard = AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Reports per day',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 16),
          const SizedBox(height: 220, child: _ReportsLineChart()),
        ]),
      );
      final pieCard = AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Success vs failed',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 16),
          const SizedBox(height: 180, child: _SuccessPieChart()),
          const SizedBox(height: 12),
          const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _Legend(AppColors.success, 'Completed'),
            SizedBox(width: 16),
            _Legend(AppColors.danger, 'Failed'),
          ]),
        ]),
      );

      return SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Wrap(spacing: 12, runSpacing: 12, children: [
            stat('Users', '128', Icons.people_outline, AppColors.primary),
            stat('Reports', '342', Icons.description_outlined, AppColors.ink),
            stat('Completed', '311', Icons.check_circle_outline, AppColors.success),
            stat('Failed', '31', Icons.error_outline, AppColors.danger),
          ]),
          const SizedBox(height: 16),
          if (wide)
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(flex: 3, child: lineCard),
              const SizedBox(width: 16),
              Expanded(flex: 2, child: pieCard),
            ])
          else ...[
            lineCard,
            const SizedBox(height: 16),
            pieCard,
          ],
        ]),
      );
    });
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend(this.color, this.label);

  @override
  Widget build(BuildContext context) => Row(children: [
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
      ]);
}

class _ReportsLineChart extends StatelessWidget {
  const _ReportsLineChart();

  static const _days = ['Fri', 'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu'];
  static const _values = [12.0, 18, 9, 24, 31, 27, 35];

  @override
  Widget build(BuildContext context) {
    const hidden = AxisTitles(sideTitles: SideTitles(showTitles: false));
    return LineChart(LineChartData(
      minY: 0,
      gridData: const FlGridData(drawVerticalLine: false),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        topTitles: hidden,
        rightTitles: hidden,
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 32)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 1,
            getTitlesWidget: (v, meta) {
              final i = v.toInt();
              if (i < 0 || i >= _days.length) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(_days[i], style: const TextStyle(fontSize: 12)),
              );
            },
          ),
        ),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: [for (var i = 0; i < _values.length; i++) FlSpot(i.toDouble(), _values[i].toDouble())],
          isCurved: true,
          color: AppColors.primary,
          barWidth: 3,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(show: true, color: AppColors.primary.withValues(alpha: 0.1)),
        ),
      ],
    ));
  }
}

class _SuccessPieChart extends StatelessWidget {
  const _SuccessPieChart();

  @override
  Widget build(BuildContext context) {
    return PieChart(PieChartData(
      sectionsSpace: 3,
      centerSpaceRadius: 42,
      sections: [
        PieChartSectionData(
          value: 311,
          color: AppColors.success,
          title: '91%',
          radius: 40,
          titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
        PieChartSectionData(
          value: 31,
          color: AppColors.danger,
          title: '9%',
          radius: 40,
          titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ],
    ));
  }
}

// ---------------------------------------------------------------------------
// Reports table with delete
// ---------------------------------------------------------------------------
class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});
  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  late final List<ReportItem> _reports = List.of(mockReports);

  Future<void> _delete(ReportItem r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete this report?'),
        content: Text('"${r.product}" by ${r.user} will be removed permanently.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    // TODO: DELETE /api/admin/reports/{id}
    if (ok == true) setState(() => _reports.remove(r));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width - 40),
            child: DataTable(
              columns: const [
                DataColumn(label: Text('ID')),
                DataColumn(label: Text('Product')),
                DataColumn(label: Text('User')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('Date')),
                DataColumn(label: Text('')),
              ],
              rows: [
                for (final r in _reports)
                  DataRow(cells: [
                    DataCell(Text('#${r.id}')),
                    DataCell(Text(r.product, style: const TextStyle(fontWeight: FontWeight.w600))),
                    DataCell(Text(r.user)),
                    DataCell(StatusChip(r.status)),
                    DataCell(Text(r.date)),
                    DataCell(Row(children: [
                      IconButton(
                        tooltip: 'View',
                        icon: const Icon(Icons.visibility_outlined),
                        onPressed: r.status == 'DONE'
                            ? () => Navigator.pushNamed(context, '/report', arguments: r.product)
                            : null,
                      ),
                      IconButton(
                        tooltip: 'Delete',
                        icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                        onPressed: () => _delete(r),
                      ),
                    ])),
                  ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Users with block / unblock
// ---------------------------------------------------------------------------
class UsersPage extends StatefulWidget {
  const UsersPage({super.key});
  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  final _users = sampleUsers();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: _users.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final u = _users[i];
        return PageWidth(
          maxWidth: 720,
          child: AppCard(
            child: Row(children: [
              CircleAvatar(
                backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                child: Text(u.name[0],
                    style: const TextStyle(
                        color: AppColors.primary, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(u.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text('${u.email}  ·  ${u.reports} reports  ·  joined ${u.joined}',
                      style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                ]),
              ),
              Column(children: [
                Switch(
                  value: u.blocked,
                  activeThumbColor: AppColors.danger,
                  // TODO: PUT /api/admin/users/{id}/block
                  onChanged: (v) => setState(() => u.blocked = v),
                ),
                Text(u.blocked ? 'Blocked' : 'Active',
                    style: TextStyle(
                        fontSize: 11, color: u.blocked ? AppColors.danger : AppColors.muted)),
              ]),
            ]),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Agent monitor: bar chart, failure rates, LLM provider usage
// ---------------------------------------------------------------------------
class AgentMonitorPage extends StatelessWidget {
  const AgentMonitorPage({super.key});

  static const _agents = [
    ('Researcher', 14.2, 342, 6.1),
    ('Strategist', 8.4, 336, 2.4),
    ('Planner', 10.9, 328, 3.0),
  ];
  static const _providers = [
    ('Groq', 0.74),
    ('Gemini', 0.19),
    ('OpenRouter', 0.07),
  ];

  @override
  Widget build(BuildContext context) {
    const hidden = AxisTitles(sideTitles: SideTitles(showTitles: false));
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: PageWidth(
        maxWidth: 900,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          AppCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Average time per agent (seconds)',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 16),
              SizedBox(
                height: 220,
                child: BarChart(BarChartData(
                  gridData: const FlGridData(drawVerticalLine: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: hidden,
                    rightTitles: hidden,
                    leftTitles:
                        const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 32)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (v, meta) => Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(_agents[v.toInt()].$1, style: const TextStyle(fontSize: 12)),
                        ),
                      ),
                    ),
                  ),
                  barGroups: [
                    for (var i = 0; i < _agents.length; i++)
                      BarChartGroupData(x: i, barRods: [
                        BarChartRodData(
                          toY: _agents[i].$2,
                          color: AppColors.primary,
                          width: 28,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ]),
                  ],
                )),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Reliability',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 12),
              for (final a in _agents)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(children: [
                    Expanded(child: Text(a.$1, style: const TextStyle(fontWeight: FontWeight.w600))),
                    Text('${a.$3} runs', style: const TextStyle(color: AppColors.muted)),
                    const SizedBox(width: 16),
                    Text('${a.$4}% failed',
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: a.$4 > 5 ? AppColors.danger : AppColors.success)),
                  ]),
                ),
            ]),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Which AI provider answered',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 4),
              const Text('Shows how often the app fell back to a backup provider.',
                  style: TextStyle(color: AppColors.muted, fontSize: 13)),
              const SizedBox(height: 12),
              for (final p in _providers)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(children: [
                    SizedBox(width: 100, child: Text(p.$1)),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: p.$2,
                          minHeight: 10,
                          backgroundColor: AppColors.line,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text('${(p.$2 * 100).round()}%'),
                  ]),
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}