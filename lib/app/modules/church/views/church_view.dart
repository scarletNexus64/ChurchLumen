import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/church_controller.dart';

class ChurchView extends GetView<ChurchController> {
  const ChurchView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mon Église')),
      body: Obx(() {
        final church = controller.currentChurch.value;

        if (controller.isLoading.value && church == null) {
          return const Center(child: CircularProgressIndicator());
        }

        if (church == null) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Aucune église active',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Rejoins une église avec son code numérique.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: controller.joinCodeController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Code de l’église',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: controller.isJoining.value
                      ? null
                      : controller.joinChurch,
                  child: controller.isJoining.value
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Rejoindre'),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.loadChurchContext,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (controller.myChurches.length > 1) ...[
                DropdownButtonFormField<String>(
                  initialValue: church.id,
                  decoration: const InputDecoration(
                    labelText: 'Changer d’église',
                    border: OutlineInputBorder(),
                  ),
                  items: controller.myChurches
                      .map(
                        (item) => DropdownMenuItem(
                          value: item.id,
                          child: Text(item.title),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    final selected = controller.myChurches.firstWhereOrNull(
                      (item) => item.id == value,
                    );
                    if (selected != null) {
                      controller.switchChurch(selected);
                    }
                  },
                ),
                const SizedBox(height: 16),
              ],
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        church.title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _InfoChip(
                            label: 'Code',
                            value: '${church.code ?? '-'}',
                          ),
                          _InfoChip(label: 'Statut', value: church.status),
                          _InfoChip(
                            label: 'Ville',
                            value: church.city?.isNotEmpty == true
                                ? church.city!
                                : 'Non renseignée',
                          ),
                          _InfoChip(
                            label: 'Pays',
                            value: church.country?.isNotEmpty == true
                                ? church.country!
                                : 'Non renseigné',
                          ),
                        ],
                      ),
                      if (church.description?.isNotEmpty == true) ...[
                        const SizedBox(height: 12),
                        Text(church.description!),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      title: 'Membres',
                      value: '${church.membersCount}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      title: 'Admins',
                      value: '${church.adminsCount}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => controller.leaveChurch(church.id),
                icon: const Icon(Icons.logout),
                label: const Text('Quitter cette église'),
              ),
              const SizedBox(height: 24),
              const Text(
                'Membres',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              if (controller.isMembersLoading.value)
                const Center(child: CircularProgressIndicator())
              else if (controller.members.isEmpty)
                const Text('Aucun membre trouvé.')
              else
                ...controller.members
                    .take(10)
                    .map(
                      (member) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          child: Text(
                            member.name.isNotEmpty
                                ? member.name[0].toUpperCase()
                                : '?',
                          ),
                        ),
                        title: Text(
                          member.name.isNotEmpty
                              ? member.name
                              : member.phoneNumber,
                        ),
                        subtitle: Text(member.phoneNumber),
                      ),
                    ),
              const SizedBox(height: 24),
              const Text(
                'Sous-églises',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              if (controller.isSubChurchesLoading.value)
                const Center(child: CircularProgressIndicator())
              else if (controller.subChurches.isEmpty)
                const Text('Aucune sous-église enregistrée.')
              else
                ...controller.subChurches.map(
                  (item) => Card(
                    child: ListTile(
                      title: Text(item.title),
                      subtitle: Text(
                        [
                              if (item.city?.isNotEmpty == true) item.city!,
                              if (item.country?.isNotEmpty == true)
                                item.country!,
                            ].join(', ').isEmpty
                            ? 'Localisation non renseignée'
                            : [
                                if (item.city?.isNotEmpty == true) item.city!,
                                if (item.country?.isNotEmpty == true)
                                  item.country!,
                              ].join(', '),
                      ),
                      trailing: Text(item.status),
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final String value;

  const _InfoChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Chip(label: Text('$label: $value'));
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;

  const _StatCard({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(title),
          ],
        ),
      ),
    );
  }
}
