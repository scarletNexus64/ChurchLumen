import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/commissions_controller.dart';

class CommissionsView extends GetView<CommissionsController> {
  const CommissionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Commissions')),
      body: Obx(() {
        if (controller.isLoading.value && controller.commissions.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.commissions.isEmpty) {
          return const Center(
            child: Text('Aucune commission disponible pour le moment.'),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.loadData,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: controller.commissions.map((commission) {
              final isMember = controller.isMember(commission.id);
              final isProcessing =
                  controller.processingCommissionId.value == commission.id;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              commission.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Chip(
                            label: Text(
                              isMember
                                  ? controller.membershipRole(commission.id)
                                  : 'Disponible',
                            ),
                          ),
                        ],
                      ),
                      if (commission.description.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(commission.description),
                      ],
                      const SizedBox(height: 12),
                      Text(
                        '${controller.membersCount(commission.id)} membre(s) dans votre église',
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: isProcessing
                              ? null
                              : () => controller.toggleMembership(commission),
                          child: isProcessing
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(isMember ? 'Quitter' : 'Rejoindre'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }),
    );
  }
}
