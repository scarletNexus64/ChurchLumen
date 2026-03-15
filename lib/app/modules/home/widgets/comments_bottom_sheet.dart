import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../data/models/content_model.dart';
import '../../../data/repositories/content_repository.dart';
import '../controllers/home_controller.dart';

class CommentsBottomSheet extends StatefulWidget {
  final String contentId;
  const CommentsBottomSheet({super.key, required this.contentId});

  @override
  State<CommentsBottomSheet> createState() => _CommentsBottomSheetState();
}

class _CommentsBottomSheetState extends State<CommentsBottomSheet> {
  final ContentRepository _contentRepo = ContentRepository();
  final TextEditingController _textController = TextEditingController();
  HomeController? get _homeController =>
      Get.isRegistered<HomeController>() ? Get.find<HomeController>() : null;

  bool _isLoading = true;
  bool _isSending = false;
  List<CommentModel> _comments = [];

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  Future<void> _loadComments() async {
    setState(() => _isLoading = true);
    try {
      final data = await _contentRepo.listComments(widget.contentId);
      if (data['results'] != null) {
        final list = (data['results'] as List).cast<Map<String, dynamic>>();
        setState(() {
          _comments = list.map((e) => CommentModel.fromJson(e)).toList();
        });
      }
    } catch (e) {
      debugPrint("Error loading comments: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _sendComment() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    setState(() => _isSending = true);
    try {
      final newCommentData =
          await _contentRepo.addComment(widget.contentId, text);
      _textController.clear();
      // Add the new comment optimistic
      setState(() {
        _comments.insert(0, CommentModel.fromJson(newCommentData));
      });
      _homeController?.incrementCommentCount(widget.contentId);
      // Optionally reload to get full sorted list
      // _loadComments();
    } catch (e) {
      Get.snackbar("Erreur", "Impossible d'ajouter le commentaire.",
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      setState(() => _isSending = false);
    }
  }

  Future<void> _deleteComment(CommentModel comment) async {
    try {
      await _contentRepo.deleteComment(widget.contentId, comment.id);
      setState(() {
        _comments.removeWhere((item) => item.id == comment.id);
      });
      _homeController?.decrementCommentCount(widget.contentId);
      Get.snackbar(
        "Supprime",
        "Le commentaire a ete supprime.",
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        "Erreur",
        "Impossible de supprimer le commentaire.",
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Commentaires",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Get.back(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _comments.isEmpty
                    ? const Center(
                        child: Text(
                          "Soyez le premier à commenter cette publication !",
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : ListView.separated(
                        itemCount: _comments.length,
                        separatorBuilder: (context, index) => const Divider(),
                        itemBuilder: (context, index) {
                          final c = _comments[index];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              backgroundImage: c.author.avatarUrl.isNotEmpty
                                  ? NetworkImage(c.author.avatarUrl)
                                  : null,
                              child: c.author.avatarUrl.isEmpty
                                  ? const Icon(Icons.person)
                                  : null,
                            ),
                            title: Row(
                              children: [
                                Expanded(
                                  child: Wrap(
                                    spacing: 8,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        c.author.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13),
                                      ),
                                      Text(
                                        timeago.format(
                                          c.createdAt,
                                          locale: 'fr',
                                        ),
                                        style: const TextStyle(
                                            color: Colors.grey, fontSize: 11),
                                      ),
                                    ],
                                  ),
                                ),
                                if (_homeController?.currentUser.value?.id ==
                                    c.author.id)
                                  IconButton(
                                    onPressed: () => _deleteComment(c),
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 18,
                                    ),
                                  ),
                              ],
                            ),
                            subtitle: Text(c.content),
                          );
                        },
                      ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    decoration: const InputDecoration(
                      hintText: "Écrire un commentaire...",
                      border: InputBorder.none,
                    ),
                    onSubmitted: (_) => _sendComment(),
                  ),
                ),
                _isSending
                    ? const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2)),
                      )
                    : IconButton(
                        icon: const Icon(Icons.send, color: Color(0xFF6366F1)),
                        onPressed: _sendComment,
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
