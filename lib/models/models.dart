import 'dart:math';

enum Gender { girl, boy }
enum RequestStatus { pending, proposed, accepted, completed }
enum TripStatus { scheduled, enRoute, pickedUp, droppedOff }

class Child {
  final String id;
  String firstName;
  String lastName;
  String grade;
  int heightCm;
  Gender gender;
  List<String> activities;

  Child({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.grade,
    required this.heightCm,
    this.gender = Gender.boy,
    List<String>? activities,
  }) : activities = activities ?? [];

  bool get needsBooster => heightCm < 150;
  bool get isGirl => gender == Gender.girl;
  bool playsActivity(String act) =>
      activities.any((a) => a.toLowerCase() == act.toLowerCase());
}

class VehicleInfo {
  final String id;
  String model;
  String plateNumber;
  int availableSeats;
  int boosterSeatsAvailable;
  int babySeatsAvailable;

  VehicleInfo({
    required this.id,
    required this.model,
    required this.plateNumber,
    required this.availableSeats,
    required this.boosterSeatsAvailable,
    this.babySeatsAvailable = 0,
  });
}

class TripCodeGenerator {
  static const String _base32Chars = '23456789ABCDEFGHJKMNPQRSTVWXYZ';

  static String generate({String locationPrefix = 'SAV', int length = 4}) {
    final random = Random.secure();
    final buffer = StringBuffer('$locationPrefix-');
    for (int i = 0; i < length; i++) {
      final index = random.nextInt(_base32Chars.length);
      buffer.write(_base32Chars[index]);
    }
    return buffer.toString();
  }
}

class UserProfile {
  String firstName;
  String lastName;
  String email;
  String phone;
  String city;
  bool isVerified;
  final String referralCode;

  UserProfile({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.city,
    this.isVerified = true,
    String? referralCode,
  }) : referralCode = referralCode ?? TripCodeGenerator.generate(locationPrefix: 'POOL', length: 4);
}

class RideRequest {
  final String id;
  final String tripCode;
  final String origin;
  final String destination;
  final String date;
  final String time;
  final bool isRecurring;
  final String? recurrenceRule;
  final List<Child> children;
  final String parentName;
  RequestStatus status;
  String? driverName;
  String? comment;
  final double distanceKm;
  final int estimatedMinutes;
  final bool isClubTrip; // Ajouté ici

  RideRequest({
    required this.id,
    required this.tripCode,
    required this.origin,
    required this.destination,
    required this.date,
    required this.time,
    this.isRecurring = false,
    this.recurrenceRule,
    required this.children,
    required this.parentName,
    required this.status,
    this.driverName,
    this.comment,
    required this.distanceKm,
    required this.estimatedMinutes,
    this.isClubTrip = false, // Initialisé ici avec une valeur par défaut
  });
}


class ClubEvent {
  final String id;
  final String title;
  final String clubName;
  final String activityTag;
  final String date;
  final String meetingTime;
  final String arrivalTime; // Heure d'arrivée au match
  final String meetingPlace;
  final String matchLocation;
  int totalKidsConvoked;
  List<String> registeredCarModels;
  int totalSeatsOffered;
  List<String> registeredKids;
  int boostersRequired;

  ClubEvent({
    required this.id,
    required this.title,
    required this.clubName,
    required this.activityTag,
    required this.date,
    required this.meetingTime,
    required this.arrivalTime,
    required this.meetingPlace,
    required this.matchLocation,
    required this.totalKidsConvoked,
    required this.registeredCarModels,
    required this.totalSeatsOffered,
    List<String>? registeredKids,
    this.boostersRequired = 0,
  }) : registeredKids = registeredKids ?? [];

  int get missingSeats => totalKidsConvoked - totalSeatsOffered;
  bool get isFullyCovered => totalSeatsOffered >= totalKidsConvoked;
}

class ClubGroup {
  final String id;
  final String name;
  final String activityTag;
  final String inviteCode;
  final bool isAdmin;
  final List<ClubEvent> events;

  ClubGroup({
    required this.id,
    required this.name,
    required this.activityTag,
    required this.inviteCode,
    required this.isAdmin,
    List<ClubEvent>? events,
  }) : events = events ?? [];
}