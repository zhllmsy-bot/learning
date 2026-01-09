import 'package:flutter/material.dart';
import 'package:learn/common/enum/analytics_enum.dart';
import 'package:learn/services/analytics_service.dart';
import 'home_screen.dart';
import 'category_screen.dart';
import 'review_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';
import 'chat_list_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // 底部导航栏项
  final List<Widget> _screens = [
    const ChatListScreen(),
    const CategoryScreen(),
    const SearchScreen(),
    const HomeScreen(),
    const ReviewScreen(),
    const ProfileScreen(),
  ];

  // 底部导航栏标题
  final List<String> _titles = ['聊天', '分类', '搜索', '首页', '待复习', '我的'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_currentIndex]), centerTitle: true),
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
          // 上报点击底部导航栏次数埋点
          AnalyticsService().logEvent(
            event: AnalyticsEvent.clickBottomNavCount,
            parameters: {AnalyticsParam.navIndex: index},
          );
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: '首页'),
          BottomNavigationBarItem(icon: Icon(Icons.category), label: '分类'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: '搜索'),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark), label: '待复习'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: '我的'),
        ],
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        elevation: 8.0,
      ),
    );
  }
}
