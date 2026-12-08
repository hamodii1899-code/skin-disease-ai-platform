// pages/Main_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medicalapp/cubits/username_cubit.dart';

import 'package:medicalapp/pages/chat_bot_page.dart';
import 'package:medicalapp/pages/clinics_page.dart';
import 'package:medicalapp/pages/doctor_appointments_page.dart';
import 'package:medicalapp/pages/explore_page.dart';

import 'package:medicalapp/pages/user_clinics_page.dart';
import 'package:medicalapp/pages/user_appointments_page.dart';

import '../components/bottom_nav_bar.dart';
import 'home_page.dart';


class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final role = context.read<UsernameCubit>().getrole();

    /// ================= PAGES =================
    final List<Widget> pages = role == 'doctor'
        ? [
            HomePage(),
            const ClinicsPage(),
            const DoctorAppointmentsPage(), // 🩺 مواعيد الدكتور
            const ExpolrePage(),
          ]
        : [
            HomePage(),
            const UserClinicsPage(),
            const UserAppointmentsPage(),
            const ChatBotPage(),
            const ExpolrePage(),
          ];

    /// ================= NAV ITEMS =================
    final List<BottomNavItem> navItems = role == 'doctor'
        ? const [
            BottomNavItem(Icons.home, 'Home'),
            BottomNavItem(Icons.local_hospital, 'Clinics'),
            BottomNavItem(Icons.event, 'Appointments'), // ✅ أضفناه
            BottomNavItem(Icons.explore, 'Explore'),
          ]
        : const [
            BottomNavItem(Icons.home, 'Home'),
            BottomNavItem(Icons.local_hospital, 'Clinics'),
            BottomNavItem(Icons.event_note, 'Appointments'),
            BottomNavItem(Icons.smart_toy, 'ChatBot'),
            BottomNavItem(Icons.explore, 'Explore'),
          ];

    final safeIndex =
        _selectedIndex >= pages.length ? 0 : _selectedIndex;

    return Scaffold(
      body: pages[safeIndex],
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: safeIndex,
        onTap: _onItemTapped,
        items: navItems,
      ),
    );
  }
}
