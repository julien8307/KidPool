import 'package:flutter/material.dart';
import 'models/models.dart';
import 'theme/palette.dart';
import 'screens/family_screen.dart';
import 'screens/vehicle_screen.dart';
import 'screens/clubs_screen.dart';
import 'screens/dashboard_screen.dart';

void main() {
  runApp(const KidPoolApp());
}

class KidPoolApp extends StatefulWidget {
  const KidPoolApp({super.key});

  @override
  State<KidPoolApp> createState() => _KidPoolAppState();
}

class _KidPoolAppState extends State<KidPoolApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KidPool',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Palette.bgLight,
        colorScheme: ColorScheme.fromSeed(seedColor: Palette.brandPrimary),
      ),
      darkTheme: ThemeData.dark(useMaterial3: true).copyWith(
        colorScheme: ColorScheme.fromSeed(seedColor: Palette.brandPrimary, brightness: Brightness.dark),
      ),
      home: MainInterface(
        themeMode: _themeMode,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

class MainInterface extends StatefulWidget {
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;

  const MainInterface({super.key, required this.themeMode, required this.onToggleTheme});

  @override
  State<MainInterface> createState() => _MainInterfaceState();
}

class _MainInterfaceState extends State<MainInterface> {
  bool _isDriver = false; 
  TripStatus _tripStatus = TripStatus.enRoute;

 UserProfile _userProfile = UserProfile(
    firstName: 'Julien',
    lastName: 'Geneyne',
    email: 'julien.geneyne@example.com',
    phone: '+41 79 123 45 67',
    city: 'Savigny',
    isVerified: true,
    referralCode: 'POOL-8K4T',
  );

  final List<VehicleInfo> _vehicles = [
    VehicleInfo(
      id: 'v1',
      model: 'Volkswagen ID. Buzz',
      plateNumber: 'VD 482 190',
      availableSeats: 4,
      boosterSeatsAvailable: 2,
      babySeatsAvailable: 1,
    ),
  ];

  String _selectedVehicleId = 'v1';

  VehicleInfo get _activeVehicle {
    for (final v in _vehicles) {
      if (v.id == _selectedVehicleId) return v;
    }
    return _vehicles.first;
  }

  final List<Child> _myChildren = [
    Child(
      id: '1',
      firstName: 'Lily',
      lastName: 'Geneyne',
      grade: '7P Savigny',
      heightCm: 142,
      gender: Gender.girl,
      activities: ['Natation', 'Musique'],
    ),
    Child(
      id: '2',
      firstName: 'Ilan',
      lastName: 'Geneyne',
      grade: '6P Savigny',
      heightCm: 136,
      gender: Gender.boy,
      activities: ['Football'],
    ),
  ];

  late List<RideRequest> _requests;
  late List<ClubGroup> _myGroups;

  @override
  void initState() {
    super.initState();
    _requests = [
      RideRequest(
        id: 'r1',
        tripCode: 'SAV-7K2M',
        origin: 'École de Savigny',
        destination: 'Terrain de foot Forel',
        date: 'Mercredi 9 septembre 2026',
        time: '16:30',
        isRecurring: true,
        recurrenceRule: 'Chaque semaine (Mercredi)',
        children: [_myChildren[1]],
        parentName: 'Julien G.',
        status: RequestStatus.accepted,
        driverName: 'Julien G. (ID. Buzz)',
        comment: 'Réhausseur prêt sur siège passager droit.',
        distanceKm: 6.4,
        estimatedMinutes: 11,
      ),
    ];

    _myGroups = [
      ClubGroup(
        id: 'g1',
        name: 'FC Savigny J2',
        activityTag: 'Football',
        inviteCode: 'FCSAV-8K4T',
        isAdmin: true,
        events: [
          ClubEvent(
            id: 'e1',
            title: 'Match championnat vs Pully',
            clubName: 'FC Savigny J2',
            activityTag: 'Football',
            date: 'Samedi 12 septembre 2026',
            meetingTime: '08:15',
            arrivalTime: '09:00',
            meetingPlace: 'Parking Terrain En Raval (Forel)',
            matchLocation: 'Complexe sportif de Rochettaz (Pully)',
            totalKidsConvoked: 12,
            registeredCarModels: ['Tesla Model Y (Marc V. - 4 places)'],
            totalSeatsOffered: 4,
            registeredKids: ['Noah (6P)', 'Léo (6P)', 'Maxime (5P)'],
            boostersRequired: 2,
          ),
        ],
      )
    ];
  }

  void _addChild(Child child) => setState(() => _myChildren.add(child));
  
  void _updateChild(Child updatedChild) {
    setState(() {
      final index = _myChildren.indexWhere((c) => c.id == updatedChild.id);
      if (index != -1) {
        _myChildren[index] = updatedChild;
      }
    });
  }

  void _addVehicle(VehicleInfo v) {
    setState(() {
      _vehicles.add(v);
      _selectedVehicleId = v.id;
    });
  }

  void _updateVehicle(VehicleInfo updatedV) {
    setState(() {
      final index = _vehicles.indexWhere((v) => v.id == updatedV.id);
      if (index != -1) {
        _vehicles[index] = updatedV;
      }
    });
  }

  void _deleteVehicle(String id) {
    if (_vehicles.length <= 1) return;
    setState(() {
      _vehicles.removeWhere((v) => v.id == id);
      if (_selectedVehicleId == id) _selectedVehicleId = _vehicles.first.id;
    });
  }

  void _addRequest(RideRequest r) => setState(() => _requests.insert(0, r));
  void _deleteRequest(String id) => setState(() => _requests.removeWhere((r) => r.id == id));

  void _openReferralScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReferralScreen(referralCode: _userProfile.referralCode),
      ),
    );
  }

  void _createGroup(String name, String sport) {
    setState(() {
      final newCode = TripCodeGenerator.generate(locationPrefix: 'GRP', length: 4);
      _myGroups.insert(
        0,
        ClubGroup(id: 'g_${DateTime.now().millisecondsSinceEpoch}', name: name, activityTag: sport, inviteCode: newCode, isAdmin: true),
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Équipe "$name" créée avec succès !'), backgroundColor: Palette.brandAccent));
  }

  void _joinGroup(String code) {
    setState(() {
      _myGroups.insert(
        0,
        ClubGroup(
          id: 'g_${DateTime.now().millisecondsSinceEpoch}',
          name: 'Club Rejoint ($code)',
          activityTag: 'Football',
          inviteCode: code.toUpperCase(),
          isAdmin: false,
          events: [],
        ),
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vous avez rejoint le groupe privé avec succès !'), backgroundColor: Palette.brandAccent));
  }

  void _addEventToGroup(ClubGroup group, ClubEvent event) {
    setState(() {
      group.events.insert(0, event);
    });
  }

  void _openClubsScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ClubsListScreen(
          groups: _myGroups,
          activeVehicle: _activeVehicle,
          myChildren: _myChildren,
          userFirstName: _userProfile.firstName,
          onCreateGroup: _createGroup,
          onJoinGroup: _joinGroup,
          onAddEventToGroup: _addEventToGroup,
          onVolunteerDriver: (group, event) {
            final driverLabel = '${_userProfile.firstName} G. (${_activeVehicle.model})';
            setState(() {
              event.registeredCarModels.add('$driverLabel - ${_activeVehicle.availableSeats} places');
              event.totalSeatsOffered += _activeVehicle.availableSeats;

              final newCode = TripCodeGenerator.generate(locationPrefix: 'CLUB', length: 4);
              _requests.insert(
                0,
                RideRequest(
                  id: 'req_club_${DateTime.now().millisecondsSinceEpoch}',
                  tripCode: newCode,
                  origin: event.meetingPlace,
                  destination: event.matchLocation,
                  date: event.date,
                  time: event.meetingTime,
                  isRecurring: false,
                  children: [],
                  parentName: group.name,
                  status: RequestStatus.accepted,
                  driverName: driverLabel,
                  comment: 'Tournée Club : ${event.title}',
                  distanceKm: 8.5,
                  estimatedMinutes: 15,
                  isClubTrip: true, // Indispensable pour le tri dans les deux tableaux de bord
                ),
              );
            });

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Tournée club ajoutée à votre planning (${_activeVehicle.availableSeats} places) !'),
                backgroundColor: Palette.brandAccent,
              ),
            );
          },
          onRegisterChild: (group, event, child) {
            setState(() {
              event.registeredKids.add('${child.firstName} (${child.grade})');
              if (child.needsBooster) {
                event.boostersRequired += 1;
              }
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _isDriver ? Palette.brandPrimary : Palette.brandAccent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _isDriver ? 'VOLANT' : 'PARENT',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
              ),
            ),
            const SizedBox(width: 8),
            const Text('KidPool', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w900, fontSize: 17)),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 6),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: _openReferralScreen,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: Palette.brandAccent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Palette.brandAccent.withValues(alpha: 0.3)),
                ),
                child: const Row(
                  children: [
                    Text('🎁', style: TextStyle(fontSize: 14)),
                    SizedBox(width: 4),
                    Text('Inviter', style: TextStyle(color: Palette.brandAccent, fontWeight: FontWeight.bold, fontSize: 12)),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              Switch(
                value: _isDriver,
                activeThumbColor: Palette.brandPrimary,
                inactiveThumbColor: Palette.brandAccent,
                onChanged: (val) => setState(() => _isDriver = val),
              ),
            ],
          )
        ],
      ),
      drawer: _buildDrawer(context),
      body: _isDriver
          ? DriverDashboardView(
              status: _tripStatus,
              onStatusChange: (s) => setState(() => _tripStatus = s),
              vehicle: _activeVehicle,
              requests: _requests,
              driverName: '${_userProfile.firstName} G.',
              onOpenClubs: _openClubsScreen,
              onPropose: (req) {
                setState(() {
                  req.status = RequestStatus.proposed;
                  req.driverName = '${_userProfile.firstName} G. (${_activeVehicle.model})';
                  req.comment = 'Réhausseur homologué disponible dans le véhicule.';
                });
              },
            )
          : ParentDashboardView(
              status: _tripStatus,
              requests: _requests,
              myChildren: _myChildren,
              onOpenClubs: _openClubsScreen,
              onAccept: (req) => setState(() => req.status = RequestStatus.accepted),
              onReject: (req) => setState(() {
                req.status = RequestStatus.pending;
                req.driverName = null;
                req.comment = null;
              }),
              onNewRequest: _addRequest,
              onDeleteRequest: _deleteRequest,
              onStateChange: (s) => setState(() => _tripStatus = s),
            ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () async {
                Navigator.pop(context);
                final updated = await Navigator.push<UserProfile>(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditProfileScreen(profile: _userProfile),
                  ),
                );
                if (updated != null) {
                  setState(() => _userProfile = updated);
                }
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.only(top: 50, bottom: 20, left: 20, right: 20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Palette.brandPrimary, Color(0xFF6366F1)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white,
                      child: Text(
                        '${_userProfile.firstName[0]}${_userProfile.lastName[0]}',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Palette.brandPrimary, fontSize: 18),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_userProfile.firstName} ${_userProfile.lastName}',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Container(
                            margin: const EdgeInsets.only(top: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(6)),
                            child: Text(
                              '${_userProfile.city} • CNI validée ✓',
                              style: const TextStyle(color: Colors.white, fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Material(
              color: Palette.brandPrimary.withValues(alpha: 0.1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Palette.brandPrimary.withValues(alpha: 0.25)),
              ),
              child: ListTile(
                leading: const Icon(Icons.group, color: Palette.brandPrimary, size: 24),
                title: const Text('Clubs', style: TextStyle(fontWeight: FontWeight.bold, color: Palette.brandPrimary)),
                subtitle: const Text('Gérer les équipes et tournées', style: TextStyle(fontSize: 12)),
                trailing: const Icon(Icons.chevron_right, color: Palette.brandPrimary),
                onTap: () {
                  Navigator.pop(context);
                  _openClubsScreen();
                },
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.escalator_warning, color: Palette.brandPrimary),
            title: const Text('Ma Famille', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${_myChildren.length} enfant(s) • Modifier/Ajouter'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FamilyScreen(
                    children: _myChildren,
                    onAddChild: _addChild,
                    onUpdateChild: _updateChild,
                  ),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.directions_car, color: Palette.brandAccent),
            title: const Text('Mes Véhicules', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${_vehicles.length} véhicule(s) • Modifier/Ajouter'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => {
              Navigator.pop(context),
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MultiVehicleScreen(
                    vehicles: _vehicles,
                    selectedId: _selectedVehicleId,
                    onSelect: (id) => setState(() => _selectedVehicleId = id),
                    onAdd: _addVehicle,
                    onUpdate: _updateVehicle,
                    onDelete: _deleteVehicle,
                  ),
                ),
              ),
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.brightness_6_outlined),
            title: const Text('Mode Sombre'),
            trailing: Switch(
              value: widget.themeMode == ThemeMode.dark,
              onChanged: (_) => widget.onToggleTheme(),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}