import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:just_audio/just_audio.dart';

import '../../../data/models/testimony_model.dart';
import '../controllers/testimonies_controller.dart';

class TestimoniesView extends GetView<TestimoniesController> {
  const TestimoniesView({super.key});

  @override
  Widget build(BuildContext context) {
    controller.capturePendingRouteTestimonyId();
    final pendingTestimonyId = controller.pendingRouteTestimonyId;

    if (pendingTestimonyId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final testimony = await controller.loadTestimonyDetail(
          pendingTestimonyId,
          recordView: false,
        );
        if (testimony != null) {
          controller.markPendingRouteTestimonyHandled();
          _showTestimonyDetails(context, testimony, recordView: false);
        }
      });
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Témoignages')),
      body: Obx(() {
        if (controller.isLoading.value &&
            controller.churchTestimonies.isEmpty &&
            controller.myTestimonies.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return RefreshIndicator(
          onRefresh: controller.loadData,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.isEditing
                            ? 'Modifier mon témoignage'
                            : 'Partager un témoignage',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'TEXT', label: Text('Texte')),
                          ButtonSegment(value: 'AUDIO', label: Text('Audio')),
                        ],
                        selected: {controller.selectedType.value},
                        onSelectionChanged: (values) {
                          controller.selectedType.value = values.first;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: controller.titleController,
                        decoration: const InputDecoration(
                          labelText: 'Titre',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (controller.selectedType.value == 'TEXT')
                        TextField(
                          controller: controller.contentController,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Votre témoignage',
                            border: OutlineInputBorder(),
                          ),
                        )
                      else
                        TextField(
                          controller: controller.audioUrlController,
                          decoration: const InputDecoration(
                            labelText: 'URL audio',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      const SizedBox(height: 12),
                      if (controller.isEditing)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: controller.cancelEditing,
                            child: const Text('Annuler la modification'),
                          ),
                        ),
                      if (controller.isEditing) const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: controller.isSubmitting.value
                              ? null
                              : controller.submit,
                          child: controller.isSubmitting.value
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  controller.isEditing
                                      ? 'Enregistrer'
                                      : 'Soumettre',
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Mes soumissions',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              if (controller.myTestimonies.isEmpty)
                const Text('Vous n’avez encore soumis aucun témoignage.')
              else
                ...controller.myTestimonies.map(
                  (item) => Card(
                    child: ListTile(
                      onTap: () => _showTestimonyDetails(context, item),
                      title: Text(item.title),
                      subtitle: Text(
                        '${item.status} • ${item.createdAt.toLocal().toString().split('.').first}',
                      ),
                      trailing: Wrap(
                        spacing: 4,
                        children: [
                          if (!item.isApproved)
                            IconButton(
                              onPressed: () => controller.startEditing(item),
                              icon: const Icon(Icons.edit_outlined),
                              tooltip: 'Modifier',
                            ),
                          IconButton(
                            onPressed: () =>
                                _confirmDeleteTestimony(context, item),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                            tooltip: 'Supprimer',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              if (controller.canModerateTestimonies) ...[
                const Text(
                  'A modérer',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                if (controller.pendingTestimonies.isEmpty)
                  const Text('Aucun témoignage en attente.')
                else
                  ...controller.pendingTestimonies.map(
                    (item) => Card(
                      child: ListTile(
                        onTap: () => _showTestimonyDetails(context, item),
                        title: Text(item.title),
                        subtitle: Text(
                          [
                            item.userName ?? 'Membre',
                            item.type,
                            item.status,
                          ].join(' • '),
                        ),
                        trailing: Wrap(
                          spacing: 4,
                          children: [
                            IconButton(
                              onPressed: controller.isModerating.value
                                  ? null
                                  : () =>
                                      controller.approvePendingTestimony(item),
                              icon: const Icon(
                                Icons.check_circle_outline,
                                color: Colors.green,
                              ),
                              tooltip: 'Approuver',
                            ),
                            IconButton(
                              onPressed: controller.isModerating.value
                                  ? null
                                  : () => _showRejectDialog(context, item),
                              icon: const Icon(
                                Icons.cancel_outlined,
                                color: Colors.red,
                              ),
                              tooltip: 'Refuser',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
              ],
              const Text(
                'Communauté',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              if (controller.churchTestimonies.isEmpty)
                const Text('Aucun témoignage approuvé pour le moment.')
              else
                ...controller.churchTestimonies.map(
                  (item) => Card(
                    child: ListTile(
                      onTap: () => _showTestimonyDetails(context, item),
                      title: Text(item.title),
                      subtitle: Text(
                        [
                          item.userName ?? 'Membre',
                          item.type,
                          '${item.viewsCount} vues',
                          '${item.likesCount} likes',
                        ].join(' • '),
                      ),
                      isThreeLine: item.textContent?.isNotEmpty == true,
                      trailing: IconButton(
                        onPressed: item.isApproved
                            ? () => controller.toggleLike(item)
                            : null,
                        icon: Icon(
                          item.userLiked
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: item.userLiked ? Colors.red : null,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Future<void> _showTestimonyDetails(
    BuildContext context,
    TestimonyModel testimony, {
    bool recordView = true,
  }) async {
    final detailed = await controller.loadTestimonyDetail(
      testimony.id,
      recordView: recordView,
    );
    final initialTestimony = detailed ?? testimony;
    if (!context.mounted) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Obx(() {
        final liveTestimony =
            controller.findTestimonyById(initialTestimony.id) ??
                initialTestimony;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD1D5DB),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  liveTestimony.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  [
                    liveTestimony.userName ?? 'Membre',
                    liveTestimony.status,
                    liveTestimony.type,
                  ].join(' • '),
                  style: const TextStyle(color: Color(0xFF6B7280)),
                ),
                const SizedBox(height: 16),
                if (liveTestimony.type == 'TEXT')
                  Text(
                    liveTestimony.textContent?.trim().isNotEmpty == true
                        ? liveTestimony.textContent!
                        : 'Aucun contenu texte disponible.',
                    style: const TextStyle(height: 1.5),
                  )
                else
                  liveTestimony.audioUrl?.trim().isNotEmpty == true
                      ? _AudioTestimonyPlayer(audioUrl: liveTestimony.audioUrl!)
                      : Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Text('Aucun audio disponible.'),
                        ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _StatChip(label: '${liveTestimony.viewsCount} vues'),
                    _StatChip(label: '${liveTestimony.likesCount} likes'),
                    _StatChip(
                      label: liveTestimony.createdAt
                          .toLocal()
                          .toString()
                          .split('.')
                          .first,
                    ),
                  ],
                ),
                if (liveTestimony.rejectionReason?.trim().isNotEmpty ==
                    true) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Motif: ${liveTestimony.rejectionReason!}',
                    style: const TextStyle(color: Color(0xFFB91C1C)),
                  ),
                ],
                const SizedBox(height: 18),
                Row(
                  children: [
                    if (liveTestimony.isPending &&
                        controller.canModerateTestimonies)
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: controller.isModerating.value
                              ? null
                              : () => controller.approvePendingTestimony(
                                    liveTestimony,
                                  ),
                          icon: const Icon(Icons.check_circle_outline),
                          label: const Text('Approuver'),
                        ),
                      ),
                    if (liveTestimony.isPending &&
                        controller.canModerateTestimonies)
                      const SizedBox(width: 12),
                    if (liveTestimony.isPending &&
                        controller.canModerateTestimonies)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: controller.isModerating.value
                              ? null
                              : () => _showRejectDialog(context, liveTestimony),
                          icon: const Icon(Icons.cancel_outlined),
                          label: const Text('Refuser'),
                        ),
                      ),
                    if (liveTestimony.isPending &&
                        controller.canModerateTestimonies)
                      const SizedBox(width: 12),
                    if (liveTestimony.isApproved &&
                        liveTestimony.userId != controller.currentUserId)
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => controller.toggleLike(liveTestimony),
                          icon: Icon(
                            liveTestimony.userLiked
                                ? Icons.favorite
                                : Icons.favorite_border,
                          ),
                          label: Text(
                            liveTestimony.userLiked ? 'Aimé' : 'J\'aime',
                          ),
                        ),
                      ),
                    if (liveTestimony.isApproved &&
                        liveTestimony.userId != controller.currentUserId)
                      const SizedBox(width: 12),
                    if (liveTestimony.userId == controller.currentUserId &&
                        !liveTestimony.isApproved)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                            controller.startEditing(liveTestimony);
                          },
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Modifier'),
                        ),
                      ),
                    if (liveTestimony.userId == controller.currentUserId &&
                        !liveTestimony.isApproved)
                      const SizedBox(width: 12),
                    if (liveTestimony.userId == controller.currentUserId)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                            _confirmDeleteTestimony(context, liveTestimony);
                          },
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Supprimer'),
                        ),
                      ),
                    if (liveTestimony.userId == controller.currentUserId)
                      const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Fermer'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Future<void> _showRejectDialog(
    BuildContext context,
    TestimonyModel testimony,
  ) async {
    final reasonController = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Refuser le témoignage'),
        content: TextField(
          controller: reasonController,
          minLines: 3,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: 'Entrez le motif du refus',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              final reason = reasonController.text.trim();
              if (reason.isEmpty) return;
              Navigator.of(dialogContext).pop();
              await controller.rejectPendingTestimony(testimony, reason);
            },
            child: const Text('Refuser'),
          ),
        ],
      ),
    );
    reasonController.dispose();
  }

  Future<void> _confirmDeleteTestimony(
    BuildContext context,
    TestimonyModel testimony,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer le témoignage'),
        content: const Text(
          'Cette action est definitive. Voulez-vous vraiment supprimer ce temoignage ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await controller.deleteOwnTestimony(testimony);
            },
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;

  const _StatChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _AudioTestimonyPlayer extends StatefulWidget {
  final String audioUrl;

  const _AudioTestimonyPlayer({required this.audioUrl});

  @override
  State<_AudioTestimonyPlayer> createState() => _AudioTestimonyPlayerState();
}

class _AudioTestimonyPlayerState extends State<_AudioTestimonyPlayer> {
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _player.playerStateStream.listen((state) {
      if (!mounted) return;
      setState(() {
        _isPlaying = state.playing;
      });
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_isPlaying) {
      await _player.pause();
      return;
    }
    await _player.setUrl(widget.audioUrl);
    await _player.play();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _toggle,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(
              _isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
              size: 32,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _isPlaying ? 'Lecture en cours' : 'Lire le temoignage audio',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
