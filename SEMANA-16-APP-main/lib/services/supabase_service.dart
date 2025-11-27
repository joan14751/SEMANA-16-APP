import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final SupabaseClient client = Supabase.instance.client;

  // ---------------------------
  // PROFILES
  // ---------------------------
  Future<Map<String, dynamic>?> getProfile(String id) async {
    final data = await client
        .from('profiles')
        .select()
        .eq('id', id)
        .maybeSingle();

    return data;
  }

  Future<void> createOrUpdateProfile(Map<String, dynamic> data) async {
    await client.from('profiles').upsert(data);
  }

  // ---------------------------
  // BUILDINGS
  // ---------------------------
  Future<List<dynamic>> getBuildings() async {
    final data = await client
        .from('buildings')
        .select()
        .order('name');

    return data;
  }

  // ---------------------------
  // GARAGES
  // ---------------------------
  Future<List<dynamic>> getGaragesByBuilding(String buildingId) async {
    final data = await client
        .from('garages')
        .select()
        .eq('building_id', buildingId);

    return data;
  }

  Future<Map<String, dynamic>?> getGarage(String id) async {
    final data = await client
        .from('garages')
        .select()
        .eq('id', id)
        .maybeSingle();

    return data;
  }

  // ---------------------------
  // RESERVATIONS
  // ---------------------------
  Future<void> createReservation(Map<String, dynamic> r) async {
    await client.from('reservations').insert(r);
  }

  Future<List<dynamic>> getReservationsForProfile(String profileId) async {
    final data = await client
        .from('reservations')
        .select('*, garages(*)')
        .eq('profile_id', profileId)
        .order('start_at', ascending: false);

    return data;
  }

  Future<void> updateReservation(String id, Map<String, dynamic> changes) async {
    await client
        .from('reservations')
        .update(changes)
        .eq('id', id);
  }

  Future<void> cancelReservation(String id) async {
    await updateReservation(id, {
      'status': 'cancelled',
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  // ---------------------------
  // REPORTS
  // ---------------------------
  Future<void> createReport(Map<String, dynamic> r) async {
    await client.from('reports').insert(r);
  }

  Future<List<dynamic>> getReports() async {
    final data = await client
        .from('reports')
        .select('*, garages(*), profiles(display_name)')
        .order('created_at', ascending: true);

    return data;
  }

  // ---------------------------
  // NOTIFICATIONS
  // ---------------------------
  Future<void> createNotification(Map<String, dynamic> n) async {
    await client.from('notifications').insert(n);
  }
}
