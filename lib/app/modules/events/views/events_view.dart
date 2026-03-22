import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../controllers/theme_controller.dart';
import '../../../data/models/content_model.dart';
import '../../home/widgets/comments_bottom_sheet.dart';
import '../controllers/events_controller.dart';

class EventsView extends GetView<EventsController> {
  const EventsView({super.key});

  static const List<Map<String, String>> _filterOptions = [
    {'label': 'À venir', 'value': 'ALL'},
    {'label': 'Aujourd’hui', 'value': 'TODAY'},
    {'label': 'Gratuits', 'value': 'FREE'},
    {'label': 'Payants', 'value': 'PAID'},
    {'label': 'Passés', 'value': 'PAST'},
  ];

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final primaryColor = themeController.primaryColor.value;
    final pendingEventId = controller.consumePendingRouteEventId();

    if (pendingEventId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final event = controller.events
                .where((item) => item.id == pendingEventId)
                .isNotEmpty
            ? controller.events.firstWhere((item) => item.id == pendingEventId)
            : null;
        if (event != null) {
          await _showEventDetails(themeController, event, skipLoad: false);
          return;
        }
        await controller.loadEventDetail(pendingEventId);
        final selected = controller.selectedEvent.value;
        if (selected != null) {
          await _showEventDetails(themeController, selected, skipLoad: true);
        }
      });
    }

    return Scaffold(
      backgroundColor: themeController.backgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            floating: true,
            backgroundColor: themeController.surfaceColor,
            elevation: 0,
            titleSpacing: 16,
            title: Text(
              'Événements',
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: themeController.textPrimaryColor,
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  Icons.refresh_rounded,
                  color: themeController.textPrimaryColor,
                ),
                onPressed: controller.refreshEvents,
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(84),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: _buildSearchField(themeController, primaryColor),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: _buildCalendarCard(themeController, primaryColor),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: SizedBox(
                height: 40,
                child: Obx(
                  () => ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (context, index) {
                      final option = _filterOptions[index];
                      final selected =
                          controller.selectedFilter.value == option['value'];
                      return _EventFilterChip(
                        label: option['label']!,
                        selected: selected,
                        primaryColor: primaryColor,
                        textColor: themeController.textPrimaryColor,
                        borderColor: themeController.borderColor,
                        onTap: () => controller.setFilter(option['value']!),
                      );
                    },
                    separatorBuilder: (_, separatorIndex) =>
                        const SizedBox(width: 8),
                    itemCount: _filterOptions.length,
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
              child: Obx(
                () => Row(
                  children: [
                    Text(
                      _buildSectionTitle(),
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: themeController.textPrimaryColor,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${controller.visibleEvents.length} résultat${controller.visibleEvents.length > 1 ? 's' : ''}',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: themeController.textSecondaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Obx(() {
            if (controller.isLoading.value && controller.events.isEmpty) {
              return const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (controller.visibleEvents.isEmpty) {
              return SliverFillRemaining(
                hasScrollBody: false,
                child: _EmptyEventsState(
                  hasFilters: controller.searchQuery.value.isNotEmpty ||
                      controller.selectedDay.value != null ||
                      controller.selectedFilter.value != 'ALL',
                  themeController: themeController,
                ),
              );
            }

            return SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
              sliver: SliverList.builder(
                itemCount: controller.visibleEvents.length,
                itemBuilder: (context, index) {
                  final event = controller.visibleEvents[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _EventCard(
                      event: event,
                      themeController: themeController,
                      primaryColor: primaryColor,
                      onTap: () => _showEventDetails(themeController, event),
                    ),
                  );
                },
              ),
            );
          }),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateEventSheet(themeController),
        backgroundColor: primaryColor,
        icon: const Icon(Icons.event_available, color: Colors.white),
        label: Text(
          'Créer',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField(
    ThemeController themeController,
    Color primaryColor,
  ) {
    return TextField(
      controller: controller.searchController,
      onChanged: controller.updateSearch,
      style: GoogleFonts.inter(
        fontSize: 14,
        color: themeController.textPrimaryColor,
      ),
      decoration: InputDecoration(
        hintText: 'Rechercher un événement ou un lieu...',
        prefixIcon: Icon(
          Icons.search,
          color: themeController.textSecondaryColor,
        ),
        suffixIcon: Obx(() {
          if (controller.searchQuery.value.isEmpty) {
            return const SizedBox.shrink();
          }
          return IconButton(
            icon: Icon(Icons.close, color: themeController.textSecondaryColor),
            onPressed: controller.clearSearch,
          );
        }),
        filled: true,
        fillColor: themeController.backgroundColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: themeController.borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: themeController.borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: primaryColor, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildCalendarCard(
    ThemeController themeController,
    Color primaryColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: themeController.surfaceColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Obx(() {
        final month = controller.visibleMonth.value;
        final monthLabel = '${_monthLabel(month.month)} ${month.year}';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    monthLabel,
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: themeController.textPrimaryColor,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => controller.changeMonth(-1),
                  icon: const Icon(Icons.chevron_left),
                ),
                IconButton(
                  onPressed: () => controller.changeMonth(1),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            if (controller.selectedDay.value != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextButton.icon(
                  onPressed: () => controller.selectedDay.value = null,
                  icon: const Icon(Icons.filter_alt_off),
                  label: const Text('Retirer le filtre date'),
                ),
              ),
            SizedBox(
              height: 84,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemBuilder: (context, index) {
                  final date = controller.visibleMonthDays[index];
                  final selected = controller.selectedDay.value != null &&
                      _isSameDay(controller.selectedDay.value!, date);
                  final isToday = _isSameDay(DateTime.now(), date);
                  final hasEvent = controller.hasEventOnDay(date);

                  return GestureDetector(
                    onTap: () => controller.toggleDaySelection(date),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 62,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected
                            ? primaryColor
                            : (isToday
                                ? primaryColor.withValues(alpha: 0.08)
                                : themeController.backgroundColor),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: selected
                              ? primaryColor
                              : (hasEvent
                                  ? primaryColor.withValues(alpha: 0.55)
                                  : themeController.borderColor),
                          width: hasEvent ? 1.4 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _weekdayLabel(date.weekday),
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? Colors.white
                                  : themeController.textSecondaryColor,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${date.day}',
                            style: GoogleFonts.inter(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? Colors.white
                                  : themeController.textPrimaryColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: hasEvent
                                  ? (selected ? Colors.white : primaryColor)
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                separatorBuilder: (_, separatorIndex) =>
                    const SizedBox(width: 10),
                itemCount: controller.visibleMonthDays.length,
              ),
            ),
          ],
        );
      }),
    );
  }

  String _buildSectionTitle() {
    return switch (controller.selectedFilter.value) {
      'TODAY' => 'Aujourd’hui',
      'FREE' => 'Événements gratuits',
      'PAID' => 'Événements payants',
      'PAST' => 'Événements passés',
      _ => 'À venir',
    };
  }

  Future<void> _showEventDetails(
    ThemeController themeController,
    ContentModel event, {
    bool skipLoad = false,
  }) async {
    if (!skipLoad) {
      await controller.loadEventDetail(event.id);
    }

    await Get.bottomSheet(
      Obx(() {
        final details = controller.selectedEvent.value ?? event;
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          decoration: BoxDecoration(
            color: themeController.surfaceColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: themeController.borderColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    details.title,
                    style: GoogleFonts.inter(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      color: themeController.textPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    details.description.isEmpty
                        ? 'Aucune description disponible.'
                        : details.description,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      height: 1.5,
                      color: themeController.textSecondaryColor,
                    ),
                  ),
                  const SizedBox(height: 18),
                  _DetailRow(
                    icon: Icons.calendar_today,
                    text: details.eventDate != null
                        ? _formatDateTime(details.eventDate!)
                        : 'Date à confirmer',
                    themeController: themeController,
                  ),
                  const SizedBox(height: 10),
                  _DetailRow(
                    icon: Icons.location_on_outlined,
                    text: details.location?.isNotEmpty == true
                        ? details.location!
                        : 'Lieu à confirmer',
                    themeController: themeController,
                  ),
                  const SizedBox(height: 10),
                  _DetailRow(
                    icon: Icons.confirmation_num_outlined,
                    text: details.price != null && details.price! > 0
                        ? '${details.price!.toStringAsFixed(0)} XAF'
                        : 'Entrée gratuite',
                    themeController: themeController,
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _MetricBox(
                        label: 'Participants',
                        value: '${details.likesCount}',
                        themeController: themeController,
                      ),
                      _MetricBox(
                        label: 'Commentaires',
                        value: '${details.commentsCount}',
                        themeController: themeController,
                      ),
                      _MetricBox(
                        label: 'Vues',
                        value: '${details.viewsCount}',
                        themeController: themeController,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => controller.toggleLike(details.id),
                          icon: Icon(
                            details.isLiked
                                ? Icons.favorite
                                : Icons.favorite_border,
                          ),
                          label: Text(
                            details.isLiked ? 'Aimé' : 'J\'aime',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => Get.bottomSheet(
                            CommentsBottomSheet(contentId: details.id),
                            isScrollControlled: true,
                          ),
                          icon: const Icon(Icons.chat_bubble_outline),
                          label: const Text('Commenter'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => controller.shareEvent(details.id),
                          icon: const Icon(Icons.share_outlined),
                          label: const Text('Partager'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              controller.shareEventToStory(details),
                          icon: const Icon(Icons.auto_stories_outlined),
                          label: const Text('Story'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Spacer(),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: Get.back,
                          child: const Text('Fermer'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }),
      isScrollControlled: true,
    );
  }

  Future<void> _showCreateEventSheet(ThemeController themeController) async {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final locationController = TextEditingController();
    final coverUrlController = TextEditingController();
    final priceController = TextEditingController();
    final capacityController = TextEditingController();
    final startAt = DateTime.now().add(const Duration(days: 1)).obs;
    final endAt = Rxn<DateTime>();
    final isPublic = false.obs;

    await Get.bottomSheet(
      Obx(
        () => Container(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            24 + MediaQuery.of(Get.context!).viewInsets.bottom,
          ),
          decoration: BoxDecoration(
            color: themeController.surfaceColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: themeController.borderColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Créer un événement',
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: themeController.textPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Titre'),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: descriptionController,
                    minLines: 4,
                    maxLines: 6,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: locationController,
                    decoration: const InputDecoration(labelText: 'Lieu'),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: coverUrlController,
                    decoration: const InputDecoration(
                      labelText: 'URL image (optionnel)',
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _DateTile(
                          label: 'Début',
                          value: _formatDateTime(startAt.value),
                          onTap: () async {
                            final value = await _pickDateTime(startAt.value);
                            if (value != null) startAt.value = value;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _DateTile(
                          label: 'Fin',
                          value: endAt.value != null
                              ? _formatDateTime(endAt.value!)
                              : 'Optionnelle',
                          onTap: () async {
                            final base = endAt.value ?? startAt.value;
                            final value = await _pickDateTime(base);
                            if (value != null) endAt.value = value;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: priceController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Prix (XAF)',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: capacityController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Capacité',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile.adaptive(
                    value: isPublic.value,
                    onChanged: (value) => isPublic.value = value,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Événement public',
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        color: themeController.textPrimaryColor,
                      ),
                    ),
                    subtitle: Text(
                      'Visible même aux visiteurs non membres',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: themeController.textSecondaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: controller.isCreatingEvent.value
                          ? null
                          : () async {
                              if (titleController.text.trim().isEmpty ||
                                  descriptionController.text.trim().isEmpty) {
                                Get.snackbar(
                                  'Champs requis',
                                  'Le titre et la description sont obligatoires.',
                                  snackPosition: SnackPosition.BOTTOM,
                                );
                                return;
                              }

                              final parsedPrice = double.tryParse(
                                priceController.text.replaceAll(',', '.'),
                              );
                              final parsedCapacity = int.tryParse(
                                capacityController.text.trim(),
                              );

                              try {
                                final createdEvent =
                                    await controller.createEvent(
                                  title: titleController.text,
                                  description: descriptionController.text,
                                  startAt: startAt.value,
                                  endAt: endAt.value,
                                  location: locationController.text,
                                  coverImageUrl: coverUrlController.text,
                                  isPublic: isPublic.value,
                                  price: parsedPrice,
                                  capacity: parsedCapacity,
                                );
                                if (createdEvent != null) {
                                  Get.back();
                                  Get.snackbar(
                                    'Evenement cree',
                                    '"${createdEvent.title}" a ete publie avec succes.',
                                    snackPosition: SnackPosition.BOTTOM,
                                    icon: const Icon(
                                      Icons.check_circle,
                                      color: Colors.green,
                                    ),
                                  );
                                }
                              } catch (_) {}
                            },
                      child: controller.isCreatingEvent.value
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Publier l’événement'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    );

    titleController.dispose();
    descriptionController.dispose();
    locationController.dispose();
    coverUrlController.dispose();
    priceController.dispose();
    capacityController.dispose();
  }

  Future<DateTime?> _pickDateTime(DateTime initialValue) async {
    final context = Get.context;
    if (context == null) return null;

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialValue,
      firstDate: DateTime(2024),
      lastDate: DateTime(2032),
    );
    if (pickedDate == null) return null;
    if (!context.mounted) return null;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialValue),
    );
    if (pickedTime == null) return null;

    return DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );
  }

  bool _isSameDay(DateTime left, DateTime right) {
    return left.year == right.year &&
        left.month == right.month &&
        left.day == right.day;
  }

  String _monthLabel(int month) {
    const months = [
      'Janvier',
      'Février',
      'Mars',
      'Avril',
      'Mai',
      'Juin',
      'Juillet',
      'Août',
      'Septembre',
      'Octobre',
      'Novembre',
      'Décembre',
    ];
    return months[month - 1];
  }

  String _weekdayLabel(int weekday) {
    const days = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
    return days[weekday - 1];
  }

  String _formatDateTime(DateTime dateTime) {
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final year = dateTime.year;
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$day/$month/$year à $hour:$minute';
  }
}

class _EventFilterChip extends StatelessWidget {
  const _EventFilterChip({
    required this.label,
    required this.selected,
    required this.primaryColor,
    required this.textColor,
    required this.borderColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color primaryColor;
  final Color textColor;
  final Color borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? primaryColor : borderColor),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : textColor,
          ),
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.event,
    required this.themeController,
    required this.primaryColor,
    required this.onTap,
  });

  final ContentModel event;
  final ThemeController themeController;
  final Color primaryColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final eventDate = event.eventDate;
    final isPaid = (event.price ?? 0) > 0;
    final backgroundTone = primaryColor.withValues(alpha: 0.12);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            color: themeController.surfaceColor,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: backgroundTone,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(
                        Icons.event_available_rounded,
                        color: primaryColor,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _Badge(
                                label: isPaid ? 'Payant' : 'Gratuit',
                                color: isPaid ? Colors.orange : primaryColor,
                              ),
                              _Badge(
                                label: event.church.name,
                                color: themeController.textSecondaryColor,
                                outlined: true,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            event.title,
                            style: GoogleFonts.inter(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: themeController.textPrimaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  event.description.isNotEmpty
                      ? event.description
                      : 'Aucune description disponible.',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    height: 1.45,
                    color: themeController.textSecondaryColor,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _InfoBox(
                      icon: Icons.calendar_today_outlined,
                      text: eventDate != null
                          ? '${eventDate.day}/${eventDate.month}/${eventDate.year}'
                          : 'Date à venir',
                      themeController: themeController,
                    ),
                    _InfoBox(
                      icon: Icons.access_time_outlined,
                      text: eventDate != null
                          ? '${eventDate.hour.toString().padLeft(2, '0')}:${eventDate.minute.toString().padLeft(2, '0')}'
                          : 'Heure à venir',
                      themeController: themeController,
                    ),
                    _InfoBox(
                      icon: Icons.location_on_outlined,
                      text: event.location?.isNotEmpty == true
                          ? event.location!
                          : 'Lieu à confirmer',
                      themeController: themeController,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      '${event.likesCount} participants',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: themeController.textSecondaryColor,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: onTap,
                      child: const Text('Voir détails'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyEventsState extends StatelessWidget {
  const _EmptyEventsState({
    required this.hasFilters,
    required this.themeController,
  });

  final bool hasFilters;
  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              hasFilters ? Icons.search_off : Icons.event_busy,
              size: 72,
              color: themeController.textSecondaryColor.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 18),
            Text(
              hasFilters
                  ? 'Aucun événement ne correspond à votre recherche'
                  : 'Aucun événement pour le moment',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: themeController.textPrimaryColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              hasFilters
                  ? 'Changez de filtre, de mois ou retirez la date sélectionnée.'
                  : 'Créez le prochain culte, concert ou conférence depuis ce même écran.',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: themeController.textSecondaryColor,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.label,
    required this.color,
    this.outlined = false,
  });

  final String label;
  final Color color;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: outlined ? Colors.transparent : color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: outlined ? 0.3 : 0)),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({
    required this.icon,
    required this.text,
    required this.themeController,
  });

  final IconData icon;
  final String text;
  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 110),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: themeController.backgroundColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: themeController.textSecondaryColor),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: themeController.textPrimaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.text,
    required this.themeController,
  });

  final IconData icon;
  final String text;
  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: themeController.textSecondaryColor),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: themeController.textPrimaryColor,
            ),
          ),
        ),
      ],
    );
  }
}

class _MetricBox extends StatelessWidget {
  const _MetricBox({
    required this.label,
    required this.value,
    required this.themeController,
  });

  final String label;
  final String value;
  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 108,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: themeController.backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: themeController.textPrimaryColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: themeController.textSecondaryColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _DateTile extends StatelessWidget {
  const _DateTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Row(
          children: [
            const Icon(Icons.calendar_month_outlined, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(value)),
          ],
        ),
      ),
    );
  }
}
