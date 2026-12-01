-- Allergy-focused menu options for Utah County catalog chains.
-- Apply after the starter catalog and menu-components migration.
-- Sources checked 2026-11-30. Availability and exact preparation can vary by store.

begin;

do $$
begin
  if not exists (select 1 from public.restaurant_chains where id = 'via-313') then
    raise exception 'VIA 313 starter catalog entry is missing';
  end if;
  if not exists (select 1 from public.restaurant_chains where id = 'dominos') then
    raise exception 'Domino''s starter catalog entry is missing';
  end if;
  if not exists (select 1 from public.menu_items where id = 'ut-cfa-chicken-sandwich') then
    raise exception 'Chick-fil-A starter menu item is missing';
  end if;
  if not exists (select 1 from public.menu_items where id = 'ut-mod-pizza-create-your-own') then
    raise exception 'MOD Pizza starter menu item is missing';
  end if;
  if not exists (select 1 from public.catalog_sources where id = 'via-313-starter-menu-source') then
    raise exception 'VIA 313 official menu source is missing';
  end if;
end $$;

-- VIA 313 lists these options on its menu. Reuse the existing official menu URL.
update public.catalog_sources
set last_checked_on = date '2026-11-30', source_status = 'available',
    record_status = 'published', updated_at = now()
where id = 'via-313-starter-menu-source';

insert into public.catalog_sources (
  id, chain_id, url, source_type, publisher, title, last_checked_on,
  source_status, record_status, notes
) values (
  'dominos-gluten-free-source', 'dominos',
  'https://www.dominos.com/en/about-pizza/pizza-crusts/gluten-free/',
  'official_restaurant_page', 'Domino''s', 'Gluten Free Crust', date '2026-11-30',
  'available', 'published',
  'Official description of the Gluten Free Crust and Domino''s preparation warning. Confirm store availability and topping details.'
), (
  'chick-fil-a-gluten-free-options-source', 'chick-fil-a',
  'https://www.chick-fil-a.com/customer-support/our-food/our-menu/does-chick-fil-a-have-any-menu-items-that-are-gluten-free',
  'official_restaurant_page', 'Chick-fil-A', 'Gluten-Free Menu Options', date '2026-11-30',
  'available', 'published',
  'Official gluten-free guidance, including packaged bun handling and shared preparation areas.'
), (
  'mod-pizza-dietary-options-source', 'mod-pizza',
  'https://modpizzahelp.freshdesk.com/support/solutions/folders/44000123443',
  'official_restaurant_page', 'MOD Pizza', 'Dietary FAQs', date '2026-11-30',
  'available', 'published',
  'Official dietary FAQs identify dairy-free dough and plant-based cheese and describe the single serving line and gluten warning.'
), (
  'qdoba-dietary-options-source', 'qdoba',
  'https://www.qdoba.com/dietary-preferences',
  'official_restaurant_page', 'QDOBA', 'Dietary Preferences', date '2026-11-30',
  'available', 'published',
  'Official dietary page identifies vegan and gluten-friendly menu options and discloses cross-contact uncertainty.'
)
on conflict (id) do update set
  url = excluded.url, last_checked_on = excluded.last_checked_on,
  source_status = excluded.source_status, record_status = 'published',
  notes = excluded.notes, updated_at = now();

insert into public.menu_items (
  id, chain_id, name, description, category, serving_role, serving_role_basis,
  price, ingredient_disclosure, availability_note, review_status, record_status
) values
  (
    'diet-via313-the-marinara', 'via-313', 'The Marinara',
    'VIA 313 labels The Marinara vegan (V+). Its menu description lists no cheese, marinara, fresh garlic, and oregano. A gluten-free (vegan) crust is available as an option for Detroit-style pizzas.',
    'Detroit-Style Pizza', 'full_meal',
    'Listed by VIA 313 as a Detroit-style pizza.', null, 'description_only',
    'Confirm the crust option and preparation at the selected Utah County location. Menu information does not establish cross-contact controls.',
    'unreviewed', 'published'
  ),
  (
    'diet-dominos-gluten-free-crust-pizza', 'dominos', 'Gluten Free Crust Pizza',
    'A small pizza made with Domino''s Gluten Free Crust; toppings and sauces are selected separately and can change the allergen information.',
    'Pizza', 'full_meal',
    'Domino''s describes building a pizza with its Gluten Free Crust.', null, 'description_only',
    'Domino''s says this pizza is prepared in a common kitchen with risk of gluten exposure and does not recommend it for people with celiac disease. Confirm toppings, availability, and preparation with the local store.',
    'unreviewed', 'published'
  ),
  (
    'diet-qdoba-fajita-vegan-bowl', 'qdoba', 'Fajita Vegan Bowl',
    'QDOBA lists this as a vegan bowl option. Check the linked dietary information and confirm the current build and preparation with the selected location.',
    'Bowls', 'full_meal', 'Identified by QDOBA as a bowl entrée.', null, 'description_only',
    'QDOBA states it cannot ensure cross-contact will never occur. Confirm current local availability and preparation.',
    'unreviewed', 'published'
  )
