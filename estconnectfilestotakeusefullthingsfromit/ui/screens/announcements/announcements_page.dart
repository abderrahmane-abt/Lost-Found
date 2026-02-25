import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colors.dart';
import '../../../core/enums/user_role.dart';
import '../../../data/models/announcement_model.dart';
import '../../../data/services/api_service.dart';
import '../../../state/auth_controller.dart';
import '../../../date_formatter.dart';

class AnnouncementsPage extends StatefulWidget {
  const AnnouncementsPage({super.key});

  @override
  State<AnnouncementsPage> createState() => _AnnouncementsPageState();
}

class _AnnouncementsPageState extends State<AnnouncementsPage> {
  final ApiService _apiService = ApiService();
  
  void _addAnnouncement() {
    _showEditDialog(null);
  }

  void _editAnnouncement(AnnouncementModel announcement) {
    _showEditDialog(announcement);
  }

  void _deleteAnnouncement(AnnouncementModel announcement) async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirmer la suppression"),
        content: const Text("Êtes-vous sûr de vouloir supprimer cette annonce ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Annuler")),
          ElevatedButton(
            onPressed: () async {
              await _apiService.deleteAnnouncement(announcement.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Annonce supprimée !"), backgroundColor: Colors.red));
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text("Supprimer"),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(AnnouncementModel? announcement) {
    final isEditing = announcement != null;
    final textController = TextEditingController(text: isEditing ? announcement.content : '');
    bool isGlobal = isEditing ? (announcement.targetMajors == null || announcement.targetMajors!.isEmpty) : false;
    String? selectedMajor = isEditing && !isGlobal ? announcement.targetMajors?.first : null;

    final List<String> majors = ["Génie Informatique", "Génie Électrique", "Techniques de Management"];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          final canPublish = textController.text.isNotEmpty && (isGlobal || selectedMajor != null);

          return AlertDialog(
            title: Text(isEditing ? "Modifier l'annonce" : "Nouvelle Annonce"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: textController,
                    decoration: InputDecoration(
                      labelText: "Contenu",
                      hintText: "Ex: Changement de salle...",
                      border: const OutlineInputBorder(),
                    ),
                    maxLines: 3,
                    onChanged: (value) => setState(() {}),
                  ),
                  const SizedBox(height: 16),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, animation) => SizeTransition(sizeFactor: animation, child: child),
                    child: !isGlobal
                        ? Column(
                            key: const ValueKey('major-selector'),
                            children: [
                              DropdownButtonFormField<String>(
                                initialValue: selectedMajor,
                                hint: const Text("Choisir une filière"),
                                isExpanded: true,
                                decoration: const InputDecoration(border: OutlineInputBorder()),
                                items: majors.map((major) => DropdownMenuItem(value: major, child: Text(major))).toList(),
                                onChanged: (val) => setState(() => selectedMajor = val),
                              ),
                              const SizedBox(height: 12),
                            ],
                          )
                        : const SizedBox.shrink(key: ValueKey('empty')),
                  ),
                  CheckboxListTile(
                    title: const Text("Annonce Globale (Toute l'école)"),
                    value: isGlobal,
                    onChanged: (val) {
                      setState(() {
                        isGlobal = val!;
                        if (isGlobal) selectedMajor = null;
                      });
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Annuler")),
              ElevatedButton(
                onPressed: canPublish
                    ? () async {
                        final newTargetMajors = isGlobal ? null : [selectedMajor!];
                        final data = {
                          'content': textController.text.trim(),
                          'target_majors': newTargetMajors,
                        };

                        if (isEditing) {
                          await _apiService.updateAnnouncement(announcement.id, data);
                        } else {
                          await _apiService.addAnnouncement(data);
                        }
                        Navigator.pop(ctx);
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isEditing ? "Annonce modifiée !" : "Annonce publiée !"), backgroundColor: Colors.green,));
                      }
                    : null,
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                child: Text(isEditing ? "Sauvegarder" : "Publier"),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthController>(context).currentUser;
    if (user == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final canEdit = user.role == UserRole.admin || user.role == UserRole.majorChef;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: const BackButton(color: AppColors.textMain),
        title: const Text("ANNONCES", style: TextStyle(color: AppColors.textMain, fontWeight: FontWeight.bold, fontSize: 18)),
      ),
      floatingActionButton: canEdit
          ? FloatingActionButton.extended(
              onPressed: _addAnnouncement,
              backgroundColor: AppColors.primary,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text("Nouvelle annonce", style: TextStyle(color: Colors.white)),
            )
          : null,
      body: StreamBuilder<List<AnnouncementModel>>(
        stream: _apiService.getAnnouncementsStream(user.major),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Erreur: ${snapshot.error}"));
          }
          final list = snapshot.data ?? [];
          if (list.isEmpty) {
            return const Center(child: Text("Aucune annonce pour le moment."));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = list[index];
              return _AnnouncementCard(
                announcement: item, userMajor: user.major, canEdit: canEdit,
                onEdit: () => _editAnnouncement(item), onDelete: () => _deleteAnnouncement(item),
              );
            },
          );
        },
      ),
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  final AnnouncementModel announcement;
  final String userMajor;
  final bool canEdit;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AnnouncementCard({
    required this.announcement, 
    required this.userMajor,
    required this.canEdit,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isGlobal = announcement.targetMajors == null || announcement.targetMajors!.isEmpty;
    // If not global, assume it's for the major (since we filtered already)
    final isMyMajor = !isGlobal && (announcement.targetMajors?.contains(userMajor) ?? false);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(
            color: isGlobal ? Colors.orange : (isMyMajor ? AppColors.primary : Colors.grey),
            width: 4
          )
        ),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isGlobal ? Colors.orange.withOpacity(0.1) : AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    Icon(
                      isGlobal ? Icons.public : Icons.school,
                      size: 12,
                      color: isGlobal ? Colors.orange : AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isGlobal ? "GLOBAL" : (announcement.targetMajors!.first.toUpperCase()),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: isGlobal ? Colors.orange : AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(formatDate(announcement.createdAt), style: TextStyle(color: Colors.grey[400], fontSize: 11)),
              if (canEdit)
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      onEdit();
                    } else if (value == 'delete') {
                      onDelete();
                    }
                  },
                  itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                    const PopupMenuItem<String>(
                      value: 'edit',
                      child: ListTile(leading: Icon(Icons.edit_outlined), title: Text('Modifier')),
                    ),
                    const PopupMenuItem<String>(
                      value: 'delete',
                      child: ListTile(leading: Icon(Icons.delete_outline), title: Text('Supprimer')),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            announcement.content,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, height: 1.4),
          ),
        ],
      ),
    );
  }
}
