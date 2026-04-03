import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:financo/transcation.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  final Color primaryColor = const Color.fromARGB(255, 233, 6, 157);
  
  List<FlSpot> _balanceSpots = const [FlSpot(0, 0)];
  double _minBalance = 0;
  double _maxBalance = 1000; 
  
  double targetAmount = 0.0; 
  String goalName = "Set Your Goal";
  String goalDesc = "Tap the edit icon to start saving";
  
  double savedAmount = 0.0;
  int noSpendStreak = 0;

  @override
  void initState() {
    super.initState();
    _loadRealData();
  }

  Future<void> _loadRealData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      targetAmount = prefs.getDouble('goalTarget') ?? 0.0;
      goalName = prefs.getString('goalName') ?? "Set Your Goal";
      goalDesc = prefs.getString('goalDesc') ?? "Tap the edit icon to start saving";
    });

    final data = await DatabaseHelper.instance.getAllTransactions();
    
    List<Map<String, dynamic>> sortedData = List.from(data);
    sortedData.sort((a, b) => DateTime.parse(a['date']).compareTo(DateTime.parse(b['date'])));

    double income = 0;
    double expense = 0;
    DateTime? lastExpenseDate;
    DateTime today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

    List<FlSpot> tempSpots = [];
    double runningBalance = 0;
    double minBal = 0;
    double maxBal = 0;

    tempSpots.add(const FlSpot(0, 0));

    for (int i = 0; i < sortedData.length; i++) {
      var item = sortedData[i];
      double amount = item['amount'] is double ? item['amount'] : double.tryParse(item['amount'].toString()) ?? 0.0;
      DateTime txDate = DateTime.parse(item['date']);
      DateTime txDay = DateTime(txDate.year, txDate.month, txDate.day);

      if (item['type'] == 'Income') {
        income += amount;
        runningBalance += amount;
      } else if (item['type'] == 'Expense') {
        expense += amount;
        runningBalance -= amount; 
        
        if (lastExpenseDate == null || txDay.isAfter(lastExpenseDate)) {
          lastExpenseDate = txDay;
        }
      }

      tempSpots.add(FlSpot((i + 1).toDouble(), runningBalance));

      if (runningBalance < minBal) minBal = runningBalance;
      if (runningBalance > maxBal) maxBal = runningBalance;
    }

    int streak = 0;
    if (lastExpenseDate != null) {
      streak = today.difference(lastExpenseDate).inDays;
      if (streak < 0) streak = 0; 
    } else if (data.isNotEmpty) {
      streak = 1; 
    }

    setState(() {
      savedAmount = income - expense;
      if (savedAmount < 0) savedAmount = 0; 
      noSpendStreak = streak;
      
      if (tempSpots.length > 1) {
        _balanceSpots = tempSpots;
        _minBalance = minBal < 0 ? minBal : 0;
        _maxBalance = maxBal > 0 ? maxBal * 1.2 : 1000; 
      }
    });
  }

  void _editGoalDialog() {
    TextEditingController nameController = TextEditingController(text: targetAmount == 0 ? "" : goalName);
    TextEditingController descController = TextEditingController(text: targetAmount == 0 ? "" : goalDesc);
    TextEditingController targetController = TextEditingController(text: targetAmount == 0 ? "" : targetAmount.toString());

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text("Set Dream Goal"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Goal Name (e.g., New Bike)"),
              ),
              TextField(
                controller: descController,
                decoration: const InputDecoration(labelText: "Short Description"),
              ),
              TextField(
                controller: targetController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Target Amount (₹)"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("CANCEL", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                SharedPreferences prefs = await SharedPreferences.getInstance();
                await prefs.setString('goalName', nameController.text.isEmpty ? "My Goal" : nameController.text);
                await prefs.setString('goalDesc', descController.text);
                await prefs.setDouble('goalTarget', double.tryParse(targetController.text) ?? 0.0);
                
                if (mounted) Navigator.pop(context);
                _loadRealData(); 
              },
              style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
              child: const Text("SAVE", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    Color textColor = isDarkMode ? Colors.white : Colors.black;

    double progress = 0.0;
    if (targetAmount > 0) {
      progress = savedAmount / targetAmount;
      if (progress > 1.0) progress = 1.0; 
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor, // Auto Background
      appBar: AppBar(
        title: const Text("Goals", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: isDarkMode ? const Color(0xFF121212) : primaryColor,
        foregroundColor: isDarkMode ? primaryColor : Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("My Dream Goal", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor, // Auto Card Color
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(goalName, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textColor)),
                            const SizedBox(height: 4),
                            Text(goalDesc, style: const TextStyle(color: Colors.grey, fontSize: 14)),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _editGoalDialog, 
                        icon: const Icon(Icons.edit_outlined, color: Colors.grey)
                      )
                    ],
                  ),
                  const SizedBox(height: 25),
                  
                  if (targetAmount == 0)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text("Set a target amount to see progress", style: TextStyle(color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600)),
                    )
                  else ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 12,
                        backgroundColor: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade200,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("₹${savedAmount.toInt()} Saved", style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
                        Text("Goal: ₹${targetAmount.toInt()}", style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text("${(progress * 100).toStringAsFixed(1)}% Achieved", style: const TextStyle(fontSize: 12, color: Colors.green)),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 35),
            Text("Budget Trend", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
            const SizedBox(height: 15),
            Container(
              height: 220,
              padding: const EdgeInsets.only(top: 25, bottom: 10, left: 10, right: 20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor, // Auto Card Color
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
              ),
              child: _balanceSpots.length <= 1 
                ? Center(child: Text("Add transactions to see the trend!", style: TextStyle(color: Colors.grey.shade500)))
                : LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: false), 
                      titlesData: const FlTitlesData(show: false), 
                      borderData: FlBorderData(show: false),
                      minX: 0,
                      maxX: (_balanceSpots.length - 1).toDouble(),
                      minY: _minBalance,
                      maxY: _maxBalance,
                      lineTouchData: LineTouchData(
                        touchTooltipData: LineTouchTooltipData(
                          getTooltipColor: (touchedSpot) => isDarkMode ? Colors.white : Colors.black87,
                          getTooltipItems: (touchedSpots) {
                            return touchedSpots.map((spot) {
                              return LineTooltipItem(
                                "₹${spot.y.toInt()}",
                                TextStyle(color: isDarkMode ? Colors.black : Colors.white, fontWeight: FontWeight.bold),
                              );
                            }).toList();
                          },
                        ),
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: _balanceSpots,
                          isCurved: true, 
                          color: primaryColor,
                          barWidth: 4,
                          isStrokeCapRound: true,
                          dotData: const FlDotData(show: false), 
                          belowBarData: BarAreaData(
                            show: true,
                            color: primaryColor.withOpacity(0.3), // Changed to withOpacity to support both modes
                          ),
                        ),
                      ],
                    ),
                  ),
            ),

            const SizedBox(height: 35),

            Text("Active Challenges", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.orange, Colors.deepOrange],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.orange.withOpacity(0.4), blurRadius: 10, offset: const Offset(0, 5))],
              ),
              child: Row(
                children: [
                  const Text("🔥", style: TextStyle(fontSize: 50)),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("No-Spend Streak!", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 5),
                        Text(
                          noSpendStreak == 0 
                            ? "Don't give up! Let's start a brand new saving streak tomorrow. You got this!"
                            : "Awesome! You haven't made any expenses for $noSpendStreak days straight. Keep it up!", 
                          style: const TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}