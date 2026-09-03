import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/palette.dart';

class ClubsListScreen extends StatefulWidget {
  final List<ClubGroup> groups;
  final VehicleInfo activeVehicle;
  final List<Child> myChildren;
  final String userFirstName;
  final void Function(String name, String sport) onCreateGroup;
  final void Function(String code) onJoinGroup;
  final void Function(ClubGroup group, ClubEvent event) onAddEventToGroup, onVolunteerDriver;
  final void Function(ClubGroup group, ClubEvent event, Child child) onRegisterChild;

  const ClubsListScreen({
    super.key,
    required this.groups,
    required this.activeVehicle,
    required this.myChildren,
    required this.userFirstName,
    required this.onCreateGroup,
    required this.onJoinGroup,
    required this.onAddEventToGroup,
    required this.onVolunteerDriver,
    required this.onRegisterChild,
  });

  @override
  State<ClubsListScreen> createState() => _ClubsListScreenState();
}

class _ClubsListScreenState extends State<ClubsListScreen> {
  void _showCreateGroupModal(BuildContext context) {
    final nameCtrl = TextEditingController();
    String selSport = 'Football';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Créer un groupe (Entraîneur / Responsable)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nom de l\'équipe (ex: FC Savigny J2)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selSport,
                decoration: const InputDecoration(labelText: 'Sport / Activité', border: OutlineInputBorder()),
                items: ['Football', 'Natation', 'Musique', 'Tennis'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) {
                  if (v != null) setModalState(() => selSport = v);
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Palette.brandPrimary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () {
                  if (nameCtrl.text.trim().isNotEmpty) {
                    widget.onCreateGroup(nameCtrl.text.trim(), selSport);
                    setState(() {});
                    Navigator.pop(ctx);
                  }
                },
                child: const Text('Générer le code du groupe privé'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showJoinGroupModal(BuildContext context) {
    final codeCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rejoindre un club'),
        content: TextField(
          controller: codeCtrl,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(hintText: 'Code (ex: FCSAV-8K4T)', border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () {
              if (codeCtrl.text.isNotEmpty) {
                widget.onJoinGroup(codeCtrl.text.trim());
                setState(() {});
                Navigator.pop(ctx);
              }
            },
            child: const Text('Rejoindre'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes Clubs & Groupes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Palette.brandAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Rejoindre via code', style: TextStyle(fontSize: 12)),
                  onPressed: () => _showJoinGroupModal(context),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Palette.brandPrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  icon: const Icon(Icons.sports),
                  label: const Text('Créer mon équipe', style: TextStyle(fontSize: 12)),
                  onPressed: () => _showCreateGroupModal(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text('Groupes rejoints :', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 10),
          if (widget.groups.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('Vous n\'avez rejoint aucun club.', style: TextStyle(color: Colors.grey)),
              ),
            ),
          ...widget.groups.map((g) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: g.isAdmin ? Palette.brandPrimary : Colors.grey.shade300, width: g.isAdmin ? 2 : 1),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: Palette.brandPrimary.withValues(alpha: 0.1),
                    child: const Icon(Icons.group, color: Palette.brandPrimary),
                  ),
                  title: Text(g.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${g.events.length} match(es) planifié(s)'),
                  trailing: g.isAdmin
                      ? Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: Palette.brandPrimary, borderRadius: BorderRadius.circular(6)),
                          child: const Text('Entraîneur', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        )
                      : const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GroupDetailScreen(
                        group: g,
                        activeVehicle: widget.activeVehicle,
                        myChildren: widget.myChildren,
                        userFirstName: widget.userFirstName,
                        onAddEventToGroup: widget.onAddEventToGroup,
                        onVolunteerDriver: widget.onVolunteerDriver,
                        onRegisterChild: widget.onRegisterChild,
                      ),
                    ),
                  ).then((_) => setState(() {})),
                ),
              )),
        ],
      ),
    );
  }
}

