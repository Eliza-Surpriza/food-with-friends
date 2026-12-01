-- Utah County restaurant starter catalog (30 chains including existing Costa Vida).
-- This imports one representative menu entry per new chain, not the complete menus.
-- Records are published as unreviewed per this project's v1 behavior. Unknown means
-- the checked catalog sources do not establish an item-specific allergen answer.
-- No prices are added because a location-specific price source was not captured.
-- Apply migrations through 20261130211000 before running this file.

begin;

create temporary table seed_restaurant_items (
  chain_id text primary key,
  name text not null,
  cuisine_types text[] not null,
  city text not null,
  menu_url text not null,
  allergen_url text,
  location_url text,
  menu_item_id text not null,
  menu_item_name text not null,
  description text,
  category text,
  serving_role text not null,
  serving_role_basis text not null,
  menu_section text not null,
  ingredient_disclosure text not null default 'unknown'
) on commit drop;

insert into seed_restaurant_items values
('chick-fil-a','Chick-fil-A',array['chicken','american'],'Orem','https://www.chick-fil-a.com/menu/entrees/chick-fil-a-chicken-sandwich','https://www.chick-fil-a.com/nutrition-allergens','https://www.chick-fil-a.com/locations/browse/ut','ut-cfa-chicken-sandwich','Chick-fil-A Chicken Sandwich','Boneless breast of chicken served on a toasted buttery bun with dill pickle chips.','Entrees','full_meal','The restaurant lists it under entrees.','Menu > Entrees > Chick-fil-A Chicken Sandwich','description_only'),
('via-313','VIA 313',array['pizza','italian'],'Lehi','https://www.via313.com/menu/',null,'https://locations.via313.com/locations/ut/lehi/','ut-via313-the-detroiter','The Detroiter','Smoked pepperoni under the cheese and natural casing pepperoni on top, as described on VIA 313''s menu.','Detroit-Style Pizza','full_meal','Listed as a Detroit-style pizza.','Menu > Detroit-Style > The Detroiter','description_only'),
('wendys','Wendy''s',array['burgers','american','fast_food'],'Provo','https://order.wendys.com/us/en/national/menu/hamburgers/daves-single','https://www.wendys.com/nutrition-allergens','https://locations.wendys.com/united-states/ut/provo','ut-wendys-daves-single','Dave''s Single','Wendy''s menu listing; check the linked menu for current build and local availability.','Hamburgers','full_meal','Listed as a hamburger.','Menu > Hamburgers > Dave''s Single','unknown'),
('dominos','Domino''s',array['pizza','italian'],'Provo','https://www.dominos.com/en/pages/content/menu/','https://www.dominos.com/en/pages/content/nutritional/allergen-info','https://www.dominos.com/en/pages/order/#!/locations/search/Provo,%20UT','ut-dominos-ultimate-pepperoni','Ultimate Pepperoni','Pizza with pepperoni and cheese; Domino''s lists exact ingredient and allergen information for this item online.','Pizza','full_meal','Pizza is an entree.','Menu > Specialty Pizzas > Ultimate Pepperoni','unknown'),
('mcdonalds','McDonald''s',array['burgers','american','fast_food'],'Orem','https://www.mcdonalds.com/us/en-us/full-menu.html','https://www.mcdonalds.com/us/en-us/mcdonalds-app/nutrition.html','https://www.mcdonalds.com/us/en-us/restaurant-locator.html','ut-mcd-big-mac','Big Mac','Two beef patties with Big Mac Sauce, lettuce, cheese, pickles, onions, and a sesame seed bun. The linked item page provides component ingredient disclosures.','Burgers','full_meal','Listed as a burger meal item.','Full Menu > Burgers > Big Mac','description_only'),
('cafe-rio','Cafe Rio Mexican Grill',array['mexican'],'Provo','https://www.caferio.com/our-food',null,'https://www.caferio.com/locations', 'ut-caferio-burrito','Burrito','Cafe Rio describes a customizable Burrito and lists Sweet Pork Barbacoa among its menu offerings.','Entrees','full_meal','Listed among Cafe Rio entrees.','Our Food > Menu > Entrees > Burrito','description_only'),
('in-n-out','In-N-Out Burger',array['burgers','american','fast_food'],'Orem','https://www.in-n-out.com/menu','https://www.in-n-out.com/menu/nutrition-info','https://www.in-n-out.com/locations','ut-innout-double-double','Double-Double','Two beef patties, two slices of American cheese, lettuce, tomato, spread, and a bun.','Burgers','full_meal','Listed as a burger.','Menu > Burgers > Double-Double','description_only'),
('five-guys','Five Guys',array['burgers','american','fast_food'],'Orem','https://www.fiveguys.com/menu/','https://www.fiveguys.com/nutritional-allergy-information/','https://restaurants.fiveguys.com/ut/orem','ut-fiveguys-hamburger','Hamburger','Five Guys lists a Hamburger with a customizable selection of toppings.','Burgers','full_meal','Listed as a burger.','Menu > Burgers > Hamburger','description_only'),
('red-robin','Red Robin',array['burgers','american'],'Orem','https://www.redrobin.com/menu','https://www.redrobin.com/allergen-menu','https://www.redrobin.com/locations/ut/orem','ut-redrobin-royal-robin','Royal Red Robin Burger','Red Robin menu item with a fried egg, hardwood-smoked bacon, American cheese, lettuce, tomato, and mayo.','Burgers','full_meal','Listed as a gourmet burger.','Menu > Burgers > Royal Red Robin Burger','description_only'),
('cafe-zupas','Cafe Zupas',array['soups','salads','sandwiches'],'Orem','https://cafezupas.com/menu','https://cafezupas.com/assets/Cafe-Zupas_Nutrition.pdf','https://cafezupas.com/locations','ut-zupas-chicken-noodle-soup','Chicken Noodle Soup','Cafe Zupas menu listing; current recipe and local availability require confirmation.','Soups','full_meal','Listed among soups and served as a meal selection.','Menu > Soups > Chicken Noodle Soup','unknown'),
('mod-pizza','MOD Pizza',array['pizza'],'Orem','https://modpizza.com/menu/','https://modpizza.com/nutrition/','https://modpizza.com/locations/','ut-mod-pizza-create-your-own','Create Your Own Pizza','MOD describes build-your-own pizzas with customizable toppings.','Pizzas','full_meal','Listed as a pizza.','Menu > Create Your Own','description_only'),
('chipotle','Chipotle Mexican Grill',array['mexican'],'Orem','https://www.chipotle.com/menu','https://www.chipotle.com/allergens','https://locations.chipotle.com/ut/orem','ut-chipotle-burrito-bowl','Burrito Bowl','A customizable bowl with a choice of meat or sofritas, rice, beans or fajita vegetables, and toppings.','Lifestyle Bowls and Entrees','full_meal','Listed as an entree.','Menu > Burrito Bowl','description_only'),
('qdoba','QDOBA Mexican Eats',array['mexican'],'Provo','https://www.qdoba.com/menu','https://www.qdoba.com/nutrition-allergens','https://locations.qdoba.com/us/ut/provo','ut-qdoba-chicken-burrito','Chicken Burrito','QDOBA lists a customizable chicken burrito; toppings and preparation choices vary.','Entrees','full_meal','Listed as an entree.','Menu > Burritos > Chicken Burrito','description_only'),
('taco-bell','Taco Bell',array['mexican','fast_food'],'Provo','https://www.tacobell.com/food','https://www.tacobell.com/nutrition/allergens','https://locations.tacobell.com/ut/provo.html','ut-tacobell-crunchy-taco','Crunchy Taco','Taco Bell menu item; current fillings and local availability should be checked on the linked menu.','Tacos','full_meal','Listed among tacos.','Menu > Tacos > Crunchy Taco','unknown'),
('panda-express','Panda Express',array['chinese','asian'],'Orem','https://www.pandaexpress.com/menu','https://www.pandaexpress.com/nutritioninformation','https://www.pandaexpress.com/locations/ut/orem','ut-panda-orange-chicken','The Original Orange Chicken','Panda Express describes this as crispy chicken wok-tossed in its signature sweet and spicy orange sauce.','Entrees','full_meal','Listed as an entree.','Menu > Entrees > The Original Orange Chicken','description_only'),
('subway','Subway',array['sandwiches'],'Provo','https://www.subway.com/en-us/menunutrition/menu','https://www.subway.com/en-us/new-allergens','https://restaurants.subway.com/united-states/ut/provo','ut-subway-turkey-breast','Turkey Breast Sandwich','A customizable sandwich made with turkey breast and the guest''s selected bread and toppings.','Sandwiches','full_meal','Listed as a sandwich.','Menu > Sandwiches > Turkey Breast','description_only'),
('jimmy-johns','Jimmy John''s',array['sandwiches'],'Lehi','https://www.jimmyjohns.com/menu/','https://resources.jimmyjohns.com/downloadable-files/NutritionGuide.pdf','https://locations.jimmyjohns.com/us/ut','ut-jimmyjohns-turkey-tom','Turkey Tom','Turkey, lettuce, tomato, and mayo on bread as listed in Jimmy John''s menu.','Sandwiches','full_meal','Listed as a sandwich.','Menu > Favorites > Turkey Tom','description_only'),
('jersey-mikes','Jersey Mike''s Subs',array['sandwiches'],'Lehi','https://www.jerseymikes.com/menu','https://www.jerseymikes.com/menu/food-allergy','https://www.jerseymikes.com/locations/ut/lehi','ut-jerseymikes-original-italian','The Original Italian','A sub sandwich listed by Jersey Mike''s; the restaurant allows customization.','Subs','full_meal','Listed as a sub.','Menu > Cold Subs > The Original Italian','description_only'),
('noodles-company','Noodles & Company',array['noodles','asian','italian'],'Orem','https://www.noodles.com/menu','https://www.noodles.com/eat-well','https://locations.noodles.com/ut/orem','ut-noodles-wisconsin-mac','Wisconsin Mac & Cheese','Noodles & Company menu item; confirm the current recipe and store availability from linked sources.','World Famous Macs','full_meal','Listed as a mac-and-cheese entree.','Menu > World Famous Macs > Wisconsin Mac & Cheese','unknown'),
('olive-garden','Olive Garden',array['italian'],'Orem','https://www.olivegarden.com/menu','https://media.olivegarden.com/en_us/pdf/allergen_guide.pdf','https://www.olivegarden.com/locations/ut/orem','ut-olivegarden-spaghetti-tomato','Spaghetti with Tomato Sauce','Spaghetti served with tomato sauce as listed by Olive Garden.','Classic Entrees','full_meal','Listed among classic entrees.','Menu > Classic Entrees > Spaghetti with Tomato Sauce','description_only'),
('texas-roadhouse','Texas Roadhouse',array['american','steakhouse'],'Orem','https://www.texasroadhouse.com/menu','https://www.texasroadhouse.com/nutrition','https://www.texasroadhouse.com/locations/284-oremut','ut-trh-dallas-filet','Dallas Filet','Texas Roadhouse menu item; sides and preparation options vary.','Hand-Cut Steaks','full_meal','Listed among hand-cut steaks.','Menu > Hand-Cut Steaks > Dallas Filet','unknown'),
('ihop','IHOP',array['breakfast','american'],'Orem','https://www.ihop.com/en/menu','https://www.ihop.com/en/nutrition','https://restaurants.ihop.com/en-us/ut/orem/','ut-ihop-buttermilk-pancakes','Original Buttermilk Pancakes','IHOP menu item; serving size and toppings depend on the order.','Pancakes','full_meal','Listed as a pancake entree.','Menu > Pancakes > Original Buttermilk Pancakes','unknown'),
('dennys','Denny''s',array['breakfast','american'],'Provo','https://www.dennys.com/menu','https://dennys.com/allergen','https://locations.dennys.com/ut/provo','ut-dennys-grand-slam','Build Your Own Grand Slam','Denny''s breakfast with guest-selected items.','Breakfast','full_meal','Listed as a breakfast meal.','Menu > Build Your Own Grand Slam','description_only'),
('applebees','Applebee''s',array['american','burgers'],'Orem','https://www.applebees.com/en/menu','https://cm.applebees.com/en/nutrition/interactive-menu','https://restaurants.applebees.com/en-us/ut/orem/290-west-1300-south-91077','ut-applebees-classic-cheeseburger','Classic Cheeseburger','Applebee''s menu item; burger toppings and sides may be customized.','Burgers','full_meal','Listed as a burger.','Menu > Burgers > Classic Cheeseburger','unknown'),
('chilis','Chili''s Grill & Bar',array['american','tex-mex'],'Orem','https://www.chilis.com/menu','https://www.chilis.com/nutrition','https://www.chilis.com/locations/us/ut/orem','ut-chilis-oldtimer-cheese','Oldtimer with Cheese','Chili''s burger listed with cheese; menu builds may vary.','Burgers','full_meal','Listed as a burger.','Menu > Burgers > Oldtimer with Cheese','description_only'),
('sonic','Sonic Drive-In',array['burgers','fast_food'],'Provo','https://www.sonicdrivein.com/menu/','https://www.sonicdrivein.com/nutrition/','https://locations.sonicdrivein.com/ut/provo.html','ut-sonic-supersonic-double','SuperSONIC Double Cheeseburger','Sonic menu item with two patties and cheese.','Burgers','full_meal','Listed as a cheeseburger.','Menu > Burgers > SuperSONIC Double Cheeseburger','description_only'),
('kfc','KFC',array['chicken','american','fast_food'],'Orem','https://www.kfc.com/menu','https://www.kfc.com/nutrition','https://locations.kfc.com/ut/orem','ut-kfc-original-recipe-breast','Original Recipe Chicken Breast','KFC fried chicken menu item; current availability varies by restaurant.','Chicken','full_meal','Listed as a chicken entree.','Menu > Chicken > Original Recipe Chicken Breast','unknown'),
('little-caesars','Little Caesars',array['pizza'],'Provo','https://littlecaesars.com/en-us/menu/','https://littlecaesars.com/static/usnutritionguide.pdf','https://littlecaesars.com/en-us/store/','ut-lc-classic-pepperoni','Pepperoni','Little Caesars menu item; crust and toppings should be confirmed against the selected store.','Classic Round Pizzas','full_meal','Listed among classic round pizzas.','U.S. Nutrition Guide > Product Allergen Information > Classic Round Pizzas > Pepperoni','unknown'),
('raising-canes','Raising Cane''s',array['chicken','american','fast_food'],'Orem','https://www.raisingcanes.com/menu','https://www.raisingcanes.com/food-preparation','https://www.raisingcanes.com/locations/','ut-canes-box-combo','The Box Combo','Chicken finger combo listed with chicken fingers, crinkle-cut fries, Cane''s sauce, Texas toast, and coleslaw.','Combos','full_meal','Listed as a combo meal.','Menu > Combos > The Box Combo','description_only');

