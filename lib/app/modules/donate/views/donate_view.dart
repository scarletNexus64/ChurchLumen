import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../controllers/donate_controller.dart';

class DonateView extends GetView<DonateController> {
  const DonateView({super.key});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.decimalPattern('fr');
    final dateFormat = DateFormat('dd MMM yyyy, HH:mm', 'fr');

    return Scaffold(
      appBar: AppBar(title: const Text('Dons')),
      body: Obx(() {
        if (controller.isLoading.value && controller.donations.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return RefreshIndicator(
          onRefresh: controller.loadData,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _DonationHeroCard(
                totalMyDonations: _formatAmount(
                  currencyFormat,
                  controller.totalMyDonations,
                ),
                thisMonthDonations: _formatAmount(
                  currencyFormat,
                  controller.thisMonthMyDonations,
                ),
                churchTotal: _formatAmount(
                  currencyFormat,
                  _toDouble(controller.stats['total_sum']),
                ),
                donationsCount: controller.donations.length,
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Faire un don',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: const [1000, 2500, 5000, 10000]
                            .map((value) => _QuickAmountChip(value: value))
                            .toList(),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: controller.amountController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Montant',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String?>(
                        initialValue: controller.selectedCategoryId.value,
                        decoration: const InputDecoration(
                          labelText: 'Catégorie',
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('Aucune catégorie'),
                          ),
                          ...controller.categories.map(
                            (item) => DropdownMenuItem(
                              value: item.id,
                              child: Text(item.name),
                            ),
                          ),
                        ],
                        onChanged: (value) =>
                            controller.selectedCategoryId.value = value,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: controller.selectedGateway.value,
                        decoration: const InputDecoration(
                          labelText: 'Canal',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'CASH', child: Text('Cash')),
                          DropdownMenuItem(
                            value: 'MOMO',
                            child: Text('MTN MoMo'),
                          ),
                          DropdownMenuItem(
                            value: 'OM',
                            child: Text('Orange Money'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            controller.selectedGateway.value = value;
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: controller.messageController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Message',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: controller.isSubmitting.value
                              ? null
                              : controller.submitDonation,
                          child: controller.isSubmitting.value
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Envoyer le don'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      title: 'Total eglise',
                      value: _formatAmount(
                        currencyFormat,
                        _toDouble(controller.stats['total_sum']),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      title: 'Mes dons',
                      value: '${controller.donations.length}',
                    ),
                  ),
                  if (controller.canViewChurchHistory) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        title: 'Confirmes',
                        value: '${controller.completedChurchDonationsCount}',
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Mon historique de dons',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              if (controller.donations.isEmpty)
                const Text('Aucun don enregistré pour le moment.')
              else
                ...controller.donations.map(
                  (item) => _DonationTile(
                    amountLabel: _formatAmount(currencyFormat, item.amount),
                    title: item.category?.name ?? 'Don libre',
                    subtitle: [
                      _gatewayLabel(item.gateway),
                      if (item.message?.trim().isNotEmpty == true)
                        item.message!.trim(),
                      if (item.createdAt != null)
                        dateFormat.format(item.createdAt!.toLocal()),
                    ].join(' • '),
                    trailing: item.withdrawed
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : const Icon(Icons.schedule),
                    extra: item.gatewayTransactionId?.trim().isNotEmpty == true
                        ? 'Transaction: ${item.gatewayTransactionId}'
                        : null,
                  ),
                ),
              if (controller.canViewChurchHistory) ...[
                const SizedBox(height: 20),
                const Text(
                  'Historique recent de l\'eglise',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                if (controller.recentChurchDonations.isEmpty)
                  const Text('Aucun don global disponible pour le moment.')
                else
                  ...controller.recentChurchDonations.map(
                    (item) => _DonationTile(
                      amountLabel: _formatAmount(currencyFormat, item.amount),
                      title: item.user.name.isNotEmpty
                          ? item.user.name
                          : item.user.phoneNumber,
                      subtitle: [
                        item.category?.name ?? 'Don libre',
                        _gatewayLabel(item.gateway),
                        if (item.createdAt != null)
                          dateFormat.format(item.createdAt!.toLocal()),
                      ].join(' • '),
                      trailing: item.withdrawed
                          ? const Icon(
                              Icons.verified_rounded,
                              color: Colors.green,
                            )
                          : const Icon(Icons.pending_outlined),
                      extra: item.message?.trim().isNotEmpty == true
                          ? item.message!.trim()
                          : null,
                    ),
                  ),
              ],
            ],
          ),
        );
      }),
    );
  }

  String _formatAmount(NumberFormat formatter, double amount) {
    return '${formatter.format(amount.round())} XAF';
  }

  double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  String _gatewayLabel(String gateway) {
    switch (gateway) {
      case 'MOMO':
        return 'MTN MoMo';
      case 'OM':
        return 'Orange Money';
      case 'CARD':
        return 'Carte';
      case 'CASH':
        return 'Cash';
      default:
        return gateway;
    }
  }
}

class _QuickAmountChip extends GetView<DonateController> {
  final int value;

  const _QuickAmountChip({required this.value});

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text('$value XAF'),
      onPressed: () => controller.applyQuickAmount(value),
    );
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
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(title),
          ],
        ),
      ),
    );
  }
}

class _DonationHeroCard extends StatelessWidget {
  final String totalMyDonations;
  final String thisMonthDonations;
  final String churchTotal;
  final int donationsCount;

  const _DonationHeroCard({
    required this.totalMyDonations,
    required this.thisMonthDonations,
    required this.churchTotal,
    required this.donationsCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF0F766E), Color(0xFF115E59)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Centre des dons',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$donationsCount contribution${donationsCount > 1 ? 's' : ''} enregistree${donationsCount > 1 ? 's' : ''}',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.9)),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _HeroMetric(label: 'Mon total', value: totalMyDonations),
              _HeroMetric(label: 'Ce mois', value: thisMonthDonations),
              _HeroMetric(label: 'Total eglise', value: churchTotal),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  final String label;
  final String value;

  const _HeroMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.85)),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _DonationTile extends StatelessWidget {
  final String amountLabel;
  final String title;
  final String subtitle;
  final Widget trailing;
  final String? extra;

  const _DonationTile({
    required this.amountLabel,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.extra,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(subtitle),
            if (extra?.trim().isNotEmpty == true) ...[
              const SizedBox(height: 4),
              Text(
                extra!,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ],
        ),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE6FFFA),
          child: Text(
            amountLabel.split(' ').first,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F766E),
            ),
          ),
        ),
        trailing: trailing,
      ),
    );
  }
}
