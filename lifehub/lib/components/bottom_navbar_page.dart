import 'package:flutter/material.dart';

import '../features/home/screen/home_screen.dart';
import '../features/profile/screen/profile_screen.dart';
import '../features/post/screen/create_post_screen.dart';
import 'app_colors.dart';
import 'lifehub_bottom_navbar.dart';

class BottomNavbarPage extends StatefulWidget {
  const BottomNavbarPage({super.key});

  @override
  State<BottomNavbarPage> createState() => _BottomNavbarPageState();
}

class _BottomNavbarPageState extends State<BottomNavbarPage> {
  int _currentIndex = 0;

  // 1. นำ pages ออกมาไว้นอกฟังก์ชัน build และเอา UniqueKey() ออก
  final List<Widget> _pages = const [
    HomeScreen(), // ไม่ต้องใช้ UniqueKey() แล้ว
    SizedBox(), // เป็นช่องว่างสำหรับปุ่มตรงกลาง
    _PlaceholderPage(title: 'Notifications'),
    ProfileScreen(),
  ];

  void _onItemTapped(int index) async {
    if (index == 1) {
      final result = await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const CreatePostScreen()),
      );

      if (result == true) {
        setState(() {
          _currentIndex = 0; // กลับหน้า Home
        });
      }
      return;
    }

    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 2. ใช้ IndexedStack เพื่อเก็บสถานะของแต่ละหน้าไว้ในหน่วยความจำ
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: LifehubBottomNavbar(
        currentIndex: _currentIndex,
        onTap: _onItemTapped,
        backgroundColor: AppColors.primaryOrange,
        selectedColor: Colors.blue,
        unselectedColor: Colors.black,
      ),
    );
  }
}

class _PlaceholderPage extends StatelessWidget {
  final String title;

  const _PlaceholderPage({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: Center(
        child: Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}