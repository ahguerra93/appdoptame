create or replace view public.available_pets with (security_invoker = true) as
select pet.* from public.pets pet
where pet.listing_status = 'listed'
  and app_private.shelter_is_approved(pet.shelter_id)
  and not app_private.pet_is_reserved(pet.id);
