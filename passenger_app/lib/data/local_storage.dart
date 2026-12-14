import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/passenger_model.dart';
import '../models/ticket_model.dart';
import '../models/history_model.dart';

class LocalStorage {
  static const _travelHistoryKey = 'travel_history';
  static const _profileKey = 'passenger_profile';
  static const _ticketKey = 'ticket_data';
  static const _journeyEndedKey = 'journey_ended'; // ✅ New

  // Save Passenger Profile
  static Future<void> savePassenger(Passenger passenger) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(passenger.toMap()));
  }

  // Get Passenger Profile
  static Future<Passenger?> getPassenger() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_profileKey);
    if (data == null) return null;
    return Passenger.fromMap(jsonDecode(data));
  }

  // Save Ticket
  static Future<void> saveTicket(Ticket ticket) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_ticketKey, jsonEncode(ticket.toMap()));
    await prefs.setBool(
      _journeyEndedKey,
      false,
    ); // ✅ Clear flag when new ticket saved
  }

  // Get Ticket
  static Future<Ticket?> getTicket() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_ticketKey);
    if (data == null) return null;
    return Ticket.fromMap(jsonDecode(data));
  }

  // Remove only the ticket (not the profile)
  static Future<void> clearTicket() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_ticketKey);
  }

  // Remove only the passenger (not the ticket)
  static Future<void> clearPassenger() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_profileKey);
  }

  // Optional: Clear all stored data
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // ✅ New: Mark journey as ended
  static Future<void> markJourneyEnded() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_journeyEndedKey, true);
  }

  // ✅ New: Check if journey is ended
  static Future<bool> isJourneyEnded() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_journeyEndedKey) ?? false;
  }

  // ✅ New: Clear the flag (used when scanning new ticket)
  static Future<void> clearJourneyFlag() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_journeyEndedKey);
  }

  static Future<void> saveTravelHistory(
    List<TravelHistoryEntry> history,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = history.map((e) => e.toMap()).toList();
    await prefs.setString(_travelHistoryKey, jsonEncode(encoded));
  }

  // Retrieve travel history list
  static Future<List<TravelHistoryEntry>> getTravelHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_travelHistoryKey);
    if (data == null) return [];
    final List<dynamic> list = jsonDecode(data);
    return list.map((e) => TravelHistoryEntry.fromMap(e)).toList();
  }

  // Append a single new travel history entry
  static Future<void> addTravelHistoryEntry(TravelHistoryEntry entry) async {
    final history = await getTravelHistory();
    history.insert(0, entry); // latest first
    await saveTravelHistory(history);
  }

  static Future<void> deleteTravelHistoryEntry(int index) async {
    final history = await getTravelHistory();
    if (index >= 0 && index < history.length) {
      history.removeAt(index);
      await saveTravelHistory(history);
    }
  }
}
