import 'package:supabase_flutter/supabase_flutter.dart';

Future<Map<String, dynamic>?> findApprovedShelter(
  SupabaseClient client,
  String representativeId,
) => client
    .from('shelters')
    .select('id,name')
    .eq('representative_id', representativeId)
    .eq('status', 'approved')
    .order('created_at', ascending: true)
    .order('id', ascending: true)
    .limit(1)
    .maybeSingle();
