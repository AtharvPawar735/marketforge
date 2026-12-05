import 'package:flutter/material.dart';

class AppColors {
  static const ink = Color(0xFF14213D);
  static const primary = Color(0xFF2B59FF);
  static const bg = Color(0xFFF6F7FB);
  static const success = Color(0xFF1F9D6B);
  static const warning = Color(0xFFD9922B);
  static const danger = Color(0xFFD64550);
  static const muted = Color(0xFF6B7385);
  static const line = Color(0xFFE3E6EF);
}

/// Bordered white card, optionally tappable.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.line),
      ),
      child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
    );
  }
}

/// Keeps content readable on wide screens (web/tablet).
class PageWidth extends StatelessWidget {
  final double maxWidth;
  final Widget child;
  const PageWidth({super.key, this.maxWidth = 560, required this.child});

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child),
      );
}

class StatusChip extends StatelessWidget {
  final String status; // DONE, RUNNING, PENDING, FAILED
  const StatusChip(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final map = {
      'DONE': (AppColors.success, 'Completed'),
      'RUNNING': (AppColors.primary, 'Running'),
      'PENDING': (AppColors.warning, 'Waiting'),
      'FAILED': (AppColors.danger, 'Failed'),
    };
    final (color, label) = map[status] ?? (AppColors.muted, status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}

// ---------------- Mock data (replace with API calls later) ----------------

class ReportItem {
  final int id;
  final String product, user, status, date;
  const ReportItem(this.id, this.product, this.user, this.status, this.date);
}

const mockReports = [
  ReportItem(105, 'ProteinPop bars', 'Aarav Sharma', 'RUNNING', '05 Dec'),
  ReportItem(104, 'StudyBuddy app', 'Isha Patil', 'DONE', '04 Dec'),
  ReportItem(103, 'AquaSense bottle', 'Rohan Mehta', 'DONE', '04 Dec'),
  ReportItem(102, 'FitBand Lite', 'Neha Kulkarni', 'FAILED', '03 Dec'),
  ReportItem(101, 'GreenCrate meal kit', 'Aarav Sharma', 'DONE', '02 Dec'),
];

class UserItem {
  final String name, email, joined;
  final int reports;
  bool blocked;
  UserItem(this.name, this.email, this.joined, this.reports, {this.blocked = false});
}

List<UserItem> sampleUsers() => [
      UserItem('Aarav Sharma', 'aarav@mail.com', '12 Nov', 5),
      UserItem('Isha Patil', 'isha@mail.com', '18 Nov', 3),
      UserItem('Rohan Mehta', 'rohan@mail.com', '25 Nov', 2),
      UserItem('Neha Kulkarni', 'neha@mail.com', '01 Dec', 1, blocked: true),
    ];

const competitorsMd = '''
### 1. FitBand Pro
**Price:** ₹2,999  |  **Audience:** Gym-goers, 18–35

**Strengths:** 14-day battery, strong app ecosystem

**Weaknesses:** Weak sleep tracking, no Hindi support

### 2. PulseOne
**Price:** ₹1,799  |  **Audience:** Budget buyers

**Strengths:** Low price, bright display

**Weaknesses:** Inaccurate heart-rate readings, poor reviews on strap quality

### 3. WristWise
**Price:** ₹4,499  |  **Audience:** Working professionals

**Strengths:** Premium look, calendar and call alerts

**Weaknesses:** Expensive, battery lasts only 3 days
''';

const strategyMd = '''
### Gaps in the market
- No product under ₹2,500 offers accurate sleep tracking
- Regional language support is missing in almost every competitor

### Features to add
- **Sleep score** with a weekly report
- **Hindi and Marathi** interface
- **Replaceable straps** sold separately

### Your unique selling points
1. Best sleep tracking under ₹2,500
2. Built for Indian users: local languages and local diet tips
3. 10-day battery at a budget price

### Pricing advice
Launch at ₹2,299 with an early-bird price of ₹1,999 for the first 500 buyers.
''';

const launchMd = '''
### Summary
Your product fits between budget and premium bands. Compete on sleep tracking and language support, not on price alone.

### Launch plan
**Pre-launch (4 weeks)**
- Build a landing page with an email waitlist
- Send 20 units to fitness micro-influencers

**Launch week**
- Go live on Amazon and your own site
- Early-bird offer for the first 500 buyers

**Post-launch (8 weeks)**
- Collect reviews and answer every negative one
- Release a firmware update based on feedback

### Advertising plan
- **Instagram Reels (40%)**: sleep-score demo videos
- **YouTube creators (30%)**: honest review partnerships
- **Google Search ads (20%)**: "best fitness band under 2500"
- **Offline college fests (10%)**: demo stalls

### Sample ad copy
*"Sleep better. Train smarter. Under ₹2,500."*
''';