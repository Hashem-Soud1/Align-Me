import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Future<String> _getUsername() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 'User';

    final dn = user.displayName;
    if (dn != null && dn.trim().isNotEmpty) return dn.trim();

    final doc =
    await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    final name = doc.data()?['username']?.toString();
    if (name != null && name.trim().isNotEmpty) return name.trim();

    return user.email?.split('@').first ?? 'User';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      appBar: AppBar(
        elevation: 0,
        backgroundColor: theme.scaffoldBackgroundColor,
        titleSpacing: 18,
        title: FutureBuilder<String>(
          future: _getUsername(),
          builder: (context, snapshot) {
            final name = snapshot.data ?? '...';
            return Row(
              children: [
                Text(
                  'Hello $name ',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Text('👋', style: TextStyle(fontSize: 18)),
              ],
            );
          },
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 18),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(Icons.person, color: colors.onPrimaryContainer, size: 20),
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 80),

              _chartCard(context),

              const SizedBox(height: 150),

              _statsRow(context, good: 5, bad: 10),
              const SizedBox(height: 22),
              _statsRow(context, good: 5, bad: 10),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  // ================= CHART =================

  Widget _chartCard(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SizedBox(
      height: 170,
      child: BarChart(
        BarChartData(
          maxY: 60,
          minY: 0,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 10,
            getDrawingHorizontalLine: (v) => FlLine(
              color: colors.outlineVariant,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border(
              left: BorderSide(color: colors.outlineVariant),
              bottom: BorderSide(color: colors.outlineVariant),
            ),
          ),
          titlesData: FlTitlesData(
            rightTitles:
            const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles:
            const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 10,
                reservedSize: 34,
                getTitlesWidget: (value, meta) {
                  return Text(
                    '${value.toInt()}M',
                    style: TextStyle(
                      fontSize: 10,
                      color: colors.onBackground.withOpacity(0.6),
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 20,
                getTitlesWidget: (value, meta) {
                  final labels = ['18', '18', '18', '18', '8', '8', '8', '8'];
                  final i = value.toInt();
                  if (i < 0 || i >= labels.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      labels[i],
                      style: TextStyle(
                        fontSize: 10,
                        color: colors.onBackground.withOpacity(0.6),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: _barGroups(context),
          barTouchData: BarTouchData(enabled: false),
        ),
      ),
    );
  }

  List<BarChartGroupData> _barGroups(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final values = <double>[30, 40, 28, 27, 25, 42, 30, 20];

    return List.generate(values.length, (i) {
      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: values[i],
            width: 10,
            borderRadius: BorderRadius.circular(2),
            color: colors.primary,
          ),
        ],
      );
    });
  }

  // ================= STATS =================

  Widget _statsRow(BuildContext context,
      {required int good, required int bad}) {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 160,
            child: _statBox(context,
                title: 'Good Posture Per Day', value: good),
          ),
          const SizedBox(width: 26),
          SizedBox(
            width: 160,
            child:
            _statBox(context, title: 'Bad Posture Per Day', value: bad),
          ),
        ],
      ),
    );
  }

  Widget _statBox(BuildContext context,
      {required String title, required int value}) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: 46,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.secondary,
            borderRadius: BorderRadius.circular(2),
          ),
          child: Text(
            '$value',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: colors.onSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