on conflict (id) do update set
  name = excluded.name, description = excluded.description, category = excluded.category,
  serving_role = excluded.serving_role, serving_role_basis = excluded.serving_role_basis,
  ingredient_disclosure = excluded.ingredient_disclosure,
  availability_note = excluded.availability_note,
  review_status = 'unreviewed', record_status = 'published', updated_at = now();

insert into public.menu_item_locations (menu_item_id, location_id, availability_status, record_status)
select i.id, l.id, 'unknown', 'published'
from public.menu_items i
join public.restaurant_locations l on l.chain_id = i.chain_id and l.record_status = 'published'
where i.id in ('diet-via313-the-marinara', 'diet-dominos-gluten-free-crust-pizza', 'diet-qdoba-fajita-vegan-bowl')
on conflict (menu_item_id, location_id) do update set
  availability_status = 'unknown', record_status = 'published';

-- Crust and dairy-free-cheese choices VIA 313 says are available on all
-- Detroit-style pizzas. These are options, not guarantees about preparation.
insert into public.menu_components (id, chain_id, name, record_status) values
  ('via313-component-gluten-free-vegan-crust', 'via-313', 'Gluten Free (Vegan) Crust', 'published'),
  ('via313-component-dairy-free-cheese', 'via-313', 'Dairy Free Cheese', 'published'),
  ('dominos-component-gluten-free-crust', 'dominos', 'Gluten Free Crust', 'published'),
  ('cfa-component-gluten-free-bun', 'chick-fil-a', 'Gluten-Free Bun (sealed; customer assembly)', 'published'),
  ('mod-component-gluten-friendly-crust', 'mod-pizza', 'Gluten-Friendly Crust', 'published'),
  ('mod-component-plant-based-cheese', 'mod-pizza', 'Plant-Based Cheese', 'published')
on conflict (id) do update set name = excluded.name, record_status = 'published';

insert into public.menu_item_components (
  menu_item_id, component_id, chain_id, customization_group, selection_mode, record_status
) values
  ('diet-via313-the-marinara', 'via313-component-gluten-free-vegan-crust', 'via-313', 'Crust option', 'optional', 'published'),
  ('diet-via313-the-marinara', 'via313-component-dairy-free-cheese', 'via-313', 'Cheese option', 'optional', 'published'),
  ('diet-dominos-gluten-free-crust-pizza', 'dominos-component-gluten-free-crust', 'dominos', 'Crust', 'included', 'published'),
  ('ut-cfa-chicken-sandwich', 'cfa-component-gluten-free-bun', 'chick-fil-a', 'Bun option', 'optional', 'published'),
  ('ut-mod-pizza-create-your-own', 'mod-component-gluten-friendly-crust', 'mod-pizza', 'Crust option', 'optional', 'published'),
  ('ut-mod-pizza-create-your-own', 'mod-component-plant-based-cheese', 'mod-pizza', 'Cheese option', 'optional', 'published')
on conflict (menu_item_id, component_id, customization_group) do update set
  selection_mode = excluded.selection_mode, record_status = 'published';