insert into public.restaurant_chains (id, name, cuisine_types, record_status)
select chain_id, name, cuisine_types, 'published' from seed_restaurant_items
on conflict (id) do update set name = excluded.name, cuisine_types = excluded.cuisine_types,
  record_status = 'published', updated_at = now();

insert into public.restaurant_locations (id, chain_id, city, location_name, address, record_status)
select chain_id || '-utah-county', chain_id, city, null, null, 'published'
from seed_restaurant_items
on conflict (id) do update set city = excluded.city, record_status = 'published', updated_at = now();

-- Additional cities with Utah County locations identified in official locators.
insert into public.restaurant_locations (id, chain_id, city, location_name, address, record_status)
values
 ('chick-fil-a-provo','chick-fil-a','Provo',null,null,'published'),
 ('chick-fil-a-lehi','chick-fil-a','Lehi',null,null,'published'),
 ('chick-fil-a-american-fork','chick-fil-a','American Fork',null,null,'published'),
 ('dominos-orem','dominos','Orem',null,null,'published'),
 ('mcdonalds-provo','mcdonalds','Provo',null,null,'published'),
 ('jimmy-johns-orem','jimmy-johns','Orem',null,null,'published'),
 ('jimmy-johns-provo','jimmy-johns','Provo',null,null,'published'),
 ('jimmy-johns-spanish-fork','jimmy-johns','Spanish Fork',null,null,'published')
