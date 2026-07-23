import 'package:flutter/material.dart';
import '../utils/stats_engine.dart';
import '../widgets/bodyweight_chart.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  int _selectedWindow = 30; // 30 (1M), 90 (3M), 180 (6M), 0 (ALL)
  Map<DateTime, double> _weightTimeline = {};
  List<ExerciseStats> _exerciseStats = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshAnalyticsTimeline();
  }

  Future<void> _refreshAnalyticsTimeline() async {
    setState(() => _isLoading = true);

    // Fetch both bodyweight timeline & calculated performance stats simultaneously
    final timelineData = await StatsEngine.getBodyweightTimeline(_selectedWindow);
    final statsData = await StatsEngine.getExercisePerformance(_selectedWindow);

    setState(() {
      _weightTimeline = timelineData;
      _exerciseStats = statsData;
      _isLoading = false;
    });
  }

  Widget _buildTimeframeButton(String label, int daysWindow) {
    final bool isActive = _selectedWindow == daysWindow;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (_selectedWindow != daysWindow) {
            setState(() => _selectedWindow = daysWindow);
            _refreshAnalyticsTimeline();
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? const Color(0xff94a3b7) : const Color(0xff4e5560),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isActive ? const Color.fromARGB(176, 184, 200, 221) : Colors.white12, 
              width: 1.5,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.black : Colors.white,
                fontWeight: FontWeight.normal,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExercisePerformanceCard(ExerciseStats stats) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      child: Material(
        color: const Color(0xff353e4a),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () {
            // Drill-down detailed chart logic can go here
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white12,
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stats.exerciseName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Best: ${stats.maxWeight}',
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: stats.isPositive
                            ? const Color(0xff2e4c3e)
                            : const Color(0xff4c2e2e),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        stats.delta,
                        style: TextStyle(
                          color: stats.isPositive
                              ? const Color(0xff81c784)
                              : const Color(0xffe57373),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.chevron_right,
                      color: Colors.white30,
                      size: 20,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff1a1e24),
      appBar: AppBar(
        title: const Text('Analytics', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
        centerTitle: true,
        backgroundColor: const Color(0xff1a1e24),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. TOP BODYWEIGHT CARD CONTAINER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: const Color(0xff353e4a),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Bodyweight',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.normal),
                  ),
                  const SizedBox(height: 16),
                  
                  _isLoading
                      ? const SizedBox(
                          height: 180,
                          child: Center(child: CircularProgressIndicator(color: Color(0xff94a3b7))),
                        )
                      : BodyweightChart(timelineData: _weightTimeline, activeDaysWindow: _selectedWindow),
                  
                  const SizedBox(height: 12),
                  const Divider(color: Colors.white12, height: 1),
                  const SizedBox(height: 12),

                  // TIMEFRAME SELECTOR ROW
                  Row(
                    children: [
                      _buildTimeframeButton('1M', 30),
                      const SizedBox(width: 10),
                      _buildTimeframeButton('3M', 90),
                      const SizedBox(width: 10),
                      _buildTimeframeButton('6M', 180),
                      const SizedBox(width: 10),
                      _buildTimeframeButton('ALL', 0),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // 2. EXERCISE PERFORMANCE CARDS SECTION
            const Text(
              'Exercise Performance',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.normal, color: Colors.white),
            ),
            const Divider(thickness: 1, endIndent: 0, indent: 0),
            const SizedBox(height: 12),

            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: CircularProgressIndicator(color: Color(0xff94a3b7)),
                ),
              )
            else if (_exerciseStats.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 32.0),
                  child: Text(
                    'No exercise data logged for this timeframe.',
                    style: TextStyle(color: Colors.white38, fontSize: 14),
                  ),
                ),
              )
            else
              ..._exerciseStats.map((stats) => _buildExercisePerformanceCard(stats)),
          ],
        ),
      ),
    );
  }
}