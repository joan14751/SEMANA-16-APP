class Profile {
final String id;
final String? displayName;
final String? phone;
final String? role;


Profile({required this.id, this.displayName, this.phone, this.role});


factory Profile.fromMap(Map<String, dynamic> m) => Profile(
id: m['id'],
displayName: m['display_name'],
phone: m['phone'],
role: m['role'],
);
}


class Building {
final String id;
final String name;


Building({required this.id, required this.name});
factory Building.fromMap(Map<String, dynamic> m) => Building(id: m['id'], name: m['name']);
}


class Garage {
final String id;
final String number;
final bool allowReservations;


Garage({required this.id, required this.number, required this.allowReservations});
factory Garage.fromMap(Map<String, dynamic> m) => Garage(id: m['id'], number: m['number'], allowReservations: m['allow_reservations']);
}


class Reservation {
final String id;
final String garageId;
final String profileId;
final DateTime startAt;
final DateTime endAt;
final String status;


Reservation({required this.id, required this.garageId, required this.profileId, required this.startAt, required this.endAt, required this.status});
factory Reservation.fromMap(Map<String, dynamic> m) => Reservation(
id: m['id'],
garageId: m['garage_id'],
profileId: m['profile_id'],
startAt: DateTime.parse(m['start_at']),
endAt: DateTime.parse(m['end_at']),
status: m['status'] ?? 'confirmed'
);
}


class Report {
final String id;
final String title;
final String description;
final String? imagePath;
final String status;


Report({required this.id, required this.title, required this.description, this.imagePath, required this.status});
factory Report.fromMap(Map<String, dynamic> m) => Report(id: m['id'], title: m['title'], description: m['description'], imagePath: m['image_path'], status: m['status']);
}

