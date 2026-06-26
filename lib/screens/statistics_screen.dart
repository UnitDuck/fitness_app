import 'package:flutter/material.dart';
import '../utils/stats_engine.dart';
import '../widgets/bodyweight_chart.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  int _selectedWindow = 30; // Tracked active time window configuration: 30, 90, 180, or 0 (All)
  Map<DateTime, double> _weightTimeline = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshAnalyticsTimeline();
  }

  Future<void> _refreshAnalyticsTimeline() async {
    setState(() => _isLoading = true);
    final timelineData = await StatsEngine.getBodyweightTimeline(_selectedWindow);
    setState(() {
      _weightTimeline = timelineData;
      _isLoading = false;
    });
  }

  // Helper method to build each individual timeframe button with unified design borders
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
            // FIXED: Added adaptive borders for interactable buttons matching design logic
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
            // TOP CARD CONTAINER GAUGE BLOCK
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
                  
                  // Dynamic Chart Display Window Frame
                  _isLoading
                      ? const SizedBox(
                          height: 180,
                          child: Center(child: CircularProgressIndicator(color: Color(0xff94a3b7))),
                        )
                      : BodyweightChart(timelineData: _weightTimeline, activeDaysWindow: _selectedWindow),
                  
                  const SizedBox(height: 12),
                  const Divider(color: Colors.white12, height: 1),
                  const SizedBox(height: 12),

                  // THE INTERACTIVE TIMEFRAME SELECTOR TRACK DOCK DECK ROW
                  Container(
                    padding: const EdgeInsets.all(0),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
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
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Placeholder Title indicating where the upcoming custom individual lift rows go next
            const Text(
              'Exercise Performance',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.normal, color: Colors.white),
            ),
            const Divider(thickness: 1, endIndent: 0, indent: 0),
            const SizedBox(height: 8),
            const Center(
              child: Padding(
                padding: EdgeInsets.only(top: 40.0),
                child: Text('Exercise Delta Cards coming in Step 3...', style: TextStyle(color: Colors.white24)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}