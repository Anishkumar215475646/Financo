import 'package:financo/goal_screen.dart';
import 'package:financo/insight.dart';
import 'package:flutter/material.dart';
import 'package:financo/dash.dart'; 

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
 
  int _currentIndex = 0;


  final List<Widget> _screens = [
    const DashboardScreen(),
    const GoalsScreen(),     
    const InsightsScreen(), 
  ];

  final Color primaryColor = const Color.fromARGB(255, 233, 6, 157);

  @override
  Widget build(BuildContext context) {
    
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      
      body: _screens[_currentIndex],
      
     
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
    
          setState(() {
            _currentIndex = index;
          });
        },
        selectedItemColor: primaryColor,    

        unselectedItemColor: isDarkMode ? Colors.white54 : Colors.grey, 
        backgroundColor: Theme.of(context).cardColor, 
        
        showUnselectedLabels: true,
        elevation: 10,
        type: BottomNavigationBarType.fixed, 
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_filled),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.track_changes),
            label: 'Goals',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.insights), // Analytics/Insights icon
            label: 'Insights',
          ),
        ],
      ),
    );
  }
}