on conflict (id) do update set city = excluded.city, record_status = 'published', updated_at = now();

insert into public.catalog_sources
  (id, chain_id, url, source_type, publisher, title, last_checked_on, source_status, record_status, notes)
select chain_id || '-starter-menu-source', chain_id, menu_url, 'official_menu', name,
  'Official menu', date '2026-11-30', 'available', 'published',
  'Starter catalog source checked 2026-11-30; this import contains one representative menu item, not the complete restaurant menu.'
from seed_restaurant_items
on conflict (id) do update set url = excluded.url, last_checked_on = excluded.last_checked_on,
  source_status = excluded.source_status, record_status = 'published', notes = excluded.notes, updated_at = now();

insert into public.catalog_sources
  (id, chain_id, url, source_type, publisher, title, last_checked_on, source_status, record_status, notes)
select chain_id || '-starter-allergen-source', chain_id, allergen_url,
  'official_nutrition_allergen_information', name, 'Official nutrition & allergen information',
  date '2026-11-30', 'available', 'published',
  'Official source link stored. Only explicit item-specific claims are imported; unmarked chart cells are not treated as allergen absence.'
from seed_restaurant_items where allergen_url is not null
on conflict (id) do update set url = excluded.url, last_checked_on = excluded.last_checked_on,
  source_status = excluded.source_status, record_status = 'published', notes = excluded.notes, updated_at = now();

