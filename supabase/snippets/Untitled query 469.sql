-- Costa Vida catalog publication without a human-review gate
-- Edit history: 2026-11-30 16:21 America/Denver - publish sourced data as
-- unreviewed and keep the original test fixtures unpublished.
-- Edit history: 2026-11-29 14:41 America/Denver — publish reviewed Costa Vida
-- drafts while leaving the original Burrito and Chips test fixtures unpublished.
-- Apply to the local Supabase database after the unreviewed-publication migration.

begin;

do $$
begin
  if not exists (
    select 1 from public.restaurant_chains where id = 'costa-vida-sample'
  ) then
    raise exception 'Costa Vida chain costa-vida-sample is missing';
  end if;

  if not exists (
    select 1 from public.menu_items
    where id = 'costa-vida-burrito-example'
      and chain_id = 'costa-vida-sample'
      and record_status = 'draft'
  ) or not exists (
    select 1 from public.menu_items
    where id = 'costa-vida-tortilla-chips-example'
      and chain_id = 'costa-vida-sample'
      and record_status = 'draft'
  ) then
    raise exception 'Expected original Burrito and Chips draft fixtures were not found';
  end if;
end $$;

update public.restaurant_chains
set record_status = 'published', updated_at = now()
where id = 'costa-vida-sample';

update public.restaurant_locations
set record_status = 'published', updated_at = now()
where chain_id = 'costa-vida-sample';

update public.catalog_sources
set record_status = 'published', updated_at = now()
where chain_id = 'costa-vida-sample';

update public.menu_components
set record_status = 'published'
where chain_id = 'costa-vida-sample'
  and record_status = 'draft';

update public.menu_items
set review_status = 'unreviewed', record_status = 'published', updated_at = now()
where chain_id = 'costa-vida-sample'
  and id not in ('costa-vida-burrito-example', 'costa-vida-tortilla-chips-example')
  and review_status = 'draft'
  and record_status = 'draft';

update public.menu_item_locations ml
set record_status = 'published'
from public.menu_items mi
where mi.id = ml.menu_item_id
  and mi.chain_id = 'costa-vida-sample'
  and mi.id not in ('costa-vida-burrito-example', 'costa-vida-tortilla-chips-example')
  and mi.record_status = 'published'
  and ml.record_status = 'draft';

update public.menu_item_components mic
set record_status = 'published'
where mic.chain_id = 'costa-vida-sample'
  and mic.menu_item_id not in ('costa-vida-burrito-example', 'costa-vida-tortilla-chips-example')
  and exists (
    select 1 from public.menu_items mi
    where mi.id = mic.menu_item_id
      and mi.chain_id = 'costa-vida-sample'
      and mi.record_status = 'published'
  )
  and mic.record_status = 'draft';

update public.catalog_evidence e
set record_status = 'published'
where e.record_status = 'draft'
  and e.id not in (
    'costa-vida-evidence-burrito-menu',
    'costa-vida-evidence-chips-menu',
    'costa-vida-evidence-burrito-allergen-guide',
    'costa-vida-evidence-chips-allergen-guide'
  )
  and exists (
    select 1 from public.catalog_sources s
    where s.id = e.source_id
      and s.chain_id = 'costa-vida-sample'
      and s.record_status = 'published'
  )
  and not exists (
    select 1
    from public.menu_fact_evidence mfe
    join public.menu_facts f on f.id = mfe.fact_id
    where mfe.evidence_id = e.id
      and f.chain_id = 'costa-vida-sample'
      and f.review_status = 'needs_review'
  );

update public.menu_facts
set review_status = 'unreviewed', record_status = 'published', updated_at = now()
where chain_id = 'costa-vida-sample'
  and review_status = 'draft'
  and record_status = 'draft'
  and (menu_item_id is null or menu_item_id not in (
    'costa-vida-burrito-example', 'costa-vida-tortilla-chips-example'
  ));

-- Guard the two explicit exclusions and the pre-existing needs-review fact.
do $$
begin
  if exists (
    select 1 from public.menu_items
    where id in ('costa-vida-burrito-example', 'costa-vida-tortilla-chips-example')
      and record_status = 'published'
  ) then
    raise exception 'A sample menu item was published unexpectedly';
  end if;

  if exists (
    select 1 from public.menu_facts
    where chain_id = 'costa-vida-sample'
      and review_status = 'needs_review'
      and record_status = 'published'
  ) then
    raise exception 'A needs-review fact was published unexpectedly';
  end if;
end $$;

commit;
