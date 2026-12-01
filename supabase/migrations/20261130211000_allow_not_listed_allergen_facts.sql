-- A complete ingredient list can support a narrowly worded observation that
-- an allergen is not listed. This is not an allergen-absence or safety claim.
alter table public.menu_facts
  drop constraint if exists menu_facts_claim_status_check;

alter table public.menu_facts
  add constraint menu_facts_claim_status_check
  check (claim_status in (
    'contains', 'stated', 'unknown', 'unclear', 'conflicting', 'not_listed'
  ));

alter table public.menu_facts
  add constraint menu_facts_not_listed_requires_complete_list_basis
  check (
    claim_status <> 'not_listed'
    or (
      fact_type = 'allergen'
      and ingredient_evidence_type = 'ingredient_list'
      and component_id is null
    )
  );

comment on column public.menu_facts.claim_status is
  'not_listed is allowed only for an allergen observation supported by a complete ingredient list for the exact menu item; it does not mean allergen-free or establish cross-contact safety.';
