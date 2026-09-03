import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/palette.dart';
import '../widgets/vivid_map_painter.dart';
import '../widgets/qr_scanner_widgets.dart';

class TripCodeBadge extends StatelessWidget {
  final String code;
  const TripCodeBadge({super.key, required this.code});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: Palette.brandPrimary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Palette.brandPrimary.withValues(alpha: 0.25)),
      ),
      child: Text(
        code,
        style: const TextStyle(
          color: Palette.brandPrimary,
          fontWeight: FontWeight.w900,
          fontSize: 11,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

// -------------------------------------------------------------
// VUE PARENT
// -------------------------------------------------------------
class ParentDashboardView extends StatefulWidget {
  final TripStatus status;
  final List<RideRequest> requests;
  final List<Child> myChildren;
  final VoidCallback onOpenClubs;
  final ValueChanged<RideRequest> onAccept;
  final ValueChanged<RideRequest> onReject;
  final ValueChanged<RideRequest> onNewRequest;
  final ValueChanged<String> onDeleteRequest;
  final ValueChanged<TripStatus> onStateChange;

  const ParentDashboardView({
    super.key,
    required this.status,
    required this.requests,
    required this.myChildren,
    required this.onOpenClubs,
    required this.onAccept,
    required this.onReject,
    required this.onNewRequest,
    required this.onDeleteRequest,
    required this.onStateChange,
  });

  @override
  State<ParentDashboardView> createState() => _ParentDashboardViewState();
}

class _ParentDashboardViewState extends State<ParentDashboardView> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  static const List<String> _daysOfWeek = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'];
  static const List<String> _months = ['janvier', 'février', 'mars', 'avril', 'mai', 'juin', 'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'];

  String _formatDate(DateTime dt) {
    return '${_daysOfWeek[dt.weekday - 1]} ${dt.day} ${_months[dt.month - 1]} ${dt.year}';
  }

  String _getDayName(DateTime dt) {
    return _daysOfWeek[dt.weekday - 1];
  }

  void _showQrPass(RideRequest trip) {
    showDialog(
      context: context,
      builder: (context) => QrPassModal(trip: trip),
    );
  }

  void _openNewTripModal(BuildContext context) {
    final originCtrl = TextEditingController(text: 'École de Savigny');
    final destCtrl = TextEditingController(text: 'Terrain de foot Forel');
    final timeCtrl = TextEditingController(text: '16:30');

    DateTime selectedDateTime = DateTime.now();
    bool isRecurring = false;
    String currentDay = _getDayName(selectedDateTime);
    String recurrenceRule = 'Chaque semaine ($currentDay)';

    final Set<String> selectedChildIds = {if (widget.myChildren.isNotEmpty) widget.myChildren.first.id};

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final selectedList = widget.myChildren.where((c) => selectedChildIds.contains(c.id)).toList();
          final totalBoosters = selectedList.where((c) => c.needsBooster).length;

          return Padding(
            padding: EdgeInsets.only(
              left: 20, right: 20, top: 20,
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
                      const Text('Déclarer un nouveau trajet personnel', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text('Enfant(s) concerné(s) :', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: widget.myChildren.map((child) {
                      final isSelected = selectedChildIds.contains(child.id);
                      return FilterChip(
                        avatar: Icon(child.isGirl ? Icons.face_3 : Icons.face_6, size: 16, color: child.isGirl ? Palette.girlPink : Palette.boyBlue),
                        label: Text('${child.firstName} (${child.heightCm} cm)'),
                        selected: isSelected,
                        selectedColor: Palette.brandPrimary.withValues(alpha: 0.15),
                        onSelected: (bool selected) {
                          setModalState(() {
                            if (selected) {
                              selectedChildIds.add(child.id);
                            } else if (selectedChildIds.length > 1) {
                              selectedChildIds.remove(child.id);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  if (totalBoosters > 0) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(8)),
                      child: Text('⚠ $totalBoosters réhausseur(s) requis (< 150 cm).',
                          style: const TextStyle(color: Palette.warningOrange, fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextField(controller: originCtrl, decoration: const InputDecoration(labelText: 'Lieu de départ', border: OutlineInputBorder())),
                  const SizedBox(height: 8),
                  TextField(controller: destCtrl, decoration: const InputDecoration(labelText: 'Lieu de dépose', border: OutlineInputBorder())),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        flex: 6,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () async {
                            final pickedDate = await showDatePicker(
                              context: context,
                              initialDate: selectedDateTime,
                              firstDate: DateTime.now().subtract(const Duration(days: 1)),
                              lastDate: DateTime.now().add(const Duration(days: 365)),
                            );
                            if (pickedDate != null) {
                              setModalState(() {
                                selectedDateTime = pickedDate;
                                currentDay = _getDayName(pickedDate);
                              });
                            }
                          },
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Date du trajet',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.calendar_month, color: Palette.brandPrimary, size: 20),
                            ),
                            child: Text(_formatDate(selectedDateTime), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 4,
                        child: TextField(
                          controller: timeCtrl,
                          decoration: const InputDecoration(labelText: 'Heure', prefixIcon: Icon(Icons.access_time, size: 18), border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Palette.brandAccent,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Publier la demande personnelle', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    onPressed: () {
                      final newCode = TripCodeGenerator.generate(locationPrefix: 'SAV', length: 4);
                      widget.onNewRequest(RideRequest(
                        id: 'req_${DateTime.now().millisecondsSinceEpoch}',
                        tripCode: newCode,
                        origin: originCtrl.text.trim(),
                        destination: destCtrl.text.trim(),
                        date: _formatDate(selectedDateTime),
                        time: timeCtrl.text.trim(),
                        isRecurring: isRecurring,
                        recurrenceRule: isRecurring ? recurrenceRule : null,
                        children: selectedList,
                        parentName: 'Julien G.',
                        status: RequestStatus.pending,
                        distanceKm: 6.2,
                        estimatedMinutes: 12,
                        isClubTrip: false,
                      ));
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final myTrips = widget.requests.where((r) => r.parentName == 'Julien G.' || r.isClubTrip).toList();
    final clubTrips = myTrips.where((r) => r.isClubTrip).toList();
    final personalTrips = myTrips.where((r) => !r.isClubTrip).toList();

    final activeClub = clubTrips.where((r) => r.status != RequestStatus.completed).toList();
    final activePersonal = personalTrips.where((r) => r.status != RequestStatus.completed).toList();

    RideRequest? ongoingTrip;
    for (final r in [...activeClub, ...activePersonal]) {
      if (r.status == RequestStatus.accepted) {
        ongoingTrip = r;
        break;
      }
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Palette.brandAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.add_circle, size: 20),
                label: const Text('+ Trajet Perso', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                onPressed: () => _openNewTripModal(context),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Palette.brandPrimary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.group, size: 20),
                label: const Text('Clubs & Matches', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                onPressed: widget.onOpenClubs,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (ongoingTrip != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on, color: Palette.brandPrimary, size: 18),
                    const SizedBox(width: 4),
                    Text('Suivi Live : ${ongoingTrip.isClubTrip ? ongoingTrip.parentName : ongoingTrip.children.map((c) => c.firstName).join(", ")}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(color: Palette.brandAccent.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)),
                  child: const Text('GPS Live ●', style: TextStyle(color: Palette.brandAccent, fontWeight: FontWeight.bold, fontSize: 11)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Container(
            height: 190,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 8)],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: [
                  CustomPaint(size: Size.infinite, painter: VividMapPainter(status: widget.status)),
                  Positioned(
                    top: 10, left: 10, right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TripCodeBadge(code: ongoingTrip.tripCode),
                          Text('${ongoingTrip.estimatedMinutes} min', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          Text(ongoingTrip.time, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Palette.brandAccent)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        const Text('⚽ Tournées de Clubs & Matches', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Palette.brandPrimary)),
        const SizedBox(height: 8),
        if (activeClub.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: const Text('Aucun match de club validé ou planifié pour l\'instant.', style: TextStyle(color: Colors.grey, fontSize: 13)),
          )
        else
          ...activeClub.map((trip) => _buildTripCard(trip, isClub: true)),
        const SizedBox(height: 20),
        const Text('🚗 Trajets Personnels & École', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Palette.brandAccent)),
        const SizedBox(height: 8),
        if (activePersonal.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: const Text('Aucun trajet personnel actif.', style: TextStyle(color: Colors.grey, fontSize: 13)),
          )
        else
          ...activePersonal.map((trip) => _buildTripCard(trip, isClub: false)),
      ],
    );
  }

  Widget _buildTripCard(RideRequest trip, {required bool isClub}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isClub ? Palette.brandPrimary.withValues(alpha: 0.4) : Palette.brandAccent.withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  TripCodeBadge(code: trip.tripCode),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: isClub ? Palette.brandPrimary.withValues(alpha: 0.1) : Palette.brandAccent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      isClub ? 'Équipe : ${trip.parentName}' : 'Personnel',
                      style: TextStyle(fontSize: 10, color: isClub ? Palette.brandPrimary : Palette.brandAccent, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              Text('${trip.date} • ${trip.time}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 8),
          Text('${trip.origin} ➔ ${trip.destination}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 4),
          Text('Conduit par : ${trip.driverName ?? "En attente de chauffeur"}', style: const TextStyle(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.w600)),
          if (trip.status == RequestStatus.accepted && !trip.isClubTrip) ...[
            const SizedBox(height: 8),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Palette.brandPrimary, elevation: 0, side: const BorderSide(color: Palette.brandPrimary)),
              icon: const Icon(Icons.qr_code, size: 16),
              label: const Text('Pass Montée QR', style: TextStyle(fontSize: 11)),
              onPressed: () => _showQrPass(trip),
            ),
          ],
        ],
      ),
    );
  }
}

// -------------------------------------------------------------
// VUE CONDUCTEUR
// -------------------------------------------------------------
class DriverDashboardView extends StatefulWidget {
  final TripStatus status;
  final ValueChanged<TripStatus> onStatusChange;
  final VehicleInfo vehicle;
  final List<RideRequest> requests;
  final String driverName;
  final VoidCallback onOpenClubs;
  final ValueChanged<RideRequest> onPropose;

  const DriverDashboardView({
    super.key,
    required this.status,
    required this.onStatusChange,
    required this.vehicle,
    required this.requests,
    required this.driverName,
    required this.onOpenClubs,
    required this.onPropose,
  });

  @override
  State<DriverDashboardView> createState() => _DriverDashboardViewState();
}

class _DriverDashboardViewState extends State<DriverDashboardView> {
  void _openScanner(RideRequest trip) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QrScannerModal(
          trip: trip,
          onValidated: () => widget.onStatusChange(TripStatus.pickedUp),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final confirmed = widget.requests.where((r) => r.status == RequestStatus.accepted).toList();
    final clubConfirmed = confirmed.where((r) => r.isClubTrip).toList();
    final personalConfirmed = confirmed.where((r) => !r.isClubTrip).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade300)),
          child: Row(
            children: [
              const Icon(Icons.directions_car, color: Palette.brandPrimary),
              const SizedBox(width: 10),
              Expanded(child: Text('${widget.vehicle.model} • ${widget.vehicle.availableSeats} places', style: const TextStyle(fontWeight: FontWeight.bold))),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(backgroundColor: Palette.brandPrimary, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(44)),
          icon: const Icon(Icons.group),
          label: const Text('Gérer les matches de clubs & tournées'),
          onPressed: widget.onOpenClubs,
        ),
        const SizedBox(height: 20),
        const Text('⚽ Mes Tournées de Matches (Clubs)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Palette.brandPrimary)),
        const SizedBox(height: 8),
        if (clubConfirmed.isEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: const Text('Aucune tournée de club validée pour le moment.', style: TextStyle(color: Colors.grey, fontSize: 13)),
          )
        else
          ...clubConfirmed.map((trip) => _buildDriverTripCard(trip, isClub: true)),
        const SizedBox(height: 20),
        const Text('🚗 Mes Courses Personnelles', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Palette.brandAccent)),
        const SizedBox(height: 8),
        if (personalConfirmed.isEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: const Text('Aucune course personnelle confirmée.', style: TextStyle(color: Colors.grey, fontSize: 13)),
          )
        else
          ...personalConfirmed.map((trip) => _buildDriverTripCard(trip, isClub: false)),
      ],
    );
  }

  Widget _buildDriverTripCard(RideRequest trip, {required bool isClub}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isClub ? Palette.brandPrimary : Palette.brandAccent, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TripCodeBadge(code: trip.tripCode),
              Text('${trip.date} • ${trip.time}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 8),
          Text('${trip.origin} ➔ ${trip.destination}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Palette.brandAccent, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(38)),
            icon: const Icon(Icons.qr_code_scanner, size: 16),
            label: const Text('Scanner le Pass Enfant'),
            onPressed: () => _openScanner(trip),
          ),
        ],
      ),
    );
  }
}

class EditProfileScreen extends StatefulWidget {
  final UserProfile profile;
  const EditProfileScreen({super.key, required this.profile});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _firstCtrl, _lastCtrl;

  @override
  void initState() {
    super.initState();
    _firstCtrl = TextEditingController(text: widget.profile.firstName);
    _lastCtrl = TextEditingController(text: widget.profile.lastName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mon Profil')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(controller: _firstCtrl, decoration: const InputDecoration(labelText: 'Prénom', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: _lastCtrl, decoration: const InputDecoration(labelText: 'Nom de famille', border: OutlineInputBorder())),
          const SizedBox(height: 24),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Palette.brandPrimary, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(50)),
            onPressed: () => Navigator.pop(
              context,
              UserProfile(
                firstName: _firstCtrl.text.trim(),
                lastName: _lastCtrl.text.trim(),
                email: widget.profile.email,
                phone: widget.profile.phone,
                city: widget.profile.city,
                isVerified: widget.profile.isVerified,
                referralCode: widget.profile.referralCode,
              ),
            ),
            child: const Text('Enregistrer les modifications', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          ),
        ],
      ),
    );
  }
}

class ReferralScreen extends StatelessWidget {
  final String referralCode;
  const ReferralScreen({super.key, required this.referralCode});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inviter des parents & Clubs')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Votre code d\'invitation personnel :', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Palette.brandPrimary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: Palette.brandPrimary)),
                child: Text(referralCode, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Palette.brandPrimary, letterSpacing: 2)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}