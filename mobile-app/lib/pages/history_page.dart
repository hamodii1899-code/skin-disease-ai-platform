// pages/history_page.dart
import 'package:flutter/material.dart';
import 'package:medicalapp/const.dart';

import '../components/history_list_view.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 80,
        centerTitle: true,
        title: const Text('My History', style: TextStyle(color: Colors.white)),
        backgroundColor: itemscolor,
        automaticallyImplyLeading: false,
      ),
      body: const SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 12,),
            HistoryListView(),
          ],
        ),
      ),
    );
  }
}