update public.catalog_sources
set source_status = 'changed',
    notes = 'The linked Cafe Zupas nutrition PDF identifies itself as October 2024. It is retained for its restaurant-level shared-equipment warning; item-specific allergen data still needs a current source.',
    updated_at = now()
where id = 'cafe-zupas-starter-allergen-source';

insert into public.catalog_sources
  (id, chain_id, url, source_type, publisher, title, last_checked_on, source_status, record_status, notes)
select chain_id || '-starter-location-source', chain_id, location_url,
  'official_restaurant_page', name, 'Utah County location information', date '2026-11-30',
  'available', 'published', 'Location source captured for the city listed in this starter catalog; confirm the exact branch before visiting.'
from seed_restaurant_items where location_url is not null
on conflict (id) do update set url = excluded.url, last_checked_on = excluded.last_checked_on,
  source_status = excluded.source_status, record_status = 'published', notes = excluded.notes, updated_at = now();

insert into public.menu_items
  (id, chain_id, name, description, category, serving_role, serving_role_basis, price,
   ingredient_disclosure, availability_note, review_status, record_status)
select menu_item_id, chain_id, menu_item_name, description, category, serving_role,
  serving_role_basis, null, ingredient_disclosure,
  'Starter entry only; confirm current ingredients, configuration, price, and availability at the selected Utah County location.',
  'unreviewed', 'published'
from seed_restaurant_items
on conflict (id) do update set name = excluded.name, description = excluded.description,
  category = excluded.category, serving_role = excluded.serving_role,
  serving_role_basis = excluded.serving_role_basis, price = excluded.price,
  ingredient_disclosure = excluded.ingredient_disclosure,
  availability_note = excluded.availability_note, review_status = 'unreviewed',
  record_status = 'published', updated_at = now();

insert into public.menu_item_locations (menu_item_id, location_id, availability_status, record_status)
select menu_item_id, chain_id || '-utah-county', 'unknown', 'published'
from seed_restaurant_items
on conflict (menu_item_id, location_id) do update set availability_status = 'unknown', record_status = 'published';

insert into public.catalog_evidence
  (id, source_id, excerpt, source_location, excerpt_unavailable, record_status)
select menu_item_id || '-menu-evidence', chain_id || '-starter-menu-source', null,
  menu_section, true, 'published'
