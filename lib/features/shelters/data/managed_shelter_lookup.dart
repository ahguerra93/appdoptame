import 'package:supabase_flutter/supabase_flutter.dart';

Future<Map<String, dynamic>?> findManagedShelter(
  SupabaseClient client,
  String representativeId, {
  bool includeIdentity = false,
}) => client
    .from('shelters')
    .select(includeIdentity ? 'id,name,identity_verified' : 'id,name')
    .eq('representative_id', representativeId)
    .eq('can_operate', true)
    .order('created_at', ascending: true)
    .order('id', ascending: true)
    .limit(1)
    .maybeSingle();
