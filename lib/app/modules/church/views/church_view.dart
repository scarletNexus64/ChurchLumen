import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/church_controller.dart';

class ChurchView extends GetView<ChurchController> {
  const ChurchView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Église'),
      ),
      body: const Center(
        child: Text('Church View - À implémenter'),
      ),
    );
  }
}