from seed_restaurant_items
on conflict (id) do update set source_id = excluded.source_id, source_location = excluded.source_location,
  excerpt_unavailable = true, record_status = 'published';

insert into public.catalog_evidence
  (id, source_id, excerpt, source_location, excerpt_unavailable, record_status)
select menu_item_id || '-allergen-evidence',
  case when allergen_url is null then chain_id || '-starter-menu-source'
       else chain_id || '-starter-allergen-source' end,
  null,
  case when allergen_url is null then 'No item-specific allergen statement captured in the stored menu source.'
       else 'Official nutrition/allergen source; item-specific interpretation is not yet imported.' end,
  true, 'published'
from seed_restaurant_items
on conflict (id) do update set source_id = excluded.source_id, source_location = excluded.source_location,
  excerpt_unavailable = true, record_status = 'published';

insert into public.catalog_evidence
  (id, source_id, excerpt, source_location, excerpt_unavailable, record_status)
select menu_item_id || '-allergen-unknown-evidence',
  case when allergen_url is null then chain_id || '-starter-menu-source'
       else chain_id || '-starter-allergen-source' end,
  null, 'No item-specific allergen finding is stored for this starter entry.', true, 'published'
from seed_restaurant_items
on conflict (id) do update set source_id = excluded.source_id,
  source_location = excluded.source_location, excerpt_unavailable = true, record_status = 'published';

update public.catalog_evidence set excerpt = 'This menu item contains: Milk, Egg, Soy, Wheat and Sesame.',
  source_location = 'Nutrition & Allergens > Chick-fil-A Chicken Sandwich', excerpt_unavailable = false
where id = 'ut-cfa-chicken-sandwich-allergen-evidence';
update public.catalog_evidence set excerpt = 'Allergens: Milk, Soy, Wheat.',
  source_location = 'Ingredients > Ultimate Pepperoni > Allergens', excerpt_unavailable = false
where id = 'ut-dominos-ultimate-pepperoni-allergen-evidence';
update public.catalog_evidence set excerpt = 'Big Mac Bun: Contains Wheat, Sesame. Big Mac Sauce: Contains Egg, Soy, Wheat. American Cheese: Contains Milk, Soy.',
  source_location = 'Big Mac > Ingredients > Bun, Big Mac Sauce, Pasteurized Process American Cheese', excerpt_unavailable = false
where id = 'ut-mcd-big-mac-allergen-evidence';
update public.catalog_evidence set excerpt = 'Individual foods may come into contact with one another during preparation, which is not reflected on this chart.',
  source_location = 'Allergens & Special Diet > preparation disclosure', excerpt_unavailable = false
where id = 'ut-chipotle-burrito-bowl-allergen-evidence';
update public.catalog_evidence set excerpt = 'Boneless breast of chicken; toasted, buttery bun; dill pickle chips.',
  source_location = 'Chick-fil-A Chicken Sandwich > Made with quality ingredients', excerpt_unavailable = false
where id = 'ut-cfa-chicken-sandwich-menu-evidence';
update public.catalog_evidence set excerpt = 'Big Mac® > Ingredients',
  source_location = 'Full Menu > Big Mac > Ingredients in the Big Mac', excerpt_unavailable = false
where id = 'ut-mcd-big-mac-menu-evidence';
update public.catalog_evidence set excerpt = 'Pepperoni pizza allergen markers: Milk, Wheat, Soy.',
  source_location = 'U.S. Nutrition Guide > Product Allergen Information > Classic Round Pizzas > Pepperoni', excerpt_unavailable = false
where id = 'ut-lc-classic-pepperoni-allergen-evidence';
update public.catalog_evidence set excerpt = 'There may be cross contact with your food because of shared cooking and preparation equipment.',
  source_location = 'Nutrition Facts > Other Food Allergies', excerpt_unavailable = false
where id = 'ut-zupas-chicken-noodle-soup-allergen-evidence';
update public.catalog_evidence set excerpt = 'Because food is prepared fresh using shared cooking equipment, major FDA allergens and other potential allergens may be present in any menu item.',
  source_location = 'Nutrition & Allergen Information > food preparation warning', excerpt_unavailable = false
where id = 'ut-panda-orange-chicken-allergen-evidence';
update public.catalog_evidence set excerpt = 'Spaghetti with Tomato Sauce: Wheat, Gluten.',
  source_location = 'Allergen Guide > Classic Entrees > Spaghetti with Tomato Sauce', excerpt_unavailable = false
where id = 'ut-olivegarden-spaghetti-tomato-allergen-evidence';

-- Keep a fact/evidence trail for every menu entry. Missing item-specific data is
-- explicitly unknown; no blank or unmarked allergen chart cell becomes “absent.”
insert into public.menu_facts
  (id, chain_id, menu_item_id, fact_type, subject, statement, claim_status,
   ingredient_evidence_type, attribution, review_status, record_status, uncertainty_notes)
