import { createHandler } from './handler.mjs';

const publishableKeys = Deno.env.get('SUPABASE_PUBLISHABLE_KEYS');
const key = publishableKeys
  ? JSON.parse(publishableKeys).default ?? Deno.env.get('SUPABASE_ANON_KEY')
  : Deno.env.get('SUPABASE_ANON_KEY');

Deno.serve(createHandler({ url: Deno.env.get('SUPABASE_URL'), key }));
