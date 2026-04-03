import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:financo/transcation.dart'; 

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  final Color primaryColor = const Color.fromARGB(255, 233, 6, 157);
  
  Map<String, double> categoryExpenses = {};
  Map<String, int> categoryFrequency = {};
  double totalExpense = 0.0;
  String topSpendCategory = "None";
  String mostFrequentCategory = "None";
  bool isLoading = true;
  String predictiveInsightText = "Analyzing your spending patterns...";

  @override
  void initState() {
    super.initState();
    _analyzeData();
  }

  Future<void> _analyzeData() async {
    final data = await DatabaseHelper.instance.getAllTransactions();
    Map<String, double> tempExpenses = {};
    Map<String, int> tempFreq = {};
    double tempTotal = 0.0;
    String currentDayName = DateFormat('EEEE').format(DateTime.now()); 
    Map<String, double> currentDayCategoryExpenses = {};

    for (var item in data) {
      if (item['type'] == 'Expense') {
        double amount = item['amount'] is double ? item['amount'] : double.tryParse(item['amount'].toString()) ?? 0.0;
        String category = item['category'] ?? 'Others';
        tempTotal += amount;
        tempExpenses[category] = (tempExpenses[category] ?? 0) + amount;
        tempFreq[category] = (tempFreq[category] ?? 0) + 1;

        if (item['date'] != null && item['date'].toString().isNotEmpty) {
          try {
            DateTime txDate = DateTime.parse(item['date'].toString());
            if (DateFormat('EEEE').format(txDate) == currentDayName) {
              currentDayCategoryExpenses[category] = (currentDayCategoryExpenses[category] ?? 0) + amount;
            }
          } catch (e) {
            debugPrint("Date parsing error: $e");
          }
        }
      }
    }

    String topSpend = "None";
    double maxSpend = 0;
    tempExpenses.forEach((cat, amt) {
      if (amt > maxSpend) { maxSpend = amt; topSpend = cat; }
    });

    String mostFreq = "None";
    int maxCount = 0;
    tempFreq.forEach((cat, count) {
      if (count > maxCount) { maxCount = count; mostFreq = cat; }
    });

    String smartInsight = "You're doing great with your expenses this week! Keep it up.";
    if (currentDayCategoryExpenses.isNotEmpty) {
      String topCategoryForToday = "None";
      double maxCatSpendToday = 0;
      currentDayCategoryExpenses.forEach((cat, amt) {
        if (amt > maxCatSpendToday) { maxCatSpendToday = amt; topCategoryForToday = cat; }
      });
      if (maxCatSpendToday > 0) {
        smartInsight = "You usually spend a lot on $topCategoryForToday on ${currentDayName}s! Keep an eye on your budget today.";
      }
    } else if (tempTotal > 0) {
      smartInsight = "Your highest spending overall is on $topSpend. Try to cut back a little to boost savings!";
    }

    setState(() {
      categoryExpenses = tempExpenses;
      categoryFrequency = tempFreq;
      totalExpense = tempTotal;
      topSpendCategory = topSpend;
      mostFrequentCategory = mostFreq;
      predictiveInsightText = smartInsight;
      isLoading = false;
    });
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Food': return Colors.orange;
      case 'Transport': return Colors.blue;
      case 'Shopping': return Colors.purple;
      case 'Bills': return Colors.red;
      case 'Health': return Colors.teal;
      case 'Entertainment': return Colors.pinkAccent;
      default: return Colors.grey;
    }
  }

  String _getCategoryEmoji(String category) {
    switch (category) {
      case 'Food': return '🍔';
      case 'Transport': return '🚗';
      case 'Shopping': return '🛍️';
      case 'Bills': return '📄';
      case 'Health': return '🏥';
      case 'Entertainment': return '🎬';
      default: return '💸';
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    Color textColor = isDarkMode ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("Smart Insights", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : totalExpense == 0 
          ? Center(child: Text("No expenses yet! Great job saving.", style: TextStyle(color: Colors.grey.shade500, fontSize: 16)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [primaryColor, Colors.purpleAccent],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: primaryColor.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.auto_awesome, color: Colors.white, size: 30),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Daily Prediction", style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 5),
                              Text(predictiveInsightText, style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.3)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),

                  Row(
                    children: [
                      Expanded(child: _buildSmartCard("Highest Spend", "$topSpendCategory ${_getCategoryEmoji(topSpendCategory)}", "₹${NumberFormat('#,##0').format(categoryExpenses[topSpendCategory] ?? 0)}", isDarkMode ? const Color(0xFF3A1A1E) : Colors.red.shade100, isDarkMode ? Colors.red.shade300 : Colors.red.shade700)),
                      const SizedBox(width: 15),
                      Expanded(child: _buildSmartCard("Most Frequent", "$mostFrequentCategory ${_getCategoryEmoji(mostFrequentCategory)}", "${categoryFrequency[mostFrequentCategory] ?? 0} times", isDarkMode ? const Color(0xFF1A2A3A) : Colors.blue.shade100, isDarkMode ? Colors.blue.shade300 : Colors.blue.shade700)),
                    ],
                  ),
                  const SizedBox(height: 35),

                  // DONUT CHART
                  Text("Expense Distribution", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
                  const SizedBox(height: 15),
                  Container(
                    height: 250,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor, // Auto Card Color
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text("Total Spent", style: TextStyle(color: Colors.grey, fontSize: 14)),
                            Text("₹${NumberFormat('#,##0').format(totalExpense)}", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textColor)),
                          ],
                        ),
                        PieChart(
                          PieChartData(
                            sectionsSpace: 4, 
                            centerSpaceRadius: 70, 
                            sections: categoryExpenses.entries.map((entry) {
                              final percentage = (entry.value / totalExpense) * 100;
                              return PieChartSectionData(
                                color: _getCategoryColor(entry.key),
                                value: entry.value,
                                title: '${percentage.toStringAsFixed(0)}%',
                                radius: 25, 
                                titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 35),

                  Text("Category Breakdown", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
                  const SizedBox(height: 15),
                  ...categoryExpenses.entries.map((entry) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor, // Auto Card Color
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 2))],
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: _getCategoryColor(entry.key).withOpacity(0.2),
                            child: Text(_getCategoryEmoji(entry.key), style: const TextStyle(fontSize: 20)),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Text(entry.key, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
                          ),
                          Text("₹${NumberFormat('#,##0').format(entry.value)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.red)),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
    );
  }

  Widget _buildSmartCard(String title, String mainText, String subText, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: textColor.withOpacity(0.8), fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(mainText, style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(subText, style: TextStyle(color: textColor, fontSize: 14)),
        ],
      ),
    );
  }
}