select menu_item_id || '-allergen-unknown', chain_id, menu_item_id, 'allergen',
  'Allergen information',
  'The sources currently captured for this starter entry do not establish the allergen status of this exact menu item and configuration.',
  'unknown', null, 'maintainer_interpretation', 'unreviewed', 'published',
  'This does not mean that the item lacks allergens. Check the linked restaurant menu and allergen information, and confirm preparation with the restaurant.'
from seed_restaurant_items
on conflict (id) do update set statement = excluded.statement, claim_status = 'unknown',
  review_status = 'unreviewed', record_status = 'published', uncertainty_notes = excluded.uncertainty_notes,
  updated_at = now();

insert into public.menu_fact_evidence (fact_id, evidence_id)
select menu_item_id || '-allergen-unknown', menu_item_id || '-allergen-unknown-evidence'
from seed_restaurant_items
on conflict do nothing;

insert into public.menu_fact_evidence (fact_id, evidence_id)
select menu_item_id || '-allergen-unknown', menu_item_id || '-menu-evidence'
from seed_restaurant_items
on conflict do nothing;

-- Source-backed, explicit allergen facts for representative items where the
-- official source states them. These do not claim the rest of an item's status.
insert into public.menu_facts
  (id, chain_id, menu_item_id, fact_type, subject, statement, claim_status,
   ingredient_evidence_type, attribution, review_status, record_status, uncertainty_notes)
