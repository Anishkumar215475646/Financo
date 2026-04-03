import 'package:financo/transcation.dart'; 
import 'package:financo/main.dart'; 
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; 

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final Color primaryColor = const Color.fromARGB(255, 233, 6, 157);
  List<Map<String, dynamic>> _transactions = [];
  List<double> _weeklyExpenses = List.filled(7, 0.0);

  double _totalBalance = 0.0;
  double _totalIncome = 0.0;
  double _totalExpense = 0.0;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() async {
    final data = await DatabaseHelper.instance.getAllTransactions();
    
    double tempIncome = 0.0;
    double tempExpense = 0.0;
    List<double> tempWeekly = List.filled(7, 0.0); 
    
    DateTime now = DateTime.now();
    DateTime startOfWeek = DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday - 1));

    for (var item in data) {
      double amount = item['amount'] is double 
          ? item['amount'] 
          : double.tryParse(item['amount'].toString()) ?? 0.0;

      if (item['type'] == 'Income') {
        tempIncome += amount;
      } else if (item['type'] == 'Expense') {
        tempExpense += amount;

        DateTime txDate = DateTime.parse(item['date']);
        if (txDate.isAfter(startOfWeek.subtract(const Duration(seconds: 1)))) {
          int dayIndex = txDate.weekday - 1; 
          tempWeekly[dayIndex] += amount;
        }
      }
    }

    setState(() {
      _transactions = List<Map<String, dynamic>>.from(data);
      _totalIncome = tempIncome;
      _totalExpense = tempExpense;
      _totalBalance = tempIncome - tempExpense;
      _weeklyExpenses = tempWeekly; 
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor, 
      body: CustomScrollView(
        slivers: [
          // 1. Animated App Bar with Summary
          SliverAppBar(
            expandedHeight: 120.0,
            floating: false,
            pinned: true,

            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: primaryColor,
                    child: const Icon(Icons.person, color: Color.fromARGB(255, 12, 1, 15), size: 20),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  "Anish", 
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)
                ),
              ],
            ),
            
            actions: [
              ValueListenableBuilder<ThemeMode>(
                valueListenable: themeNotifier,
                builder: (context, currentMode, child) {
                  return IconButton(
                    icon: Icon(
                      currentMode == ThemeMode.light ? Icons.dark_mode : Icons.light_mode,
                      color: Colors.white,
                    ),
                    onPressed: () {
                      themeNotifier.value = currentMode == ThemeMode.light 
                          ? ThemeMode.dark 
                          : ThemeMode.light;
                    },
                  );
                },
              )
            ],

            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [primaryColor, const Color.fromARGB(255, 180, 5, 120)],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    const Text("Total Balance", style: TextStyle(color: Colors.white70, fontSize: 16)),
                    const SizedBox(height: 8),
                    Text(
                      "₹${NumberFormat('#,##0.00').format(_totalBalance)}", 
                      style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, 5),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    _buildSummaryCard(
                          "Income", 
                          "₹${NumberFormat('#,##0').format(_totalIncome)}", 
                          Colors.green, 
                          Icons.arrow_upward,
                          isDarkMode
                        ),
                        const SizedBox(width: 15),
                        _buildSummaryCard(
                          "Expense", 
                          "₹${NumberFormat('#,##0').format(_totalExpense)}", 
                          Colors.red, 
                          Icons.arrow_downward,
                          isDarkMode
                        ),
                  ],
                ),
              ),
            ),
          ),
          

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(left: 20, right: 20, top: 20),
              child: Container(
                height: 220,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor, 
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("This Week's Expenses", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Theme.of(context).textTheme.bodyLarge?.color)),
                    const SizedBox(height: 20),
                    Expanded(
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: _weeklyExpenses.reduce((curr, next) => curr > next ? curr : next) > 0 
                              ? _weeklyExpenses.reduce((curr, next) => curr > next ? curr : next) * 1.2 
                              : 1000,
                          barTouchData: BarTouchData(enabled: true),
                          titlesData: FlTitlesData(
                            show: true,
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  const style = TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12);
                                  Widget text;
                                  switch (value.toInt()) {
                                    case 0: text = const Text('M', style: style); break;
                                    case 1: text = const Text('T', style: style); break;
                                    case 2: text = const Text('W', style: style); break;
                                    case 3: text = const Text('T', style: style); break;
                                    case 4: text = const Text('F', style: style); break;
                                    case 5: text = const Text('S', style: style); break;
                                    case 6: text = const Text('S', style: style); break;
                                    default: text = const Text('', style: style); break;
                                  }
                                  return SideTitleWidget( meta : meta, child: text);
                                },
                              ),
                            ),
                            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          ),
                          gridData: const FlGridData(show: false),
                          borderData: FlBorderData(show: false),
                          barGroups: List.generate(7, (index) {
                            return BarChartGroupData(
                              x: index,
                              barRods: [
                                BarChartRodData(
                                  toY: _weeklyExpenses[index],
                                  color: primaryColor,
                                  width: 15,
                                  borderRadius: BorderRadius.circular(5),
                                  backDrawRodData: BackgroundBarChartRodData(
                                    show: true,
                                    toY: _weeklyExpenses.reduce((curr, next) => curr > next ? curr : next) > 0 
                                      ? _weeklyExpenses.reduce((curr, next) => curr > next ? curr : next) * 1.2 
                                      : 1000,
                                    color: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade100,
                                  ),
                                ),
                              ],
                            );
                          }),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

     
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Recent Transactions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge?.color)),
                  TextButton(onPressed: () {}, child: const Text("See All")),
                ],
              ),
            ),
          ),

     
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final item = _transactions[index];
                final bool isExpense = item['type'] == 'Expense';
                final int transactionId = item['id'];

                return Dismissible(
                  key: Key(transactionId.toString()),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.red.shade400,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete_sweep, color: Colors.white, size: 30),
                  ),
                  onDismissed: (direction) async {
                    setState(() {
                      _transactions.removeWhere((item) => item['id'] == transactionId);
                    });

                    await DatabaseHelper.instance.deleteTransaction(transactionId);

                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text("Transaction Deleted! 🗑️"),
                        backgroundColor: Colors.red.shade600,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                    
                    _refreshData();
                  },
                  child: Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    elevation: 2,
                    color: Theme.of(context).cardColor, 
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isExpense ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1),
                        child: Icon(
                          isExpense ? Icons.arrow_downward : Icons.arrow_upward,
                          color: isExpense ? Colors.red : Colors.green,
                        ),
                      ),
                      title: Text(
                        item['category'] ?? 'General',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge?.color),
                      ),
                      subtitle: Text(
                        DateFormat('dd MMM yyyy').format(DateTime.parse(item['date'])),
                        style: const TextStyle(color: Colors.grey)
                      ),
                      trailing: Text(
                        "${isExpense ? '-' : '+'} ₹${item['amount']}",
                        style: TextStyle(
                          color: isExpense ? Colors.red : Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                );
              },
              childCount: _transactions.length, 
            ),
          ),
        ],
      ),
      
      
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddTransactionScreen()),
          );
          _refreshData(); 
        },
        backgroundColor: primaryColor,
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
    );
  }

  // Helper Widget
  Widget _buildSummaryCard(String title, String amount, Color color, IconData icon, bool isDarkMode) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white, 
          borderRadius: BorderRadius.circular(15),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.1),
              radius: 18,
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // BUG FIXED HERE: Hardcoded "Income" changed to "title"
                Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                Text(amount, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDarkMode ? Colors.white : Colors.black)),
              ],
            )
          ],
        ),
      ),
    );
  }
}