insert into public.catalog_evidence (
  id, source_id, excerpt, source_location, excerpt_unavailable, record_status
) values
  ('via313-evidence-special-diet-menu', 'via-313-starter-menu-source',
   'The Marinara (V+ vegan): No Cheese, Marinara, Fresh Garlic, Oregano. Gluten Free (Vegan) Crust + Dairy Free Cheese available on all Detroit Style pizzas.',
   'Menu > Detroit-Style > The Marinara and crust/cheese options', false, 'published'),
  ('dominos-evidence-gluten-free-crust', 'dominos-gluten-free-source',
   'Domino''s describes its crust as made without wheat, barley, or rye and says it is dairy free. The page warns of common-kitchen gluten exposure and says it is not recommended for customers with celiac disease.',
   'Gluten Free Crust > ingredients and preparation warning', false, 'published'),
  ('cfa-evidence-gluten-free-bun', 'chick-fil-a-gluten-free-options-source',
   'The gluten-free bun is individually packaged. Chick-fil-A says it is no longer considered gluten-free once opened in its kitchen and encourages guests to assemble the sandwich themselves.',
   'Sealed, certified gluten-free options > bun handling', false, 'published'),
  ('mod-evidence-dietary-options', 'mod-pizza-dietary-options-source',
   'MOD says its regular and gluten-friendly dough and plant-based cheese are dairy-free. It prepares food on one serving line and does not recommend its crusts for people with gluten sensitivity.',
   'Dietary FAQs > vegan and gluten-friendly options', false, 'published'),
  ('qdoba-evidence-dietary-options', 'qdoba-dietary-options-source',
   'QDOBA lists the Fajita Vegan Bowl and describes vegan choices. It says gluten-friendly products contain no gluten but cross-contact cannot be ruled out.',
   'Dietary Preferences > Vegan & Vegetarian and Gluten-Friendly', false, 'published')
on conflict (id) do update set
  source_id = excluded.source_id, excerpt = excluded.excerpt,
  source_location = excluded.source_location, excerpt_unavailable = false,
  record_status = 'published';

insert into public.menu_facts (
  id, chain_id, menu_item_id, component_id, fact_type, subject, statement,
  claim_status, ingredient_evidence_type, attribution, review_status,
  record_status, uncertainty_notes
) values
  (
    'diet-via313-marinara-vegan-fact', 'via-313', 'diet-via313-the-marinara', null,
    'customization', 'Vegan menu label and listed toppings',
    'VIA 313 marks The Marinara as vegan (V+) and describes it as no cheese, marinara, fresh garlic, and oregano.',
    'stated', 'menu_description', 'restaurant', 'unreviewed', 'published',
    'This is the restaurant''s menu description; it does not establish cross-contact controls or guarantee suitability for an allergy.'
  ),
  (
    'diet-via313-gluten-free-crust-fact', 'via-313', 'diet-via313-the-marinara', 'via313-component-gluten-free-vegan-crust',
    'customization', 'Gluten Free (Vegan) Crust',
    'VIA 313 lists a gluten-free (vegan) crust option for all Detroit-style pizzas, including The Marinara.',
    'stated', 'menu_description', 'restaurant', 'unreviewed', 'published',
    'VIA 313''s menu wording is gluten-free. The cited menu does not establish cross-contact controls for this option; confirm preparation with the restaurant.'
  ),
  (
    'diet-via313-dairy-free-cheese-fact', 'via-313', 'diet-via313-the-marinara', 'via313-component-dairy-free-cheese',
    'customization', 'Dairy Free Cheese',
    'VIA 313 lists dairy-free cheese as an available option on all Detroit-style pizzas.',
    'stated', 'menu_description', 'restaurant', 'unreviewed', 'published',
    'The source describes the option as dairy-free but does not provide its ingredients or cross-contact controls.'
  ),
  (
    'diet-dominos-gluten-free-crust-fact', 'dominos', 'diet-dominos-gluten-free-crust-pizza', 'dominos-component-gluten-free-crust',
    'customization', 'Gluten Free Crust ingredients',
    'Domino''s says its Gluten Free Crust is made without wheat, barley, or rye and is dairy free. This statement applies to the crust only; topping and sauce choices have separate ingredient and allergen information.',
    'stated', 'other_source', 'restaurant', 'unreviewed', 'published',
    'The crust facts do not establish the allergen status of a completed pizza or its preparation environment.'
  ),
  (
    'diet-dominos-gluten-kitchen-warning', 'dominos', null, null,
    'preparation', 'Gluten-free crust preparation warning',
    'Domino''s says pizza made with its Gluten Free Crust is prepared in a common kitchen where gluten exposure is possible, and it does not recommend this pizza for customers with celiac disease. It advises customers with gluten sensitivities to use their judgment.',
    'stated', null, 'restaurant', 'unreviewed', 'published',
    'This is a restaurant-level preparation warning. It concerns the shared kitchen and should be shown prominently for gluten restrictions.'
  ),
  (
    'diet-cfa-gluten-bun-fact', 'chick-fil-a', 'ut-cfa-chicken-sandwich', 'cfa-component-gluten-free-bun',
    'customization', 'Packaged Gluten-Free Bun and handling',
    'Chick-fil-A says the gluten-free bun arrives individually packaged. It is no longer considered gluten-free after it is opened in the kitchen because of possible contact with gluten-containing ingredients; the restaurant encourages guests to assemble the sandwich themselves.',
    'stated', 'other_source', 'restaurant', 'unreviewed', 'published',
    'This is a bun-handling statement, not a claim that the assembled sandwich or restaurant preparation is free of gluten.'
  ),
  (
    'diet-mod-gluten-friendly-crust-fact', 'mod-pizza', 'ut-mod-pizza-create-your-own', 'mod-component-gluten-friendly-crust',
    'customization', 'Gluten-Friendly Crust and preparation',
    'MOD offers a gluten-friendly crust, but says food is prepared on one serving line, it cannot guarantee menu items are free of gluten or allergens, and none of its crust options are recommended for people with gluten sensitivity.',
    'stated', 'other_source', 'restaurant', 'unreviewed', 'published',
    'Preserve MOD''s term gluten-friendly; do not call this crust gluten-free or recommend it for gluten sensitivity.'
  ),
  (
    'diet-mod-plant-based-cheese-fact', 'mod-pizza', 'ut-mod-pizza-create-your-own', 'mod-component-plant-based-cheese',
    'customization', 'Plant-Based Cheese',
    'MOD says its plant-based cheese is dairy-free. The source does not establish cross-contact controls for this component.',
    'stated', 'other_source', 'restaurant', 'unreviewed', 'published',
    'Dairy-free ingredient wording does not guarantee allergy safety; confirm ingredients and preparation with the restaurant.'
  ),
  (
    'diet-mod-gluten-kitchen-warning', 'mod-pizza', null, null,
    'preparation', 'Gluten-friendly crust and shared preparation line',
    'MOD says it prepares food on one serving line, cannot guarantee menu items are free of gluten or allergens, and does not recommend any of its crusts for people with gluten sensitivity.',
    'stated', null, 'restaurant', 'unreviewed', 'published',
    'Restaurant-level warning: MOD uses the term gluten-friendly, not gluten-free, and does not recommend its crusts for gluten sensitivity.'
  ),
  (
    'diet-qdoba-fajita-vegan-fact', 'qdoba', 'diet-qdoba-fajita-vegan-bowl', null,
    'customization', 'Vegan menu identification',
    'QDOBA identifies the Fajita Vegan Bowl as a vegan menu option. Vegan labeling does not establish that it is free of any specific allergen.',
    'stated', 'other_source', 'restaurant', 'unreviewed', 'published',
    'The item remains unknown for allergens unless the catalog has a separate source-backed allergen fact.'
  ),
  (
    'diet-qdoba-cross-contact-warning', 'qdoba', null, null,
    'preparation', 'Gluten cross-contact statement',
    'QDOBA says its gluten-friendly products contain no gluten but that it cannot ensure cross-contact will never occur.',
    'stated', null, 'restaurant', 'unreviewed', 'published',
    'Restaurant-level warning: gluten-friendly labeling does not establish cross-contact safety.'
  )