values
 ('ut-cfa-chicken-sandwich-fact-milk','chick-fil-a','ut-cfa-chicken-sandwich','allergen','milk','Chick-fil-A lists milk as an allergen for the Chick-fil-A Chicken Sandwich.','contains',null,'restaurant','unreviewed','published','The restaurant notes its allergen information is based on standard recipes and may vary.'),
 ('ut-cfa-chicken-sandwich-fact-egg','chick-fil-a','ut-cfa-chicken-sandwich','allergen','egg','Chick-fil-A lists egg as an allergen for the Chick-fil-A Chicken Sandwich.','contains',null,'restaurant','unreviewed','published','The restaurant notes its allergen information is based on standard recipes and may vary.'),
 ('ut-cfa-chicken-sandwich-fact-soy','chick-fil-a','ut-cfa-chicken-sandwich','allergen','soy','Chick-fil-A lists soy as an allergen for the Chick-fil-A Chicken Sandwich.','contains',null,'restaurant','unreviewed','published','The restaurant notes its allergen information is based on standard recipes and may vary.'),
 ('ut-cfa-chicken-sandwich-fact-wheat','chick-fil-a','ut-cfa-chicken-sandwich','allergen','wheat','Chick-fil-A lists wheat as an allergen for the Chick-fil-A Chicken Sandwich.','contains',null,'restaurant','unreviewed','published','The restaurant notes its allergen information is based on standard recipes and may vary.'),
 ('ut-cfa-chicken-sandwich-fact-sesame','chick-fil-a','ut-cfa-chicken-sandwich','allergen','sesame','Chick-fil-A lists sesame as an allergen for the Chick-fil-A Chicken Sandwich.','contains',null,'restaurant','unreviewed','published','The restaurant notes its allergen information is based on standard recipes and may vary.'),
 ('ut-dominos-ultimate-pepperoni-fact-milk','dominos','ut-dominos-ultimate-pepperoni','allergen','milk','Domino''s lists milk among the allergens for Ultimate Pepperoni.','contains',null,'restaurant','unreviewed','published','Based on the official Domino''s ingredients and allergen page.'),
 ('ut-dominos-ultimate-pepperoni-fact-soy','dominos','ut-dominos-ultimate-pepperoni','allergen','soy','Domino''s lists soy among the allergens for Ultimate Pepperoni.','contains',null,'restaurant','unreviewed','published','Based on the official Domino''s ingredients and allergen page.'),
 ('ut-dominos-ultimate-pepperoni-fact-wheat','dominos','ut-dominos-ultimate-pepperoni','allergen','wheat','Domino''s lists wheat among the allergens for Ultimate Pepperoni.','contains',null,'restaurant','unreviewed','published','Based on the official Domino''s ingredients and allergen page.'),
 ('ut-mcd-big-mac-fact-wheat','mcdonalds','ut-mcd-big-mac','allergen','wheat','McDonald''s ingredient disclosure identifies wheat in the Big Mac bun and Big Mac sauce.','contains',null,'restaurant','unreviewed','published','Based on the current item page and its component ingredient disclosures.'),
 ('ut-mcd-big-mac-fact-sesame','mcdonalds','ut-mcd-big-mac','allergen','sesame','McDonald''s ingredient disclosure identifies sesame seeds in the Big Mac bun.','contains',null,'restaurant','unreviewed','published','Based on the current item page and its component ingredient disclosures.'),
 ('ut-mcd-big-mac-fact-egg','mcdonalds','ut-mcd-big-mac','allergen','egg','McDonald''s ingredient disclosure identifies egg yolks in Big Mac Sauce.','contains',null,'restaurant','unreviewed','published','Based on the current item page and its component ingredient disclosures.'),
 ('ut-mcd-big-mac-fact-soy','mcdonalds','ut-mcd-big-mac','allergen','soy','McDonald''s ingredient disclosure identifies soy in Big Mac Sauce and American cheese.','contains',null,'restaurant','unreviewed','published','Based on the current item page and its component ingredient disclosures.'),
 ('ut-mcd-big-mac-fact-milk','mcdonalds','ut-mcd-big-mac','allergen','milk','McDonald''s ingredient disclosure identifies milk in the American cheese.','contains',null,'restaurant','unreviewed','published','Based on the current item page and its component ingredient disclosures.'),
 ('ut-lc-pepperoni-fact-milk','little-caesars','ut-lc-classic-pepperoni','allergen','milk','Little Caesars marks milk for the Pepperoni pizza row in its U.S. allergen guide.','contains',null,'restaurant','unreviewed','published','The guide uses standard product formulations and notes that local availability and preparation may vary.'),
 ('ut-lc-pepperoni-fact-wheat','little-caesars','ut-lc-classic-pepperoni','allergen','wheat','Little Caesars marks wheat for the Pepperoni pizza row in its U.S. allergen guide.','contains',null,'restaurant','unreviewed','published','The guide uses standard product formulations and notes that local availability and preparation may vary.'),
 ('ut-lc-pepperoni-fact-soy','little-caesars','ut-lc-classic-pepperoni','allergen','soy','Little Caesars marks soy for the Pepperoni pizza row in its U.S. allergen guide.','contains',null,'restaurant','unreviewed','published','The guide uses standard product formulations and notes that local availability and preparation may vary.'),
 ('ut-olivegarden-spaghetti-fact-wheat','olive-garden','ut-olivegarden-spaghetti-tomato','allergen','wheat','Olive Garden lists wheat for Spaghetti with Tomato Sauce in its allergen guide.','contains',null,'restaurant','unreviewed','published','The guide also lists gluten for this item; this record does not make claims about allergens not listed here.'),
 ('ut-olivegarden-spaghetti-fact-gluten','olive-garden','ut-olivegarden-spaghetti-tomato','allergen','gluten','Olive Garden lists gluten for Spaghetti with Tomato Sauce in its allergen guide.','contains',null,'restaurant','unreviewed','published','The guide also lists wheat for this item; this record does not make claims about allergens not listed here.'),
 ('ut-cfa-chicken-sandwich-ingredient-chicken','chick-fil-a','ut-cfa-chicken-sandwich','ingredient','boneless breast of chicken','The menu description names boneless breast of chicken.','stated','menu_description','restaurant','unreviewed','published',null),
 ('ut-cfa-chicken-sandwich-ingredient-bun','chick-fil-a','ut-cfa-chicken-sandwich','ingredient','toasted, buttery bun','The menu description names a toasted, buttery bun.','stated','menu_description','restaurant','unreviewed','published',null),
 ('ut-cfa-chicken-sandwich-ingredient-pickle','chick-fil-a','ut-cfa-chicken-sandwich','ingredient','dill pickle chips','The menu description names dill pickle chips.','stated','menu_description','restaurant','unreviewed','published',null),
 ('ut-mcd-big-mac-ingredient-beef','mcdonalds','ut-mcd-big-mac','ingredient','beef patties','The item page names two beef patties.','stated','menu_description','restaurant','unreviewed','published',null),
 ('ut-mcd-big-mac-ingredient-sauce','mcdonalds','ut-mcd-big-mac','ingredient','Big Mac Sauce','The item page names Big Mac Sauce.','stated','menu_description','restaurant','unreviewed','published',null),
 ('ut-mcd-big-mac-ingredient-lettuce','mcdonalds','ut-mcd-big-mac','ingredient','lettuce','The item page names lettuce.','stated','menu_description','restaurant','unreviewed','published',null),
 ('ut-mcd-big-mac-ingredient-cheese','mcdonalds','ut-mcd-big-mac','ingredient','cheese','The item page names cheese.','stated','menu_description','restaurant','unreviewed','published',null),
 ('ut-mcd-big-mac-ingredient-pickles','mcdonalds','ut-mcd-big-mac','ingredient','pickles','The item page names pickles.','stated','menu_description','restaurant','unreviewed','published',null),
 ('ut-mcd-big-mac-ingredient-onions','mcdonalds','ut-mcd-big-mac','ingredient','onions','The item page names onions.','stated','menu_description','restaurant','unreviewed','published',null),
 ('ut-mcd-big-mac-ingredient-bun','mcdonalds','ut-mcd-big-mac','ingredient','sesame seed bun','The item page names a sesame seed bun.','stated','menu_description','restaurant','unreviewed','published',null),
 ('ut-chipotle-fact-cross-contact','chipotle',null,'preparation','Food contact during preparation','Chipotle says individual foods may come into contact during preparation and that this is not reflected in the allergen chart.','unclear',null,'restaurant','unreviewed','published','This is a restaurant-level note; it does not determine the ingredients or preparation of each assembled item.'),
 ('ut-zupas-fact-shared-equipment','cafe-zupas',null,'preparation','Shared cooking and preparation equipment','Cafe Zupas says shared cooking and preparation equipment may cause cross-contact; several major allergens may be present in its kitchens.','unclear',null,'restaurant','unreviewed','published','This restaurant-level warning does not establish the ingredients of an individual menu item.')
 ,('ut-panda-fact-shared-equipment','panda-express',null,'preparation','Shared cooking equipment','Panda says major FDA allergens may be present in any menu item because its food is prepared fresh using shared equipment.','unclear',null,'restaurant','unreviewed','published','This restaurant-level warning does not establish which ingredients are in an individual menu item.')
