-- Restaurant-level categorization and evidence-backed environment notes.
-- Notes are stored as reviewed, sourced menu_facts (fact_type = preparation)
-- and remain separate from item-specific allergen claims.

alter table public.restaurant_chains
  add column cuisine_types text[] not null default '{}'::text[]
  check (
    array_position(cuisine_types, null) is null
    and cardinality(cuisine_types) <= 8
  );

comment on column public.restaurant_chains.cuisine_types is
  'Maintainer-reviewed cuisine/style tags (for example mexican, sushi, pizza); not used as allergy evidence.';

comment on table public.menu_facts is
  'Reviewed, source-backed item, location, or restaurant facts. Restaurant environment/allergy notes use fact_type=preparation with menu_item_id null and linked published evidence.';
