class AppUser {
  final String name, roll;
  const AppUser(this.name, this.roll);
}

class Event {
  final String id, section, title, fullTitle, societyCode, date, time, venue, art;
  final bool free;
  final int seatsLeft, seatsTotal, waitlist;
  final List<String> tags;
  const Event({
    required this.id, required this.section, required this.title, required this.fullTitle,
    required this.societyCode, required this.date, required this.time, required this.venue,
    required this.art, required this.free, required this.seatsLeft, required this.seatsTotal,
    required this.waitlist, required this.tags,
  });
  bool get isFull => seatsLeft <= 0;
  factory Event.fromJson(Map<String, dynamic> j) => Event(
        id: j['id'] as String, section: j['section'] as String, title: j['title'] as String,
        fullTitle: j['fullTitle'] as String, societyCode: j['societyCode'] as String,
        date: j['date'] as String, time: j['time'] as String, venue: j['venue'] as String,
        art: j['art'] as String, free: j['free'] as bool, seatsLeft: j['seatsLeft'] as int,
        seatsTotal: j['seatsTotal'] as int, waitlist: j['waitlist'] as int,
        tags: List<String>.from(j['tags'] as List),
      );
}

class HomeData {
  final String? clashAlert;
  final List<Event> events;
  const HomeData({required this.clashAlert, required this.events});
}

class Student {
  final String name, roll;
  final bool accepted;
  const Student(this.name, this.roll, this.accepted);
  factory Student.fromJson(Map<String, dynamic> j) =>
      Student(j['name'] as String, j['roll'] as String, j['accepted'] as bool);
}

class Slot {
  final String time;
  String status; // free, booked, pending
  String by;
  Slot(this.time, this.status, this.by);
  factory Slot.fromJson(Map<String, dynamic> j) =>
      Slot(j['time'] as String, j['status'] as String, j['by'] as String);
}

class Venue {
  final String id, name, type, art;
  final int seats;
  final List<Slot> slots;
  Venue(this.id, this.name, this.type, this.art, this.seats, this.slots);
  factory Venue.fromJson(Map<String, dynamic> j) => Venue(
        j['id'] as String, j['name'] as String, j['type'] as String, j['art'] as String, j['seats'] as int,
        (j['slots'] as List).map((s) => Slot.fromJson(s as Map<String, dynamic>)).toList(),
      );
  int get freeSlots => slots.where((s) => s.status == 'free').length;
}

/// status: confirmed, pending (payment not sent), verifying (proof sent), waitlist
class Pass {
  final String id, title, societyCode, art, date, time, venue, team, category;
  final int amount;
  String status;
  int waitlistPos;
  Pass({
    required this.id, required this.title, required this.societyCode, required this.art,
    required this.date, required this.time, required this.venue, required this.team,
    required this.category, required this.amount, required this.status, this.waitlistPos = 0,
  });
  factory Pass.fromJson(Map<String, dynamic> j) => Pass(
        id: j['id'] as String, title: j['title'] as String, societyCode: j['societyCode'] as String,
        art: j['art'] as String, date: j['date'] as String, time: j['time'] as String,
        venue: j['venue'] as String, team: j['team'] as String, category: j['category'] as String,
        amount: j['amount'] as int, status: j['status'] as String, waitlistPos: j['waitlistPos'] as int,
      );
}

class AlertItem {
  final String id, title, text, code, target;
  bool unread;
  AlertItem({required this.id, required this.title, required this.text, required this.code,
      required this.target, required this.unread});
  factory AlertItem.fromJson(Map<String, dynamic> j) => AlertItem(
        id: j['id'] as String, title: j['title'] as String, text: j['text'] as String,
        code: j['code'] as String, target: j['target'] as String, unread: j['unread'] as bool,
      );
}

enum Category { solo, team2, team3 }

extension CategoryX on Category {
  String get label => this == Category.solo ? 'Solo' : (this == Category.team2 ? 'Team of 2' : 'Team of 3');
  int get fee => this == Category.solo ? 150 : (this == Category.team2 ? 300 : 400);
  int get size => this == Category.solo ? 1 : (this == Category.team2 ? 2 : 3);
}

/// Registration in progress (S-07 to S-12).
class Draft {
  final Event event;
  Category? category;
  String team = '';
  String phone = '';
  String notes = '';
  String? method;
  final List<Student> teammates = [];
  Pass? pass;
  Draft(this.event);
  int get total => event.free ? 0 : (category?.fee ?? 0);
}