on conflict (id) do update set statement = excluded.statement, claim_status = excluded.claim_status,
  review_status = 'unreviewed', record_status = 'published', uncertainty_notes = excluded.uncertainty_notes,
  updated_at = now();

insert into public.menu_fact_evidence (fact_id, evidence_id)
values
 ('ut-cfa-chicken-sandwich-fact-milk','ut-cfa-chicken-sandwich-allergen-evidence'),
 ('ut-cfa-chicken-sandwich-fact-egg','ut-cfa-chicken-sandwich-allergen-evidence'),
 ('ut-cfa-chicken-sandwich-fact-soy','ut-cfa-chicken-sandwich-allergen-evidence'),
 ('ut-cfa-chicken-sandwich-fact-wheat','ut-cfa-chicken-sandwich-allergen-evidence'),
 ('ut-cfa-chicken-sandwich-fact-sesame','ut-cfa-chicken-sandwich-allergen-evidence'),
 ('ut-dominos-ultimate-pepperoni-fact-milk','ut-dominos-ultimate-pepperoni-allergen-evidence'),
 ('ut-dominos-ultimate-pepperoni-fact-soy','ut-dominos-ultimate-pepperoni-allergen-evidence'),
 ('ut-dominos-ultimate-pepperoni-fact-wheat','ut-dominos-ultimate-pepperoni-allergen-evidence'),
 ('ut-mcd-big-mac-fact-wheat','ut-mcd-big-mac-allergen-evidence'),
 ('ut-mcd-big-mac-fact-sesame','ut-mcd-big-mac-allergen-evidence'),
 ('ut-mcd-big-mac-fact-egg','ut-mcd-big-mac-allergen-evidence'),
 ('ut-mcd-big-mac-fact-soy','ut-mcd-big-mac-allergen-evidence'),
 ('ut-mcd-big-mac-fact-milk','ut-mcd-big-mac-allergen-evidence'),
 ('ut-lc-pepperoni-fact-milk','ut-lc-classic-pepperoni-allergen-evidence'),
 ('ut-lc-pepperoni-fact-wheat','ut-lc-classic-pepperoni-allergen-evidence'),
 ('ut-lc-pepperoni-fact-soy','ut-lc-classic-pepperoni-allergen-evidence'),
 ('ut-olivegarden-spaghetti-fact-wheat','ut-olivegarden-spaghetti-tomato-allergen-evidence'),
 ('ut-olivegarden-spaghetti-fact-gluten','ut-olivegarden-spaghetti-tomato-allergen-evidence'),
 ('ut-chipotle-fact-cross-contact','ut-chipotle-burrito-bowl-allergen-evidence'),
 ('ut-zupas-fact-shared-equipment','ut-zupas-chicken-noodle-soup-allergen-evidence'),
 ('ut-panda-fact-shared-equipment','ut-panda-orange-chicken-allergen-evidence'),
 ('ut-cfa-chicken-sandwich-ingredient-chicken','ut-cfa-chicken-sandwich-menu-evidence'),
 ('ut-cfa-chicken-sandwich-ingredient-bun','ut-cfa-chicken-sandwich-menu-evidence'),
 ('ut-cfa-chicken-sandwich-ingredient-pickle','ut-cfa-chicken-sandwich-menu-evidence'),
 ('ut-mcd-big-mac-ingredient-beef','ut-mcd-big-mac-menu-evidence'),
 ('ut-mcd-big-mac-ingredient-sauce','ut-mcd-big-mac-menu-evidence'),
 ('ut-mcd-big-mac-ingredient-lettuce','ut-mcd-big-mac-menu-evidence'),
 ('ut-mcd-big-mac-ingredient-cheese','ut-mcd-big-mac-menu-evidence'),
 ('ut-mcd-big-mac-ingredient-pickles','ut-mcd-big-mac-menu-evidence'),
 ('ut-mcd-big-mac-ingredient-onions','ut-mcd-big-mac-menu-evidence'),
 ('ut-mcd-big-mac-ingredient-bun','ut-mcd-big-mac-menu-evidence')
on conflict do nothing;

do $$
begin
  if (select count(*) from seed_restaurant_items) <> 29 then
    raise exception 'Expected 29 new Utah County restaurant chains in the starter catalog';
  end if;
  if not exists (select 1 from public.restaurant_chains where id = 'costa-vida-sample') then
    raise exception 'Costa Vida catalog must already be present; this import counts it as restaurant 30';
  end if;
end $$;

commit;
