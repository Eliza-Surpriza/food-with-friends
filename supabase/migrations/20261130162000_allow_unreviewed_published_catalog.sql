-- Allow the first version to publish source-backed catalog records without
-- requiring a person to mark them reviewed. Search still reads published
-- records only and labels unreviewed menu data with a user-facing warning.

do $$
declare
  constraint_row record;
begin
  -- Remove the checks that required every published menu item/fact to have
  -- review_status = 'reviewed'. Keep all other status constraints intact.
  for constraint_row in
    select conrelid::regclass as table_name, conname
    from pg_constraint
    where contype = 'c'
      and conrelid in ('public.menu_items'::regclass, 'public.menu_facts'::regclass)
      and pg_get_constraintdef(oid) ilike '%record_status%'
      and pg_get_constraintdef(oid) ilike '%review_status%'
      and pg_get_constraintdef(oid) ilike '%published%'
      and pg_get_constraintdef(oid) ilike '%reviewed%'
  loop
    execute format('alter table %s drop constraint %I', constraint_row.table_name, constraint_row.conname);
  end loop;

  -- Retain review provenance while allowing an explicit unreviewed state.
  for constraint_row in
    select conrelid::regclass as table_name, conname
    from pg_constraint
    where contype = 'c'
      and conrelid in ('public.menu_items'::regclass, 'public.menu_facts'::regclass)
      and pg_get_constraintdef(oid) ilike '%review_status%'
      and pg_get_constraintdef(oid) not ilike '%record_status%'
  loop
    execute format('alter table %s drop constraint %I', constraint_row.table_name, constraint_row.conname);
  end loop;
end $$;

alter table public.menu_items
  add constraint menu_items_review_status_check
  check (review_status in ('draft', 'unreviewed', 'reviewed', 'needs_review'));

alter table public.menu_facts
  add constraint menu_facts_review_status_check
  check (review_status in ('draft', 'unreviewed', 'reviewed', 'needs_review'));
