import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/models.dart';

/// One in-memory store for the whole app. Data is read from assets/data/clubsync.json
/// (mock data, no back end). Demo switches let us show error / empty states on demand.
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState I = AppState._();

  // Demo switches (Profile > Demo tools)
  bool simulateError = false;
  bool simulateEmpty = false;
  bool simulateLargeReceipt = false;
  int demoVersion = 0;
  int passVersion = 0;

  final ValueNotifier<int> tab = ValueNotifier<int>(0);

  AppUser user = const AppUser('Ayesha', '24F-0744');
  String clashAlert = '';
  List<Event> events = [];
  List<Venue> venues = [];
  List<Student> students = [];
  List<Pass> passes = [];
  List<AlertItem> alerts = [];
  Draft? draft;
  int _id = 100;

  Future<void> init() async {
    final j = jsonDecode(await rootBundle.loadString('assets/data/clubsync.json')) as Map<String, dynamic>;
    final u = j['user'] as Map<String, dynamic>;
    user = AppUser(u['name'] as String, u['roll'] as String);
    clashAlert = j['clashAlert'] as String;
    events = (j['events'] as List).map((e) => Event.fromJson(e as Map<String, dynamic>)).toList();
    students = (j['students'] as List).map((e) => Student.fromJson(e as Map<String, dynamic>)).toList();
    venues = (j['venues'] as List).map((e) => Venue.fromJson(e as Map<String, dynamic>)).toList();
    passes = (j['passes'] as List).map((e) => Pass.fromJson(e as Map<String, dynamic>)).toList();
    alerts = (j['alerts'] as List).map((e) => AlertItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  // ---- demo switches ----
  void setDemo({bool? error, bool? empty, bool? largeReceipt}) {
    if (error != null) simulateError = error;
    if (empty != null) simulateEmpty = empty;
    if (largeReceipt != null) simulateLargeReceipt = largeReceipt;
    demoVersion++;
    notifyListeners();
  }

  // ---- loading (with a short delay so the loading state is visible) ----
  Future<T> _guard<T>(T Function() f) async {
    await Future.delayed(const Duration(milliseconds: 700));
    if (simulateError) throw Exception('network');
    return f();
  }

  Future<HomeData> loadHome() => _guard(() => HomeData(
        clashAlert: simulateEmpty ? null : clashAlert,
        events: simulateEmpty ? <Event>[] : List<Event>.of(events),
      ));
  Future<Event> loadEvent(String id) => _guard(() => events.firstWhere((e) => e.id == id));
  Future<List<Venue>> loadVenues() => _guard(() => List<Venue>.of(venues));
  Future<List<Pass>> loadPasses() => _guard(() => simulateEmpty ? <Pass>[] : List<Pass>.of(passes));
  Future<Pass> loadPass(String id) => _guard(() => passes.firstWhere((p) => p.id == id));
  Future<List<AlertItem>> loadAlerts() => _guard(() => simulateEmpty ? <AlertItem>[] : List<AlertItem>.of(alerts));

  // ---- alerts ----
  int get unreadCount => alerts.where((a) => a.unread).length;

  String addAlert({required String title, required String text, required String code, required String target}) {
    final id = 'a${_id++}';
    alerts.insert(0, AlertItem(id: id, title: title, text: text, code: code, target: target, unread: true));
    notifyListeners();
    return id;
  }

  void markRead(String id) {
    for (final a in alerts) {
      if (a.id == id) a.unread = false;
    }
    notifyListeners();
  }

  // ---- registration (T2) ----
  void startDraft(Event e) => draft = Draft(e);

  Student? findStudent(String roll) {
    final r = roll.trim().toUpperCase();
    for (final s in students) {
      if (s.roll.toUpperCase() == r) return s;
    }
    return null;
  }

  Pass registerFromDraft() {
    final d = draft!;
    final free = d.event.free;
    final p = Pass(
      id: 'p${_id++}', title: d.event.title, societyCode: d.event.societyCode, art: d.event.art,
      date: d.event.date, time: d.event.time, venue: d.event.venue,
      team: d.team.isEmpty ? user.name : d.team,
      category: d.category!.label, amount: d.total, status: free ? 'confirmed' : 'pending',
    );
    passes.insert(0, p);
    d.pass = p;
    passVersion++;
    if (free) {
      addAlert(title: 'Registration confirmed', text: 'You are in ${d.event.fullTitle}', code: d.event.societyCode, target: 'passes');
    } else {
      notifyListeners();
    }
    return p;
  }

  void submitProof(Pass p) {
    p.status = 'verifying';
    passVersion++;
    addAlert(title: 'Payment proof submitted', text: '${p.title}: we will verify it within 2 hours', code: p.societyCode, target: 'passes');
  }

  Pass joinWaitlist(Event e) {
    for (final p in passes) {
      if (p.status == 'waitlist' && p.title == e.title) return p;
    }
    final p = Pass(
      id: 'p${_id++}', title: e.title, societyCode: e.societyCode, art: e.art, date: e.date,
      time: e.time, venue: e.venue, team: user.name, category: 'Solo', amount: 0,
      status: 'waitlist', waitlistPos: e.waitlist + 1,
    );
    passes.insert(0, p);
    passVersion++;
    addAlert(title: 'You are on the waitlist', text: '${e.fullTitle}: position #${p.waitlistPos}', code: e.societyCode, target: 'passes');
    return p;
  }

  void leaveWaitlist(Pass p) {
    passes.remove(p);
    passVersion++;
    notifyListeners();
  }

  // ---- venue request (T1) ----
  String requestSlot(Venue v, Slot s, String society, String eventName) {
    s.status = 'pending';
    s.by = society;
    final code = society.trim().isEmpty ? 'VR' : society.trim().substring(0, society.trim().length < 3 ? society.trim().length : 3).toUpperCase();
    return addAlert(title: 'Venue request sent', text: '$eventName: ${v.name}, ${s.time}. Approval usually takes 1 day', code: code, target: 'venues');
  }

  void undoRequest(Slot s, String alertId) {
    s.status = 'free';
    s.by = '';
    alerts.removeWhere((a) => a.id == alertId);
    notifyListeners();
  }
}