on conflict (id) do update set
  menu_item_id = excluded.menu_item_id, component_id = excluded.component_id,
  fact_type = excluded.fact_type, subject = excluded.subject,
  statement = excluded.statement, claim_status = excluded.claim_status,
  ingredient_evidence_type = excluded.ingredient_evidence_type,
  attribution = excluded.attribution, review_status = 'unreviewed',
  record_status = 'published', uncertainty_notes = excluded.uncertainty_notes,
  updated_at = now();

insert into public.menu_fact_evidence (fact_id, evidence_id) values
  ('diet-via313-marinara-vegan-fact', 'via313-evidence-special-diet-menu'),
  ('diet-via313-gluten-free-crust-fact', 'via313-evidence-special-diet-menu'),
  ('diet-via313-dairy-free-cheese-fact', 'via313-evidence-special-diet-menu'),
  ('diet-dominos-gluten-free-crust-fact', 'dominos-evidence-gluten-free-crust'),
  ('diet-dominos-gluten-kitchen-warning', 'dominos-evidence-gluten-free-crust'),
  ('diet-cfa-gluten-bun-fact', 'cfa-evidence-gluten-free-bun'),
  ('diet-mod-gluten-friendly-crust-fact', 'mod-evidence-dietary-options'),
  ('diet-mod-plant-based-cheese-fact', 'mod-evidence-dietary-options'),
  ('diet-mod-gluten-kitchen-warning', 'mod-evidence-dietary-options'),
  ('diet-qdoba-fajita-vegan-fact', 'qdoba-evidence-dietary-options'),
  ('diet-qdoba-cross-contact-warning', 'qdoba-evidence-dietary-options')
on conflict (fact_id, evidence_id) do nothing;

commit;
