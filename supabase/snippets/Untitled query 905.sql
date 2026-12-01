-- Connect the published Side Rice item to its reviewed Cilantro Lime Rice
-- allergen facts. Apply this script to the same local Supabase database that
-- contains the published Costa Vida catalog, or use the matching SQL editor.
begin;

do $$
begin
  if not exists (
    select 1 from public.menu_items
    where id = 'cv-side-rice'
      and chain_id = 'costa-vida-sample'
      and review_status = 'reviewed'
      and record_status = 'published'
  ) then
    raise exception 'Published Costa Vida Side Rice menu item cv-side-rice was not found';
  end if;

  if not exists (
    select 1 from public.menu_facts
    where id = 'cv-review-fact-component-rice-dairy'
      and component_id = 'cv-component-cilantro-lime-rice'
      and claim_status = 'contains'
      and review_status = 'reviewed'
      and record_status = 'published'
  ) then
    raise exception 'Published Dairy contains fact for Cilantro Lime Rice was not found';
  end if;
end $$;

insert into public.menu_item_components (
  menu_item_id, component_id, chain_id, customization_group, selection_mode, record_status
)
values (
  'cv-side-rice', 'cv-component-cilantro-lime-rice', 'costa-vida-sample',
  'side_or_base', 'included', 'published'
)
on conflict (menu_item_id, component_id, customization_group)
do update set selection_mode = 'included', record_status = 'published';

commit;