class GroupDetailScreen extends StatefulWidget {
  final ClubGroup group;
  final VehicleInfo activeVehicle;
  final List<Child> myChildren;
  final String userFirstName;
  final void Function(ClubGroup group, ClubEvent event) onAddEventToGroup, onVolunteerDriver;
  final void Function(ClubGroup group, ClubEvent event, Child child) onRegisterChild;

  const GroupDetailScreen({
    super.key,
    required this.group,
    required this.activeVehicle,
    required this.myChildren,
    required this.userFirstName,
    required this.onAddEventToGroup,
    required this.onVolunteerDriver,
    required this.onRegisterChild,
  });

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> {
  static const List<String> _daysOfWeek = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'];
  static const List<String> _months = ['janvier', 'février', 'mars', 'avril', 'mai', 'juin', 'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'];

  String _formatDate(DateTime dt) {
    return '${_daysOfWeek[dt.weekday - 1]} ${dt.day} ${_months[dt.month - 1]} ${dt.year}';
  }

  void _showAddEventModal() {
    final tCtrl = TextEditingController();
    DateTime selectedDate = DateTime.now().add(const Duration(days: 3));
    final mtCtrl = TextEditingController(text: '09:00');
    final arrivalCtrl = TextEditingController(text: '10:15');
    final mpCtrl = TextEditingController(text: widget.group.name.contains('Savigny') ? 'Parking de Savigny' : 'Point de rendez-vous');
    final destCtrl = TextEditingController();
    final kCtrl = TextEditingController(text: '12');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Ajouter un match au calendrier', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                TextField(controller: tCtrl, decoration: const InputDecoration(labelText: 'Titre du match (ex: Match vs Lausanne)', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () async {
                    final pickedDate = await showDatePicker(
                      context: ctx,
                      initialDate: selectedDate,
                      firstDate: DateTime.now().subtract(const Duration(days: 1)),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (pickedDate != null) {
                      setModalState(() => selectedDate = pickedDate);
                    }
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Date du match',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.calendar_month, color: Palette.brandPrimary),
                    ),
                    child: Text(_formatDate(selectedDate), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: TextField(controller: mtCtrl, decoration: const InputDecoration(labelText: 'Heure RDV (Départ)', border: OutlineInputBorder()))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: arrivalCtrl, decoration: const InputDecoration(labelText: 'Heure d\'arrivée match', border: OutlineInputBorder()))),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(controller: mpCtrl, decoration: const InputDecoration(labelText: 'Lieu de rassemblement fixe', border: OutlineInputBorder())),
                const SizedBox(height: 8),
                TextField(controller: destCtrl, decoration: const InputDecoration(labelText: 'Lieu du match (Destination)', border: OutlineInputBorder())),
                const SizedBox(height: 8),
                TextField(controller: kCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Nombre de joueurs convoqués', border: OutlineInputBorder())),
                const SizedBox(height: 16),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Palette.brandPrimary, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(48)),
                  onPressed: () {
                    if (tCtrl.text.isNotEmpty) {
                      widget.onAddEventToGroup(
                        widget.group,
                        ClubEvent(
                          id: 'e_${DateTime.now().millisecondsSinceEpoch}',
                          title: tCtrl.text.trim(),
                          clubName: widget.group.name,
                          activityTag: widget.group.activityTag,
                          date: _formatDate(selectedDate),
                          meetingTime: mtCtrl.text.trim(),
                          arrivalTime: arrivalCtrl.text.trim(),
                          meetingPlace: mpCtrl.text.trim(),
                          matchLocation: destCtrl.text.trim(),
                          totalKidsConvoked: int.tryParse(kCtrl.text) ?? 10,
                          registeredCarModels: [],
                          totalSeatsOffered: 0,
                        ),
                      );
                      Navigator.pop(ctx);
                      setState(() {});
                    }
                  },
                  child: const Text('Publier l\'événement'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _simulateWhatsAppShare() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Message WhatsApp prêt à envoyer'),
        content: Text(
          '« Salut les parents ! 👋\nJ\'ai créé notre groupe d\'équipe *${widget.group.name}* sur KidPool pour organiser nos covoiturages de matches.\n\nTéléchargez l\'app et entrez notre code privé pour rejoindre le groupe : \n👉 *${widget.group.inviteCode}* »',
          style: const TextStyle(fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Message copié dans le presse-papier !')));
            },
            child: const Text('Copier le texte'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.group.name)),
      floatingActionButton: widget.group.isAdmin
          ? FloatingActionButton.extended(
              backgroundColor: Palette.brandPrimary,
              foregroundColor: Colors.white,
              onPressed: _showAddEventModal,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter un match'),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Palette.brandPrimary.withValues(alpha: 0.3)),
            ),
            child: Column(
              children: [
                const Text('Code d\'invitation privé (pour les parents) :', style: TextStyle(fontSize: 13, color: Colors.black54)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(color: Palette.brandPrimary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                  child: Text(widget.group.inviteCode, style: const TextStyle(color: Palette.brandPrimary, fontWeight: FontWeight.w900, fontSize: 22, letterSpacing: 2)),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Palette.brandAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.share, size: 16),
                  label: const Text('Envoyer via WhatsApp'),
                  onPressed: _simulateWhatsAppShare,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('Calendrier des matches de l\'équipe :', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          if (widget.group.events.isEmpty)
            const Center(child: Text('Aucun match planifié pour le moment.', style: TextStyle(color: Colors.grey))),
          ...widget.group.events.map((event) {
            final isCovered = event.isFullyCovered;
            final isDriver = event.registeredCarModels.any((c) => c.contains('${widget.userFirstName} G.'));
            final isMyKid = widget.myChildren.any((child) => event.registeredKids.any((k) => k.contains(child.firstName)));

            Child? matchingChild;
            for (final c in widget.myChildren) {
              if (c.playsActivity(event.activityTag)) {
                matchingChild = c;
                break;
              }
            }

            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: isCovered ? Palette.brandAccent : Palette.warningOrange, width: 1.5),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(event.date, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        if (isCovered) const Icon(Icons.check_circle, color: Palette.brandAccent, size: 18),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(event.title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('📍 RDV départ à ${event.meetingTime} : ${event.meetingPlace}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text('🏁 Arrivée match à ${event.arrivalTime} : ${event.matchLocation}', style: const TextStyle(fontSize: 13, color: Colors.black87)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Convoqués : ${event.totalKidsConvoked}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        Text(
                          isCovered ? 'Complet ✓' : 'Manque ${event.missingSeats} pl.',
                          style: TextStyle(color: isCovered ? Palette.brandAccent : Palette.warningOrange, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text('Voitures : ${event.registeredCarModels.join(", ")}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
                    if (event.registeredKids.isNotEmpty)
                      Text('Enfants : ${event.registeredKids.join(", ")}', style: const TextStyle(fontSize: 11, color: Palette.brandPrimary, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 14),
                    if (isDriver)
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: const Color(0xFFD1FAE5), borderRadius: BorderRadius.circular(10)),
                        child: const Row(
                          children: [
                            Icon(Icons.check_circle, color: Palette.brandAccent, size: 18),
                            SizedBox(width: 8),
                            Expanded(child: Text('Vous conduisez !', style: TextStyle(color: Palette.brandAccent, fontWeight: FontWeight.bold, fontSize: 12))),
                          ],
                        ),
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Palette.brandPrimary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 10),
                              ),
                              icon: const Icon(Icons.directions_car, size: 16),
                              label: const Text('Je conduis', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              onPressed: () {
                                widget.onVolunteerDriver(widget.group, event);
                                setState(() {});
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isMyKid ? Colors.grey.shade200 : Palette.brandAccent,
                                foregroundColor: isMyKid ? Colors.black87 : Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 10),
                              ),
                              icon: Icon(isMyKid ? Icons.check : Icons.airline_seat_recline_normal, size: 16),
                              label: Text(isMyKid ? 'Inscrit ✓' : 'Besoin place', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              onPressed: isMyKid
                                  ? null
                                  : () {
                                      if (matchingChild != null) {
                                        widget.onRegisterChild(widget.group, event, matchingChild);
                                        setState(() {});
                                      } else {
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Aucun enfant inscrit pour ce sport.')));
                                      }
                                    },
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}