import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../core/values/app_values.dart';
import '../controllers/church_setup_controller.dart';

class ChurchSetupView extends GetView<ChurchSetupController> {
  const ChurchSetupView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: Obx(
                () => SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildModeSelector(),
                      const SizedBox(height: 24),
                      if (controller.isCreateMode.value) ...[
                        _buildChurchNameField(),
                        const SizedBox(height: 20),
                        _buildLogoPicker(),
                        const SizedBox(height: 20),
                        _buildMapSection(),
                      ] else
                        _buildJoinSection(),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Obx(
                () => SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: controller.isCreateMode.value
                        ? controller.continueToThemeSelection
                        : (controller.isJoining.value
                              ? null
                              : controller.joinChurchByCode),
                    child: controller.isJoining.value
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            controller.isCreateMode.value
                                ? 'Créer mon église'
                                : 'Rejoindre l’église',
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Configurer votre église',
            style: GoogleFonts.inter(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Créez une nouvelle église ou rejoignez-en une existante.',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: const Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeSelector() {
    return Obx(
      () => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppValues.radiusMedium),
        ),
        child: Row(
          children: [
            Expanded(
              child: _ModeButton(
                label: 'Créer',
                selected: controller.isCreateMode.value,
                onTap: controller.isCreateMode.value
                    ? null
                    : controller.toggleMode,
              ),
            ),
            Expanded(
              child: _ModeButton(
                label: 'Rejoindre',
                selected: !controller.isCreateMode.value,
                onTap: controller.isCreateMode.value
                    ? controller.toggleMode
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJoinSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Code de l’église',
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller.joinCodeController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: 'Entrez le code numérique',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppValues.radiusMedium),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Ce code est fourni par les administrateurs de l’église.',
          style: GoogleFonts.inter(
            fontSize: 13,
            color: const Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }

  Widget _buildChurchNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Nom de l’église',
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller.churchNameController,
          decoration: InputDecoration(
            hintText: 'Ex: Église Évangélique de Yaoundé',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppValues.radiusMedium),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLogoPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Logo',
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 8),
        Obx(() {
          final logo = controller.selectedLogo.value;
          if (logo == null) {
            return OutlinedButton.icon(
              onPressed: controller.pickLogo,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: const Text('Choisir un logo'),
            );
          }

          return Card(
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Image.file(
                  logo,
                  width: double.infinity,
                  height: 180,
                  fit: BoxFit.cover,
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: IconButton(
                      onPressed: controller.removeLogo,
                      icon: const Icon(Icons.close, color: Colors.red),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildMapSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Emplacement',
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller.searchController,
          onChanged: controller.onSearchChanged,
          decoration: InputDecoration(
            hintText: 'Rechercher un lieu',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppValues.radiusMedium),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Obx(() {
          if (controller.searchResults.isEmpty) {
            return const SizedBox.shrink();
          }
          return Card(
            child: Column(
              children: controller.searchResults
                  .map(
                    (item) => ListTile(
                      title: Text(item.description),
                      onTap: () => controller.selectSearchResult(item),
                    ),
                  )
                  .toList(),
            ),
          );
        }),
        const SizedBox(height: 12),
        SizedBox(
          height: 260,
          child: Obx(
            () => GoogleMap(
              initialCameraPosition: CameraPosition(
                target: controller.initialLocation.value,
                zoom: 13,
              ),
              onMapCreated: controller.onMapCreated,
              onTap: controller.onMapTap,
              markers: controller.markers.value,
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
            ),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: controller.goToMyLocation,
          icon: const Icon(Icons.my_location),
          label: const Text('Utiliser ma position'),
        ),
        const SizedBox(height: 8),
        Obx(
          () => Text(
            controller.selectedAddress.value.isEmpty
                ? 'Aucun emplacement sélectionné'
                : controller.selectedAddress.value,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: const Color(0xFF6B7280),
            ),
          ),
        ),
      ],
    );
  }
}

class _ModeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const _ModeButton({required this.label, required this.selected, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF2563EB) : Colors.transparent,
          borderRadius: BorderRadius.circular(AppValues.radiusMedium),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? Colors.white : const Color(0xFF374151),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
