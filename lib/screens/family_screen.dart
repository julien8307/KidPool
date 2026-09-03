import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/palette.dart';

class FamilyScreen extends StatefulWidget {
  final List<Child> children;
  final ValueChanged<Child> onAddChild, onUpdateChild;

  const FamilyScreen({
    super.key,
    required this.children,
    required this.onAddChild,
    required this.onUpdateChild,
  });

  @override
  State<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends State<FamilyScreen> {
  void _openChildModal({Child? existingChild}) {
    final isEditing = existingChild != null;
    final firstCtrl = TextEditingController(text: isEditing ? existingChild.firstName : '');
    final lastCtrl = TextEditingController(text: isEditing ? existingChild.lastName : 'Geneyne');
    final gradeCtrl = TextEditingController(text: isEditing ? existingChild.grade : '6P Savigny');
    final heightCtrl = TextEditingController(text: isEditing ? existingChild.heightCm.toString() : '140');
    Gender selectedGender = isEditing ? existingChild.gender : Gender.boy;
    final Set<String> selectedActivities = isEditing ? existingChild.activities.toSet() : {'Football'};
    final availableActivities = ['Football', 'Natation', 'Musique', 'Tennis', 'Gymnastique'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isEditing ? 'Modifier l\'enfant' : 'Ajouter un enfant',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('Genre : ', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Row(
                        children: [
                          Icon(Icons.face_3, size: 16, color: Palette.girlPink),
                          SizedBox(width: 4),
                          Text('Fille'),
                        ],
                      ),
                      selected: selectedGender == Gender.girl,
                      selectedColor: Palette.girlPink.withValues(alpha: 0.2),
                      onSelected: (val) {
                        if (val) setModalState(() => selectedGender = Gender.girl);
                      },
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Row(
                        children: [
                          Icon(Icons.face_6, size: 16, color: Palette.boyBlue),
                          SizedBox(width: 4),
                          Text('Garçon'),
                        ],
                      ),
                      selected: selectedGender == Gender.boy,
                      selectedColor: Palette.boyBlue.withValues(alpha: 0.2),
                      onSelected: (val) {
                        if (val) setModalState(() => selectedGender = Gender.boy);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: firstCtrl,
                  decoration: const InputDecoration(labelText: 'Prénom', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: lastCtrl,
                  decoration: const InputDecoration(labelText: 'Nom de famille', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: gradeCtrl,
                  decoration: const InputDecoration(labelText: 'Classe / Degré (ex. 6P Savigny)', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: heightCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Taille en cm (< 150 cm = réhausseur requis)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Clubs & Activités pratiqués :', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: availableActivities.map((act) {
                    final isSelected = selectedActivities.contains(act);
                    return FilterChip(
                      label: Text(act),
                      selected: isSelected,
                      selectedColor: Palette.brandAccent.withValues(alpha: 0.2),
                      onSelected: (selected) {
                        setModalState(() {
                          if (selected) {
                            selectedActivities.add(act);
                          } else {
                            selectedActivities.remove(act);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Palette.brandPrimary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    final childId = isEditing ? existingChild.id : DateTime.now().millisecondsSinceEpoch.toString();
                    final updated = Child(
                      id: childId,
                      firstName: firstCtrl.text.trim(),
                      lastName: lastCtrl.text.trim(),
                      grade: gradeCtrl.text.trim(),
                      heightCm: int.tryParse(heightCtrl.text) ?? 140,
                      gender: selectedGender,
                      activities: selectedActivities.toList(),
                    );
                    if (isEditing) {
                      widget.onUpdateChild(updated);
                    } else {
                      widget.onAddChild(updated);
                    }
                    Navigator.pop(context);
                    setState(() {});
                  },
                  child: Text(isEditing ? 'Enregistrer les modifications' : 'Enregistrer l\'enfant'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ma Famille')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Palette.brandPrimary,
        foregroundColor: Colors.white,
        onPressed: () => _openChildModal(),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter un enfant'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: widget.children.map((c) {
          final IconData childIcon = c.isGirl ? Icons.face_3 : Icons.face_6;
          final Color iconColor = c.isGirl ? Palette.girlPink : Palette.boyBlue;
          final Color iconBg = c.isGirl ? Palette.girlPink.withValues(alpha: 0.12) : Palette.boyBlue.withValues(alpha: 0.12);

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(backgroundColor: iconBg, radius: 22, child: Icon(childIcon, size: 26, color: iconColor)),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${c.firstName} ${c.lastName}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            Text('${c.grade} • ${c.heightCm} cm', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                          ],
                        ),
                      ),
                      if (c.needsBooster)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(6)),
                          child: const Text('Réhausseur requis', style: TextStyle(color: Palette.warningOrange, fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      const SizedBox(width: 6),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, color: Palette.brandPrimary),
                        tooltip: 'Modifier',
                        onPressed: () => _openChildModal(existingChild: c),
                      ),
                    ],
                  ),
                  if (c.activities.isNotEmpty) ...[
                    const Divider(height: 16),
                    Row(
                      children: [
                        const Text('Clubs & Activités : ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54)),
                        Wrap(
                          spacing: 4,
                          children: c.activities
                              .map((act) => Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(color: Palette.brandPrimary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                                    child: Text(act, style: const TextStyle(fontSize: 11, color: Palette.brandPrimary, fontWeight: FontWeight.bold)),
                                  ))
                              .toList(),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}