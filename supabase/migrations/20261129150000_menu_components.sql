-- Normalize selectable menu components so component-specific allergen facts
-- are never mistaken for facts about every item at the restaurant.
create table public.menu_components (
  id text primary key,
  chain_id text not null references public.restaurant_chains(id) on delete cascade,
  name text not null check (length(trim(name)) > 0),
  record_status text not null default 'draft'
    check (record_status in ('draft', 'reviewed', 'published', 'needs_review')),
  unique (id, chain_id)
);

create table public.menu_item_components (
  menu_item_id text not null,
  component_id text not null,
  chain_id text not null,
  customization_group text not null check (length(trim(customization_group)) > 0),
  selection_mode text not null default 'choice'
    check (selection_mode in ('choice', 'optional', 'included', 'required')),
  record_status text not null default 'draft'
    check (record_status in ('draft', 'reviewed', 'published', 'needs_review')),
  primary key (menu_item_id, component_id, customization_group),
  foreign key (menu_item_id, chain_id)
    references public.menu_items(id, chain_id) on delete cascade,
  foreign key (component_id, chain_id)
    references public.menu_components(id, chain_id) on delete cascade
);

alter table public.menu_facts add column component_id text;
alter table public.menu_facts add constraint menu_facts_component_chain_fk
  foreign key (component_id, chain_id)
  references public.menu_components(id, chain_id) on delete cascade;
create index menu_facts_chain_component_idx on public.menu_facts(chain_id, component_id);

alter table public.menu_components enable row level security;
alter table public.menu_item_components enable row level security;
grant select on public.menu_components, public.menu_item_components to anon, authenticated;

create policy "public read published menu components"
  on public.menu_components for select to anon, authenticated
  using (menu_components.record_status = 'published' and exists (
    select 1 from public.restaurant_chains c
    where c.id = menu_components.chain_id and c.record_status = 'published'
  ));

create policy "public read published item components"
  on public.menu_item_components for select to anon, authenticated
  using (menu_item_components.record_status = 'published' and exists (
    select 1 from public.menu_items m
    join public.menu_components c
      on c.id = menu_item_components.component_id
      and c.chain_id = menu_item_components.chain_id
    join public.restaurant_chains r on r.id = menu_item_components.chain_id
    where m.id = menu_item_components.menu_item_id and m.chain_id = menu_item_components.chain_id
      and m.record_status = 'published'
      and c.record_status = 'published' and r.record_status = 'published'
  ));
