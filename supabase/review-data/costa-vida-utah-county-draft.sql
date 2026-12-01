-- Costa Vida Utah County catalog review import.
-- Run only after applying the cuisine_types and menu_components migrations.
-- All inserted records remain draft so they cannot appear publicly before review.
-- Prices are third-party pickup listings for Costa Vida, 1200 N University,
-- Provo, checked 2026-10-26. They are not verified for other Utah County stores.
-- The allergen guide publishes component markers, not assembled-item results;
-- do not publish the component facts until they are reviewed and mapped to
-- exact item configurations.
-- Edit history: 2026-11-29 14:15 America/Denver — Added source-scoped menu
-- components, current component allergen markers, gluten-friendly environment
-- wording, and conditional flat-grill dairy evidence. All records stay draft.
-- Edit history: 2026-11-30 11:29 America/Denver — Replaced quoted gluten-friendly
-- wording with plain text and ensured Costa Vida notes are refreshed on import.

begin;

update public.restaurant_chains
set cuisine_types = array['mexican']
where id = 'costa-vida-sample';

insert into public.catalog_sources (
  id, chain_id, url, source_type, publisher, title, last_checked_on,
  source_status, record_status, notes
)
values
  ('costa-vida-review-menu', 'costa-vida-sample',
   'https://www.costavida.com/menu/', 'official_menu', 'Costa Vida',
   'Costa Vida Menu', '2026-11-29', 'available', 'draft',
   'Official menu page. Direct retrieval was blocked during this research; broad menu categories were cross-checked against Costa Vida location pages.'),
  ('costa-vida-review-allergens', 'costa-vida-sample',
   'https://www.costavida.com/nutrition-allergen-information/', 'official_nutrition_allergen_information', 'Costa Vida',
   'Nutrition & Allergen Information', '2026-11-29', 'available', 'draft',
   'Official component allergen table and restaurant-wide notes. Blank cells are not treated as absence.'),
  ('costa-vida-review-utah-locations', 'costa-vida-sample',
   'https://www.costavida.com/locations/us/ut/', 'official_restaurant_page', 'Costa Vida',
   'Utah Locations', '2026-11-29', 'available', 'draft',
   'Official Utah location directory. Location records are draft pending owner confirmation of Utah County scope.'),
  ('costa-vida-review-order-listing', 'costa-vida-sample',
   'https://order.online/en/store/0002-provo-university-pkwy-and-state-201270', 'third_party', 'DoorDash-powered order.online',
   'Provo pickup menu and descriptions', '2026-11-29', 'available', 'draft',
   'Third-party menu listing for 1200 US-189, Provo. Used for names/configuration descriptions where visible; listing was crawled about two months before this review.'),
  ('costa-vida-review-price-listing', 'costa-vida-sample',
   'https://drivethruindex.com/restaurants/us/ut/provo/costa-vida-113955', 'third_party', 'Drive Thru Index',
   'Provo pickup prices', '2026-10-26', 'available', 'draft',
   'The page reports Costa Vida app pickup prices checked 2026-10-26 for 1200 N University, Provo. Do not apply these prices to other locations.'),
  ('costa-vida-review-provo-location', 'costa-vida-sample',
   'https://www.costavida.com/locations/us/ut/provo/1200-n-university/', 'official_restaurant_page', 'Costa Vida',
   'Costa Vida - Provo, 1200 N University', '2026-11-29', 'available', 'draft',
   'Official branch page used to confirm the Provo address and its official Costa Vida identity.')
on conflict (id) do nothing;

insert into public.restaurant_locations (
  id, chain_id, city, location_name, address, record_status
)
values
  ('costa-vida-af', 'costa-vida-sample', 'American Fork', 'Costa Vida - American Fork', '643 W Pacific Drive, American Fork, UT 84003', 'draft'),
  ('costa-vida-eagle-mountain', 'costa-vida-sample', 'Eagle Mountain', 'Costa Vida - Eagle Mountain', '4276 N 1620 E, Eagle Mountain, UT 84005', 'draft'),
  ('costa-vida-highland', 'costa-vida-sample', 'Highland', 'Costa Vida - Highland', '4817 West Canal Drive, Highland, UT 84003', 'draft'),
  ('costa-vida-lehi-center-pointe', 'costa-vida-sample', 'Lehi', 'Costa Vida - Center Pointe', '1578 E 3500 N, Lehi, UT 84043', 'draft'),
  ('costa-vida-lehi-2100', 'costa-vida-sample', 'Lehi', 'Costa Vida - Lehi 2100', '3679 West 2150 North, Lehi, UT 84043', 'draft'),
  ('costa-vida-lehi-thanksgiving', 'costa-vida-sample', 'Lehi', 'Costa Vida - Lehi', '3750 N Thanksgiving Way, Lehi, UT 84043', 'draft'),
  ('costa-vida-orem-state', 'costa-vida-sample', 'Orem', 'Costa Vida - Orem', '1621 North State Street, Orem, UT 84057', 'draft'),
  ('costa-vida-orem-mall', 'costa-vida-sample', 'Orem', 'Costa Vida - Orem University Mall', '557 E University Parkway, Orem, UT 84097', 'draft'),
  ('costa-vida-uvu', 'costa-vida-sample', 'Orem', 'Costa Vida - UVU Campus - Sorensen Center', '800 W University Parkway, Orem, UT 84058', 'draft'),
  ('costa-vida-payson', 'costa-vida-sample', 'Payson', 'Costa Vida - Payson', '818 Turf Farm Road, Payson, UT 84651', 'draft'),
  ('costa-vida-pleasant-grove', 'costa-vida-sample', 'Pleasant Grove', 'Costa Vida - Pleasant Grove', '881 West State Street, Pleasant Grove, UT 84062', 'draft'),
  ('costa-vida-provo-n-university', 'costa-vida-sample', 'Provo', 'Costa Vida - Provo', '1200 N University, Provo, UT 84604', 'draft'),
  ('costa-vida-byu', 'costa-vida-sample', 'Provo', 'Costa Vida - BYU Campus', '1060 E Campus Dr, Provo, UT 84604', 'draft'),
  ('costa-vida-saratoga-springs', 'costa-vida-sample', 'Saratoga Springs', 'Costa Vida - Saratoga Springs', '731 N Redwood Rd, Saratoga Springs, UT 84045', 'draft'),
  ('costa-vida-spanish-fork', 'costa-vida-sample', 'Spanish Fork', 'Costa Vida - Spanish Fork', '597 E 1000 N, Spanish Fork, UT 84660', 'draft')
on conflict (id) do nothing;

-- The ordering/price source is specifically the 1200 N University, Provo branch.
update public.catalog_sources
set location_id = 'costa-vida-provo-n-university'
where id in ('costa-vida-review-order-listing', 'costa-vida-review-price-listing');

create temporary table costa_vida_review_menu (
  id text primary key,
  name text not null,
  description text not null,
  category text not null,
  serving_role text not null,
  serving_role_basis text not null,
  price text not null,
  source_location text not null
) on commit drop;

insert into costa_vida_review_menu (id, name, description, category, serving_role, serving_role_basis, price, source_location)
values
  ('cv-baja-bowl', 'Baja Bowl', 'Customizable bowl; the order listing describes meat, cheese, rice, beans, and sauce, with garnishes. Protein and other selections vary.', 'Entrees', 'full_meal', 'Listed in the third-party ordering listing under Entrees.', 'Best Bites Grilled Chicken with Cilantro Lime Rice, Double Rice - No Beans, or No Rice $9.79 each; Barbacoa Beef $9.79; Chile Lime Chicken $9.79; Grilled Chicken $9.79; Grilled Steak $11.79; No Meat $8.79; Raspberry Chipotle Chicken $10.79; Sweet Pork $9.79', 'Entrees > Baja Bowl variants and Best Bites > Grilled Chicken Baja Bowl variants'),
  ('cv-grilled-steak-tacos', 'Grilled Steak Tacos', 'Grilled steak tacos with a choice of corn, flour, or gluten-friendly corn tortilla.', 'Best Bites', 'full_meal', 'Listed as a featured item in the third-party Provo pickup menu.', 'Corn Tortilla $11.99; Flour Tortilla $11.99; Gluten-friendly Corn Tortilla $11.99', 'Best Bites > Grilled Steak Tacos variants'),
  ('cv-raspberry-chipotle-chicken-salad', 'Raspberry Chipotle Chicken Salad', 'Salad with Raspberry Chipotle Chicken; tortilla choice includes corn, flour, gluten-friendly corn, or no tortilla.', 'Best Bites', 'full_meal', 'Listed as a featured item in the third-party Provo pickup menu.', 'Corn Tortilla $12.49; Flour Tortilla $12.49; Gluten-friendly Corn Tortilla $12.49; No Tortilla $12.49', 'Best Bites > Raspberry Chipotle Chicken Salad variants'),
  ('cv-sweet-pork-burrito', 'Sweet Pork Burrito', 'Customizable Sweet Pork burrito; the listing provides cilantro lime rice, double rice with no beans, and no rice configurations.', 'Best Bites', 'full_meal', 'Listed as a featured item in the third-party Provo pickup menu.', 'Cilantro Lime Rice $9.99; Double Rice - No Beans $9.99; No Rice $9.99', 'Best Bites > Sweet Pork Burrito variants'),
  ('cv-chicken-tortilla-soup', 'Chicken Tortilla Soup', 'Soup listing describes chicken broth, grilled chicken, rice, cotija, tortilla strips, guacamole, and pico. Tortilla choice varies.', 'Entrees', 'full_meal', 'Listed in Entrees; serving-role classification needs maintainer confirmation.', 'Corn, flour, gluten-friendly corn, or no tortilla: $6.59', 'Entrees > Chicken Tortilla Soup variants'),
  ('cv-enchiladas', 'Enchiladas', 'Customizable; the order listing describes meat, cheese, sauce, rice, and a choice of beans.', 'Entrees', 'full_meal', 'Listed in Entrees; one- and two-enchilada meal formats include rice and beans.', 'A la carte $2.99; one-enchilada meal $7.79; two-enchilada meal $8.99', 'Entrees > Enchiladas variants'),
  ('cv-nachos', 'Nachos', 'Customizable; the order listing describes meat, queso, beans, sour cream, pico, and guacamole.', 'Entrees', 'full_meal', 'Listed in Entrees; small and regular formats are listed.', 'Small $8.99; Regular $10.49', 'Entrees > Nachos variants'),
  ('cv-quesadillas', 'Quesadillas', 'Customizable; the order listing describes meat and cheese, served with rice and a choice of beans for the meal format.', 'Entrees', 'full_meal', 'Listed in Entrees; a la carte and meal formats are listed.', 'A la carte $4.99; meal $8.99', 'Entrees > Quesadillas variants'),
  ('cv-salad', 'Salad', 'Customizable; the order listing describes meat, rice, beans, lettuce, pico, guacamole, tortilla strips, cotija, and dressing. Protein and size vary.', 'Entrees', 'full_meal', 'Listed in Entrees; small and regular formats are listed.', 'Small $8.79; Regular $10.49', 'Entrees > Salad variants'),
  ('cv-smothered-burrito', 'Smothered Burrito', 'Customizable; the order listing describes a flour tortilla with meat, cheese, rice, beans, and sauce, smothered with sauce and cheese.', 'Entrees', 'full_meal', 'Listed in Entrees.', 'No Meat $8.99; Barbacoa Beef, Chile Lime Chicken, Grilled Chicken, or Sweet Pork $9.99; Raspberry Chipotle Chicken $10.99; Grilled Steak $11.99', 'Entrees > Smothered Burrito protein variants'),
  ('cv-handheld-burrito', 'Handheld Burrito', 'The order listing describes a handheld Costa burrito. Two listed protein variants are available.', 'Entrees', 'full_meal', 'Listed in Entrees.', 'Spicy Chicken $8.49; Sweet Pork $8.49', 'Entrees > Handheld Burrito variants'),
  ('cv-taco-trio', 'Taco Trio', 'Three tacos with three 2 oz salsas; the listing allows a protein and salsa choice for each taco.', 'Entrees', 'full_meal', 'Listed in Entrees as a three-taco meal.', 'Barbacoa Beef, Chile Lime Chicken, Grilled Chicken, Raspberry Chipotle Chicken, or Sweet Pork $10.49; Grilled Steak $11.49', 'Entrees > Taco Trio protein variants'),
  ('cv-tacos', 'Tacos', 'Customizable; the order listing describes meat, cheese, lettuce, pico, rice, and a choice of beans for meal formats.', 'Entrees', 'full_meal', 'Listed in Entrees; a la carte, one-taco, and two-taco formats are listed.', 'A la carte taco $3.49; one taco meal $8.79; two tacos $9.99', 'Entrees > Tacos variants'),
  ('cv-chips-queso', 'Chips & Queso', 'House-fried tortilla chips served with queso.', 'Chips & Dips', 'side', 'Listed in Chips & Dips.', 'Small $4.09; Regular $5.59', 'Chips & Dips > Chips & Queso'),
  ('cv-chips-salsa', 'Chips & Salsa', 'House-fried tortilla chips served with a choice of salsa.', 'Chips & Dips', 'side', 'Listed in Chips & Dips.', 'Small $3.55; Regular $4.55', 'Chips & Dips > Chips & Salsa'),
  ('cv-chips-refried-beans', 'Chips & Refried Beans', 'House-fried tortilla chips served with refried beans.', 'Chips & Dips', 'side', 'Listed in Chips & Dips.', 'Small $3.55; Regular $4.55', 'Chips & Dips > Chips & Refried Beans'),
  ('cv-chips-guacamole', 'Chips & Guacamole', 'House-fried tortilla chips served with guacamole.', 'Chips & Dips', 'side', 'Listed in Chips & Dips.', 'Small $4.09; Regular $5.59', 'Chips & Dips > Chips & Guacamole'),
  ('cv-kids-quesadilla', 'Kids Quesadilla', 'Kids meal listing includes a choice of protein, rice, beans, a cinnamon tortilla, and drink; an a la carte version is listed separately.', 'Kids', 'full_meal', 'Listed in Kids; meal includes a drink and side items.', 'A la carte $1.89; meal $4.79', 'Kids > Kids Quesadilla variants'),
  ('cv-kids-enchiladas', 'Kids Enchiladas', 'Kids meal listing includes a choice of protein, rice, beans, a cinnamon tortilla, and drink; an a la carte version is listed separately.', 'Kids', 'full_meal', 'Listed in Kids; meal includes a drink and side items.', 'A la carte $1.89; meal $4.79', 'Kids > Kids Enchiladas variants'),
  ('cv-kids-tacos', 'Kids Tacos', 'Kids meal listing includes a choice of protein, rice, beans, a cinnamon tortilla, and drink; an a la carte version is listed separately.', 'Kids', 'full_meal', 'Listed in Kids; meal includes a drink and side items.', 'A la carte $2.89; meal $5.29', 'Kids > Kids Tacos variants'),
  ('cv-soft-drinks', 'Soft Drinks', 'Fountain drink sizes listed in the Provo pickup menu.', 'Beverages', 'drink', 'Listed under Beverages.', '12 oz $1.19; 22 oz $2.89; 32 oz $3.19', 'Beverages > Soft Drinks sizes'),
  ('cv-bottled-water', 'Bottled Water', 'Bottled water.', 'Beverages', 'drink', 'Listed under Beverages.', '$2.79', 'Beverages > Bottled Water'),
  ('cv-strawberry-tres-leches', 'Strawberry Tres Leches', 'Cake soaked in three-milk syrup and topped with strawberries.', 'Desserts', 'side', 'Listed under Desserts.', '$4.99', 'Desserts > Strawberry Tres Leches'),
  ('cv-mango-tres-leches', 'Mango Tres Leches', 'Cake soaked in three-milk syrup and topped with mango.', 'Desserts', 'side', 'Listed under Desserts.', '$4.99', 'Desserts > Mango Tres Leches'),
  ('cv-key-lime-pie', 'Key Lime Pie', 'The order listing describes lime custard, graham crust, whipped cream, and lime.', 'Desserts', 'side', 'Listed under Desserts.', '$4.99', 'Desserts > Key Lime Pie'),
  ('cv-sweet-cinnamon-tortilla', 'Sweet Cinnamon Tortilla', 'A 6-inch tortilla grilled with butter and cinnamon sugar.', 'Desserts', 'side', 'Listed under Desserts.', '$1.29', 'Desserts > Sweet Cinnamon Tortilla'),
  ('cv-cookie', 'Chocolate Chip Cookie', 'House-baked chocolate chip cookie.', 'Desserts', 'side', 'Listed under Desserts.', '$1.49', 'Desserts > Chocolate Chip Cookie'),
  ('cv-queso', 'Queso', 'Two- or four-ounce queso side.', 'Extras', 'side', 'Listed under Extras.', '2 oz $1.00; 4 oz $2.00', 'Extras > Queso sizes'),
  ('cv-side-meat', 'Side of Meat', 'Four-ounce serving; protein choice varies.', 'Extras', 'side', 'Listed under Extras.', 'Barbacoa Beef, Chicken, or Pork $3.99; Steak $4.99', 'Extras > Side of Meat variants'),
  ('cv-side-rice', 'Side Rice', 'Four-ounce serving of rice.', 'Extras', 'side', 'Listed under Extras.', '$1.29', 'Extras > Side Rice'),
  ('cv-side-beans', 'Side Beans', 'Three-ounce serving; black, pinto, or refried beans.', 'Extras', 'side', 'Listed under Extras.', 'Black, Pinto, or Refried Beans $1.29', 'Extras > Side Beans variants'),
  ('cv-guacamole', '4oz Guacamole', 'Four-ounce serving of guacamole.', 'Extras', 'side', 'Listed under Extras.', '$2.99', 'Extras > 4oz Guacamole'),
  ('cv-sour-cream', 'Sour Cream', 'One-ounce serving of sour cream.', 'Extras', 'side', 'Listed under Extras.', '$0.50', 'Extras > Sour Cream'),
  ('cv-side-shredded-cheese', 'Side Shredded Cheese', 'Side of shredded cheese.', 'Extras', 'side', 'Listed under Extras.', '$1.29', 'Extras > Side Shredded Cheese'),
  ('cv-side-cotija', 'Side Cotija Cheese', 'Side of cotija cheese.', 'Extras', 'side', 'Listed under Extras.', '$1.29', 'Extras > Side Cotija Cheese'),
  ('cv-side-dressing', 'Side Dressing', 'Two- or four-ounce serving; dressing choice varies.', 'Extras', 'side', 'Listed under Extras.', '2 oz $0.75; 4 oz $1.50', 'Extras > Side Dressing sizes'),
  ('cv-side-salsa', 'Side Salsa', 'Two- or four-ounce serving; salsa choice varies.', 'Extras', 'side', 'Listed under Extras.', '2 oz $0.65; 4 oz $1.30', 'Extras > Side Salsa sizes'),
  ('cv-side-sauce', 'Side Sauce', 'Four-ounce serving; sauce choice varies.', 'Extras', 'side', 'Listed under Extras.', 'Raspberry Chipotle $2.00; Red Enchilada $2.00; Roasted Green Chile $2.00; Tomatillo Cilantro $2.00', 'Extras > Side Sauce variants'),
  ('cv-extra-tortillas', 'Extra Tortillas', 'Large flour or small corn/flour tortilla options.', 'Extras', 'side', 'Listed under Extras.', 'Large flour $0.99; small corn or flour $0.50', 'Extras > Extra Tortillas variants'),
  ('cv-side-chips', 'Side Chips', 'Small or regular tin of tortilla chips.', 'Extras', 'side', 'Listed under Extras.', 'Small $0.99; Regular $1.99', 'Extras > Side Chips sizes'),
  ('cv-two-small-salad-combo', 'Two Small Salad Combo', 'Two small chicken or pork salads, two 22-ounce drinks, and chips with dip.', 'Value Meal', 'full_meal', 'Listed under Value Meal.', 'Chicken or Sweet Pork $22.00', 'Value Meal > Two Small Salad Combo variants'),
  ('cv-quesadilla-combo', 'Quesadilla Combo', 'Chicken or pork quesadilla with a 22-ounce drink and cinnamon tortilla.', 'Value Meal', 'full_meal', 'Listed under Value Meal.', 'Grilled Chicken or Sweet Pork $8.49', 'Value Meal > Quesadilla Combo variants'),
  ('cv-burrito-combo', 'Burrito Combo', 'Handheld burrito with rice, beans, cheese, a choice of Tomatillo Ranch or Salsa Roja, and a 22-ounce drink.', 'Value Meal', 'full_meal', 'Listed under Value Meal.', 'Bean & Cheese $6.00; Grilled Chicken or Sweet Pork $9.99', 'Value Meal > Burrito Combo variants'),
  ('cv-horchata', 'Horchata', 'Costa Vida describes this specialty drink as Mexican rice milk with a creamy-sweet taste and cinnamon.', 'Specialty Drinks', 'drink', 'Listed under Specialty Drinks on Costa Vida’s current menu.', 'Price not available in the Provo pickup price source checked 2026-10-26.', 'Official menu > Specialty Drinks > Horchata'),
  ('cv-limonada', 'Limonada', 'Costa Vida describes this specialty drink as lime-based, sweet, tart, and freshly squeezed daily.', 'Specialty Drinks', 'drink', 'Listed under Specialty Drinks on Costa Vida’s current menu.', 'Price not available in the Provo pickup price source checked 2026-10-26.', 'Official menu > Specialty Drinks > Limonada'),
  ('cv-strawberry-limonada', 'Strawberry Limonada', 'Costa Vida describes this limited-time specialty drink as its Limonada infused with fresh strawberries.', 'Specialty Drinks', 'drink', 'Listed as limited-time under Specialty Drinks on Costa Vida’s current menu.', 'Price not available in the Provo pickup price source checked 2026-10-26.', 'Official menu > Specialty Drinks > Strawberry Limonada'),
  ('cv-jarritos', 'Bottled Jarritos', 'Costa Vida lists bottled Jarritos among its drink offerings; flavors and branch-specific availability need confirmation.', 'Beverages', 'drink', 'Listed on Costa Vida’s current menu as a bottled drink offering.', 'Price not available in the Provo pickup price source checked 2026-10-26.', 'Official menu > All drinks > Bottled Jarritos');

insert into public.menu_items (
  id, chain_id, name, description, category, serving_role, serving_role_basis,
  price, ingredient_disclosure, availability_note, review_status, record_status
)
select id, 'costa-vida-sample', name, description, category, serving_role,
       serving_role_basis,
       case when price like 'Price not available%' then price
            else price || ' (pickup at 1200 N University, Provo; third-party price list checked 2026-10-26)' end,
       'description_only',
       'Price is scoped to the Provo 1200 N University listing only; prices and menu availability at the other Utah County locations are unverified. All item and allergen information is awaiting maintainer review.',
       'draft', 'draft'
from costa_vida_review_menu
on conflict (id) do nothing;

-- Only this Provo branch is evidenced by the third-party price/order listings.
-- Availability at all other Utah County locations is left unknown.
insert into public.menu_item_locations (
  menu_item_id, location_id, availability_status, record_status
)
select id, 'costa-vida-provo-n-university', 'available', 'draft'
from costa_vida_review_menu
where source_location not like 'Official menu >%'
on conflict (menu_item_id, location_id) do nothing;

insert into public.menu_item_locations (
  menu_item_id, location_id, availability_status, record_status
)
select id, 'costa-vida-provo-n-university', 'unknown', 'draft'
from costa_vida_review_menu
where source_location like 'Official menu >%'
on conflict (menu_item_id, location_id) do nothing;

-- Restaurant-wide statements from the official allergen page.
insert into public.catalog_evidence (id, source_id, excerpt, source_location, excerpt_unavailable, record_status)
values
  ('cv-review-evidence-gluten-air', 'costa-vida-review-allergens', 'many gluten-friendly options; cannot guarantee zero contamination due to the potential of flour in the air', 'Allergens > Wheat Gluten preparation note', false, 'draft'),
  ('cv-review-evidence-corn-tortilla-flat-grill', 'costa-vida-review-allergens', 'Includes dairy when crisped on flat grill', 'Allergen Info table > Corn Tortilla > More information', false, 'draft'),
  ('cv-review-evidence-flour-tortilla-flat-grill', 'costa-vida-review-allergens', 'Includes dairy when crisped on flat grill', 'Allergen Info table > Flour Tortilla > More information', false, 'draft'),
  ('cv-review-evidence-nut-facility', 'costa-vida-review-allergens', 'processed in facilities that package nuts', 'Allergens > Nuts note', false, 'draft'),
  ('cv-review-evidence-allergen-table', 'costa-vida-review-allergens', null, 'Allergen Info table; component rows and marked columns', true, 'draft')
on conflict (id) do nothing;

insert into public.menu_facts (
  id, chain_id, menu_item_id, fact_type, subject, statement, claim_status,
  attribution, review_status, record_status, uncertainty_notes
)
values
  ('cv-review-fact-gluten-air', 'costa-vida-sample', null, 'preparation', 'Wheat/gluten preparation',
   'Costa Vida says: "We are proud to offer many gluten-friendly options to our guests through entrée customization. While we have processes in place to reduce gluten coming in contact with your food, we cannot guarantee zero contamination due to the potential of flour in the air."',
   'stated', 'restaurant', 'draft', 'draft', 'Restaurant-level note. Do not convert to a safe/unsafe verdict; confirm current practices directly.'),
  ('cv-review-fact-nut-facility', 'costa-vida-sample', null, 'preparation', 'Nut cross-contact',
   'Costa Vida says some ingredients may be processed in facilities that package nuts or nut products.',
   'stated', 'restaurant', 'draft', 'draft', 'Restaurant-level note. This is a cross-contact disclosure, not an item-level nut conclusion.'),
  ('cv-review-fact-corn-tortilla-dairy', 'costa-vida-sample', null, 'allergen', 'Dairy - Corn Tortilla preparation',
   'Costa Vida says the Corn Tortilla includes dairy when crisped on the flat grill. The source does not say whether another preparation is available; ask restaurant staff about options.',
   'unclear', 'restaurant', 'draft', 'draft', 'Conditional preparation statement. Do not call this tortilla always dairy-free or always dairy-containing; preserve the flat-grill condition and let the diner ask staff.'),
  ('cv-review-fact-flour-tortilla-dairy', 'costa-vida-sample', null, 'allergen', 'Dairy - Flour Tortilla preparation',
   'Costa Vida says the Flour Tortilla includes dairy when crisped on the flat grill. The source does not say whether another preparation is available; ask restaurant staff about options.',
   'unclear', 'restaurant', 'draft', 'draft', 'Conditional preparation statement. Do not call this tortilla always dairy-free or always dairy-containing; preserve the flat-grill condition and let the diner ask staff.'),
  ('cv-review-fact-allergen-components', 'costa-vida-sample', null, 'other', 'Official allergen table component markers',
   'The official table marks specific allergens for named components. This record does not assert that an unmarked allergen is absent or map a component marker to every assembled menu item.',
   'stated', 'restaurant', 'draft', 'draft', 'Keep draft until each component is linked to the exact selected menu configuration; current search validation treats chain-level facts as applying broadly.')
on conflict (id) do nothing;

insert into public.menu_fact_evidence (fact_id, evidence_id)
values
  ('cv-review-fact-gluten-air', 'cv-review-evidence-gluten-air'),
  ('cv-review-fact-nut-facility', 'cv-review-evidence-nut-facility'),
  ('cv-review-fact-corn-tortilla-dairy', 'cv-review-evidence-corn-tortilla-flat-grill'),
  ('cv-review-fact-flour-tortilla-dairy', 'cv-review-evidence-flour-tortilla-flat-grill'),
  ('cv-review-fact-allergen-components', 'cv-review-evidence-allergen-table')
on conflict (fact_id, evidence_id) do nothing;

-- Explicit current component-level markers observed in Costa Vida's table.
-- All remain draft and are not conclusions about complete menu dishes.
create temporary table costa_vida_review_component_markers (
  id text primary key,
  subject text not null,
  statement text not null,
  source_location text not null,
  claim_status text not null default 'contains'
) on commit drop;

insert into costa_vida_review_component_markers (id, subject, statement, source_location, claim_status)
values
  ('barbacoa-dairy', 'Dairy - Barbacoa Beef', 'Costa Vida allergen table marks Dairy for Barbacoa Beef.', 'Allergen Info table > Barbacoa Beef > Dairy', 'contains'),
  ('black-beans-preservatives', 'Preservatives - Black Beans', 'Costa Vida allergen table marks Preservatives for Black Beans.', 'Allergen Info table > Black Beans > Preservatives', 'contains'),
  ('mango-dressing-soy', 'Soybeans - Mango Dressing', 'Costa Vida allergen table marks Soybeans for Mango Dressing.', 'Allergen Info table > Mango Dressing > Soybeans', 'contains'),
  ('mango-salsa-soy', 'Soybeans - Mango Salsa', 'Costa Vida allergen table marks Soybeans for Mango Salsa.', 'Allergen Info table > Mango Salsa > Soybeans', 'contains'),
  ('pico-soy', 'Soybeans - Pico de Gallo', 'Costa Vida allergen table marks Soybeans for Pico de Gallo.', 'Allergen Info table > Pico de Gallo > Soybeans', 'contains'),
  ('pinto-beans-preservatives', 'Preservatives - Pinto Beans', 'Costa Vida allergen table marks Preservatives for Pinto Beans.', 'Allergen Info table > Pinto Beans > Preservatives', 'contains'),
  ('queso-dairy', 'Dairy - Queso', 'Costa Vida allergen table marks Dairy for Queso.', 'Allergen Info table > Queso > Dairy', 'contains'),
  ('queso-soy', 'Soybeans - Queso', 'Costa Vida allergen table marks Soybeans for Queso.', 'Allergen Info table > Queso > Soybeans', 'contains'),
  ('red-sauce-dairy', 'Dairy - Red Enchilada Sauce', 'Costa Vida allergen table marks Dairy for Red Enchilada Sauce.', 'Allergen Info table > Red Enchilada Sauce > Dairy', 'contains'),
  ('red-sauce-soy', 'Soybeans - Red Enchilada Sauce', 'Costa Vida allergen table marks Soybeans for Red Enchilada Sauce.', 'Allergen Info table > Red Enchilada Sauce > Soybeans', 'contains'),
  ('refried-dairy', 'Dairy - Refried Beans', 'Costa Vida allergen table marks Dairy for Refried Beans.', 'Allergen Info table > Refried Beans > Dairy', 'contains'),
  ('refried-soy', 'Soybeans - Refried Beans', 'Costa Vida allergen table marks Soybeans for Refried Beans.', 'Allergen Info table > Refried Beans > Soybeans', 'contains'),
  ('green-chile-soy', 'Soybeans - Roasted Green Chile Sauce', 'Costa Vida allergen table marks Soybeans for Roasted Green Chile Sauce.', 'Allergen Info table > Roasted Green Chile Sauce > Soybeans', 'contains'),
  ('salsa-fresca-preservatives', 'Preservatives - Salsa Fresca', 'Costa Vida allergen table marks Preservatives for Salsa Fresca.', 'Allergen Info table > Salsa Fresca > Preservatives', 'contains'),
  ('salsa-roja-soy', 'Soybeans - Salsa Roja', 'Costa Vida allergen table marks Soybeans for Salsa Roja.', 'Allergen Info table > Salsa Roja > Soybeans', 'contains'),
  ('horchata-dairy', 'Dairy - Specialty Drink: Horchata', 'Costa Vida allergen table marks Dairy for Specialty Drink: Horchata.', 'Allergen Info table > Specialty Drink: Horchata > Dairy', 'contains'),
  ('sweet-pork-dairy', 'Dairy - Sweet Pork', 'Costa Vida allergen table marks Dairy for Sweet Pork.', 'Allergen Info table > Sweet Pork > Dairy', 'contains'),
  ('sweet-pork-soy', 'Soybeans - Sweet Pork', 'Costa Vida allergen table marks Soybeans for Sweet Pork.', 'Allergen Info table > Sweet Pork > Soybeans', 'contains'),
  ('shrimp-dairy', 'Dairy - Honey Butter Shrimp', 'Costa Vida allergen table marks Dairy for Honey Butter Shrimp.', 'Allergen Info table > Honey Butter Shrimp > Dairy', 'contains'),
  ('shrimp-shellfish', 'Shellfish - Honey Butter Shrimp', 'Costa Vida allergen table marks Shellfish for Honey Butter Shrimp.', 'Allergen Info table > Honey Butter Shrimp > Shellfish', 'contains'),
  ('tomatillo-cilantro-soy', 'Soybeans - Tomatillo Cilantro Sauce', 'Costa Vida allergen table marks Soybeans for Tomatillo Cilantro Sauce.', 'Allergen Info table > Tomatillo Cilantro Sauce > Soybeans', 'contains'),
  ('tomatillo-cilantro-preservatives', 'Preservatives - Tomatillo Cilantro Sauce', 'Costa Vida allergen table marks Preservatives for Tomatillo Cilantro Sauce.', 'Allergen Info table > Tomatillo Cilantro Sauce > Preservatives', 'contains'),
  ('tomatillo-ranch-dairy', 'Dairy - Tomatillo Ranch Dressing', 'Costa Vida allergen table marks Dairy for Tomatillo Ranch Dressing.', 'Allergen Info table > Tomatillo Ranch Dressing > Dairy', 'contains'),
  ('tomatillo-ranch-eggs', 'Eggs - Tomatillo Ranch Dressing', 'Costa Vida allergen table marks Eggs for Tomatillo Ranch Dressing.', 'Allergen Info table > Tomatillo Ranch Dressing > Eggs', 'contains'),
  ('tomatillo-ranch-soy', 'Soybeans - Tomatillo Ranch Dressing', 'Costa Vida allergen table marks Soybeans for Tomatillo Ranch Dressing.', 'Allergen Info table > Tomatillo Ranch Dressing > Soybeans', 'contains'),
  ('chips-soy', 'Soybeans - Tortilla Chips', 'Costa Vida allergen table marks Soybeans for Tortilla Chips.', 'Allergen Info table > Tortilla Chips > Soybeans', 'contains'),
  ('strawberry-dairy', 'Dairy - Strawberry Tres Leches', 'Costa Vida allergen table marks Dairy for Strawberry Tres Leches.', 'Allergen Info table > Strawberry Tres Leches > Dairy', 'contains'),
  ('strawberry-eggs', 'Eggs - Strawberry Tres Leches', 'Costa Vida allergen table marks Eggs for Strawberry Tres Leches.', 'Allergen Info table > Strawberry Tres Leches > Eggs', 'contains'),
  ('strawberry-wheat', 'Wheat gluten - Strawberry Tres Leches', 'Costa Vida allergen table marks Wheat Gluten for Strawberry Tres Leches.', 'Allergen Info table > Strawberry Tres Leches > Wheat Gluten', 'contains'),
  ('whole-wheat-tortilla', 'Wheat gluten - Whole Wheat Tortillas', 'Costa Vida allergen table marks Wheat Gluten for Whole Wheat Tortillas.', 'Allergen Info table > Whole Wheat Tortillas > Wheat Gluten', 'contains'),
  ('chile-verde-soy', 'Soybeans - Chile Verde', 'Costa Vida allergen table marks Soybeans for Chile Verde.', 'Allergen Info table > Chile Verde > Soybeans', 'contains'),
  ('rice-dairy', 'Dairy - Cilantro Lime Rice', 'Costa Vida allergen table marks Dairy for Cilantro Lime Rice.', 'Allergen Info table > Cilantro Lime Rice > Dairy', 'contains'),
  ('rice-soy', 'Soybeans - Cilantro Lime Rice', 'Costa Vida allergen table marks Soybeans for Cilantro Lime Rice.', 'Allergen Info table > Cilantro Lime Rice > Soybeans', 'contains'),
  ('vinaigrette-soy', 'Soybeans - Cilantro Lime Vinaigrette', 'Costa Vida allergen table marks Soybeans for Cilantro Lime Vinaigrette.', 'Allergen Info table > Cilantro Lime Vinaigrette > Soybeans', 'contains'),
  ('cookie-dairy', 'Dairy - Chocolate Chip Cookie', 'Costa Vida allergen table marks Dairy for Chocolate Chip Cookie.', 'Allergen Info table > Chocolate Chip Cookie > Dairy', 'contains'),
  ('cookie-eggs', 'Eggs - Chocolate Chip Cookie', 'Costa Vida allergen table marks Eggs for Chocolate Chip Cookie.', 'Allergen Info table > Chocolate Chip Cookie > Eggs', 'contains'),
  ('cookie-nuts', 'Nuts - Chocolate Chip Cookie', 'Costa Vida allergen table marks Nuts for Chocolate Chip Cookie.', 'Allergen Info table > Chocolate Chip Cookie > Nuts', 'contains'),
  ('cookie-wheat', 'Wheat gluten - Chocolate Chip Cookie', 'Costa Vida allergen table marks Wheat Gluten for Chocolate Chip Cookie.', 'Allergen Info table > Chocolate Chip Cookie > Wheat Gluten', 'contains'),
  ('cookie-soy', 'Soybeans - Chocolate Chip Cookie', 'Costa Vida allergen table marks Soybeans for Chocolate Chip Cookie.', 'Allergen Info table > Chocolate Chip Cookie > Soybeans', 'contains'),
  ('cinnamon-tortilla-dairy', 'Dairy - Cinnamon Sugar Tortilla', 'Costa Vida allergen table marks Dairy for Cinnamon Sugar Tortilla.', 'Allergen Info table > Cinnamon Sugar Tortilla > Dairy', 'contains'),
  ('cinnamon-tortilla-wheat', 'Wheat gluten - Cinnamon Sugar Tortilla', 'Costa Vida allergen table marks Wheat Gluten for Cinnamon Sugar Tortilla.', 'Allergen Info table > Cinnamon Sugar Tortilla > Wheat Gluten', 'contains'),
  ('flan-dairy', 'Dairy - Flan', 'Costa Vida allergen table marks Dairy for Flan.', 'Allergen Info table > Flan > Dairy', 'contains'),
  ('flan-eggs', 'Eggs - Flan', 'Costa Vida allergen table marks Eggs for Flan.', 'Allergen Info table > Flan > Eggs', 'contains'),
  ('fried-strips-soy', 'Soybeans - Fried Tortilla Strips', 'Costa Vida allergen table marks Soybeans for Fried Tortilla Strips.', 'Allergen Info table > Fried Tortilla Strips > Soybeans', 'contains'),
  ('chicken-dairy', 'Dairy - Grilled Chicken', 'Costa Vida allergen table marks Dairy for Grilled Chicken.', 'Allergen Info table > Grilled Chicken > Dairy', 'contains'),
  ('chicken-soy', 'Soybeans - Grilled Chicken', 'Costa Vida allergen table marks Soybeans for Grilled Chicken.', 'Allergen Info table > Grilled Chicken > Soybeans', 'contains'),
  ('steak-dairy', 'Dairy - Grilled Steak', 'Costa Vida allergen table marks Dairy for Grilled Steak.', 'Allergen Info table > Grilled Steak > Dairy', 'contains'),
  ('steak-soy', 'Soybeans - Grilled Steak', 'Costa Vida allergen table marks Soybeans for Grilled Steak.', 'Allergen Info table > Grilled Steak > Soybeans', 'contains'),
  ('key-lime-dairy', 'Dairy - Key Lime Pie', 'Costa Vida allergen table marks Dairy for Key Lime Pie.', 'Allergen Info table > Key Lime Pie > Dairy', 'contains'),
  ('key-lime-eggs', 'Eggs - Key Lime Pie', 'Costa Vida allergen table marks Eggs for Key Lime Pie.', 'Allergen Info table > Key Lime Pie > Eggs', 'contains'),
  ('key-lime-wheat', 'Wheat gluten - Key Lime Pie', 'Costa Vida allergen table marks Wheat Gluten for Key Lime Pie.', 'Allergen Info table > Key Lime Pie > Wheat Gluten', 'contains');

insert into public.catalog_evidence (id, source_id, excerpt, source_location, excerpt_unavailable, record_status)
select 'cv-review-evidence-component-' || id,
       'costa-vida-review-allergens',
       split_part(subject, ' - ', 1) || ' checked for ' || split_part(subject, ' - ', 2),
       source_location, false, 'draft'
from costa_vida_review_component_markers
on conflict (id) do nothing;

update public.catalog_evidence e
set excerpt = split_part(m.subject, ' - ', 1) || ' checked for ' || split_part(m.subject, ' - ', 2),
    source_location = m.source_location,
    excerpt_unavailable = false
from costa_vida_review_component_markers m
where e.id = 'cv-review-evidence-component-' || m.id;

insert into public.menu_facts (
  id, chain_id, menu_item_id, fact_type, subject, statement, claim_status,
  attribution, review_status, record_status, uncertainty_notes
)
select 'cv-review-fact-component-' || id, 'costa-vida-sample', null,
       'allergen', subject, statement, claim_status,
       'restaurant', 'draft', 'draft',
       'Component-level marker only. A blank or unmarked table cell is unknown, not evidence of absence. Map to an exact dish configuration before publication.'
from costa_vida_review_component_markers
on conflict (id) do nothing;

insert into public.menu_fact_evidence (fact_id, evidence_id)
select 'cv-review-fact-component-' || id, 'cv-review-evidence-component-' || id
from costa_vida_review_component_markers
on conflict (fact_id, evidence_id) do nothing;

-- Normalize allergen-guide rows into reusable components and keep each marker
-- attached to that component. This prevents a tortilla or protein marker from
-- being treated as a restaurant-wide or whole-dish fact.
insert into public.menu_components (id, chain_id, name, record_status)
select distinct
       'cv-component-' || lower(regexp_replace(split_part(subject, ' - ', 2), '[^a-zA-Z0-9]+', '-', 'g')),
       'costa-vida-sample', split_part(subject, ' - ', 2), 'draft'
from costa_vida_review_component_markers
on conflict (id) do nothing;

insert into public.menu_components (id, chain_id, name, record_status)
values
  ('cv-component-corn-tortilla', 'costa-vida-sample', 'Corn Tortilla', 'draft'),
  ('cv-component-flour-tortilla', 'costa-vida-sample', 'Flour Tortilla', 'draft'),
  ('cv-component-gluten-friendly-corn-tortilla', 'costa-vida-sample', 'Gluten-friendly Corn Tortilla', 'draft')
on conflict (id) do nothing;

insert into public.catalog_evidence (id, source_id, excerpt, source_location, excerpt_unavailable, record_status)
values
  ('cv-review-evidence-gluten-friendly-tortilla-menu', 'costa-vida-review-order-listing', 'Gluten-friendly Corn Tortilla', 'Provo pickup listing > tortilla choice', false, 'draft')
on conflict (id) do nothing;

insert into public.menu_facts (
  id, chain_id, component_id, fact_type, subject, statement, claim_status,
  attribution, review_status, record_status, uncertainty_notes
)
values
  ('cv-review-fact-gluten-friendly-tortilla', 'costa-vida-sample', 'cv-component-gluten-friendly-corn-tortilla',
   'customization', 'Gluten-friendly tortilla option',
   'The Provo pickup listing names this option Gluten-friendly Corn Tortilla. Costa Vida says it offers many gluten-friendly options through entrée customization, but cannot guarantee zero contamination due to the potential of flour in the air.',
   'stated', 'restaurant', 'draft', 'draft',
   'Use the Costa Vida term gluten-friendly; do not describe the option as gluten-free. The restaurant-wide flour-in-the-air warning also applies.'),
  ('cv-review-fact-gluten-friendly-tortilla-dairy', 'costa-vida-sample', 'cv-component-gluten-friendly-corn-tortilla',
   'allergen', 'Dairy - Gluten-friendly Corn Tortilla preparation',
   'Costa Vida says the Corn Tortilla includes dairy when crisped on the flat grill. The source does not say whether another preparation is available; ask restaurant staff about options.',
   'unclear', 'restaurant', 'draft', 'draft',
   'Conditional preparation statement. Do not call this tortilla always dairy-free or always dairy-containing; preserve the flat-grill condition and let the diner ask staff.')
on conflict (id) do nothing;

insert into public.menu_fact_evidence (fact_id, evidence_id)
values
  ('cv-review-fact-gluten-friendly-tortilla', 'cv-review-evidence-gluten-friendly-tortilla-menu'),
  ('cv-review-fact-gluten-friendly-tortilla', 'cv-review-evidence-gluten-air'),
  ('cv-review-fact-gluten-friendly-tortilla-dairy', 'cv-review-evidence-corn-tortilla-flat-grill')
on conflict (fact_id, evidence_id) do nothing;

update public.menu_facts f
set component_id = 'cv-component-' || lower(regexp_replace(split_part(m.subject, ' - ', 2), '[^a-zA-Z0-9]+', '-', 'g'))
from costa_vida_review_component_markers m
where f.id = 'cv-review-fact-component-' || m.id;

update public.menu_facts
set component_id = 'cv-component-corn-tortilla'
where id = 'cv-review-fact-corn-tortilla-dairy';

update public.menu_facts
set component_id = 'cv-component-flour-tortilla'
where id = 'cv-review-fact-flour-tortilla-dairy';

insert into public.menu_item_components (
  menu_item_id, component_id, chain_id, customization_group, selection_mode, record_status
)
select distinct m.id, c.id, m.chain_id,
       case
         when c.name ilike '%tortilla%' then 'tortilla'
         when c.name ilike '%sauce%' or c.name ilike '%salsa%' or c.name ilike '%dressing%' then 'sauce_or_dressing'
         when c.name ilike '%beans%' or c.name ilike '%rice%' then 'side_or_base'
         when c.name in ('Grilled Chicken', 'Grilled Steak', 'Sweet Pork', 'Barbacoa Beef', 'Honey Butter Shrimp') then 'protein'
         else 'topping_or_other'
       end,
       case
         when coalesce(m.price, '') ilike '%' || c.name || '%'
          and (coalesce(m.price, '') ~* '(;| or |, or )') then 'choice'
         else 'included'
       end,
       'draft'
from public.menu_items m
join public.menu_components c on c.chain_id = m.chain_id
where m.chain_id = 'costa-vida-sample'
  and (coalesce(m.name, '') || ' ' || coalesce(m.description, '') || ' ' || coalesce(m.price, '')) ilike '%' || c.name || '%'
on conflict (menu_item_id, component_id, customization_group)
do update set selection_mode = excluded.selection_mode, record_status = 'draft';

-- Side Rice is the Cilantro Lime Rice component from the official allergen
-- table. Its short menu description says only "rice", so the general text
-- matcher above cannot safely establish this association on its own.
insert into public.menu_item_components (
  menu_item_id, component_id, chain_id, customization_group, selection_mode, record_status
)
values (
  'cv-side-rice', 'cv-component-cilantro-lime-rice', 'costa-vida-sample',
  'side_or_base', 'included', 'draft'
)
on conflict (menu_item_id, component_id, customization_group)
do update set selection_mode = 'included', record_status = 'draft';

insert into public.menu_item_components (
  menu_item_id, component_id, chain_id, customization_group, selection_mode, record_status
)
select m.id, c.id, m.chain_id, 'tortilla', 'choice', 'draft'
from public.menu_items m
join public.menu_components c on c.id = 'cv-component-gluten-friendly-corn-tortilla'
where m.chain_id = 'costa-vida-sample'
  and (coalesce(m.name, '') || ' ' || coalesce(m.description, '') || ' ' || coalesce(m.price, '')) ilike '%gluten-friendly corn tortilla%'
on conflict (menu_item_id, component_id, customization_group)
do update set selection_mode = 'choice', record_status = 'draft';

insert into public.menu_fact_evidence (fact_id, evidence_id)
values
  ('cv-review-fact-corn-tortilla-dairy', 'cv-review-evidence-corn-tortilla-flat-grill'),
  ('cv-review-fact-flour-tortilla-dairy', 'cv-review-evidence-flour-tortilla-flat-grill')
on conflict (fact_id, evidence_id) do nothing;

-- Evidence and facts are generated for every listed catalog menu item.
insert into public.catalog_evidence (id, source_id, excerpt, source_location, excerpt_unavailable, record_status)
select 'cv-review-evidence-menu-' || id,
       case when source_location like 'Official menu >%' then 'costa-vida-review-menu' else 'costa-vida-review-order-listing' end,
       null, source_location, true, 'draft'
from costa_vida_review_menu
on conflict (id) do nothing;

-- Keep the provenance of descriptive ingredients explicit; these are menu
-- descriptions, not complete ingredient lists.
insert into public.menu_facts (
  id, chain_id, menu_item_id, fact_type, subject, statement,
  claim_status, ingredient_evidence_type, attribution,
  review_status, record_status, uncertainty_notes
)
select 'cv-review-fact-description-' || m.id, 'costa-vida-sample', m.id,
       'ingredient', 'Menu description', m.description,
       'stated', 'menu_description',
       case when m.source_location like 'Official menu >%' then 'restaurant' else 'third_party' end,
       'draft', 'draft',
       'Description-level information only. It is not a complete ingredient list; verify selected components and preparation with the restaurant.'
from costa_vida_review_menu m
on conflict (id) do nothing;

insert into public.menu_fact_evidence (fact_id, evidence_id)
select 'cv-review-fact-description-' || id, 'cv-review-evidence-menu-' || id
from costa_vida_review_menu
on conflict (fact_id, evidence_id) do nothing;

-- Preserve each menu-backed component option as a scoped customization fact.
insert into public.menu_facts (
  id, chain_id, menu_item_id, component_id, fact_type, subject, statement,
  claim_status, attribution, review_status, record_status, uncertainty_notes
)
select 'cv-review-fact-customization-' || m.menu_item_id || '-' || replace(m.component_id, 'cv-component-', ''),
       m.chain_id, m.menu_item_id, m.component_id, 'customization',
       'Menu option - ' || c.name,
       case when m.selection_mode = 'choice'
         then 'The cited menu listing presents ' || c.name || ' as a choice in the ' || m.customization_group || ' options for ' || mi.name || '.'
         else 'The cited menu or item description names ' || c.name || ' as an included component of ' || mi.name || '.'
       end,
       'stated',
       case when draftMenu.source_location like 'Official menu >%' then 'restaurant' else 'third_party' end,
       'draft', 'draft',
       'This source-backed component applies only to this menu item and linked customization group. Confirm current availability and preparation with the restaurant.'
from public.menu_item_components m
join public.menu_components c on c.id = m.component_id and c.chain_id = m.chain_id
join public.menu_items mi on mi.id = m.menu_item_id and mi.chain_id = m.chain_id
join costa_vida_review_menu draftMenu on draftMenu.id = mi.id
where m.chain_id = 'costa-vida-sample'
on conflict (id) do update
set statement = excluded.statement,
    uncertainty_notes = excluded.uncertainty_notes,
    review_status = 'draft', record_status = 'draft';

insert into public.menu_fact_evidence (fact_id, evidence_id)
select 'cv-review-fact-customization-' || m.menu_item_id || '-' || replace(m.component_id, 'cv-component-', ''),
       'cv-review-evidence-menu-' || m.menu_item_id
from public.menu_item_components m
join costa_vida_review_menu draftMenu on draftMenu.id = m.menu_item_id
where m.chain_id = 'costa-vida-sample'
on conflict (fact_id, evidence_id) do nothing;

insert into public.catalog_evidence (id, source_id, excerpt, source_location, excerpt_unavailable, record_status)
select 'cv-review-evidence-price-' || id,
       'costa-vida-review-price-listing', null,
       source_location, true, 'draft'
from costa_vida_review_menu
on conflict (id) do nothing;

insert into public.menu_facts (
  id, chain_id, menu_item_id, fact_type, subject, statement, claim_status,
  attribution, review_status, record_status, uncertainty_notes
)
select 'cv-review-fact-price-' || id, 'costa-vida-sample', id,
       'other', 'Third-party pickup price',
       'The Provo 1200 N University pickup listing reports these configuration prices: ' || price || '. The price source reports its check date as 2026-10-26.',
       'stated', 'third_party', 'draft', 'draft',
       'Price applies only to the listed Provo branch and may change. Verify the exact item and price with the restaurant before publication.'
from costa_vida_review_menu
on conflict (id) do nothing;

insert into public.menu_fact_evidence (fact_id, evidence_id)
select 'cv-review-fact-price-' || id, 'cv-review-evidence-price-' || id
from costa_vida_review_menu
on conflict (fact_id, evidence_id) do nothing;

-- Every configured finished dish is explicitly unknown until a reviewer maps
-- its selected components to the official component allergen table.
insert into public.catalog_evidence (id, source_id, excerpt, source_location, excerpt_unavailable, record_status)
select 'cv-review-evidence-unknown-' || id,
       'costa-vida-review-allergens', null,
       'Allergen Info component table; assembled configuration not established for ' || name,
       true, 'draft'
from costa_vida_review_menu
on conflict (id) do nothing;

insert into public.menu_facts (
  id, chain_id, menu_item_id, fact_type, subject, statement, claim_status,
  attribution, review_status, record_status, uncertainty_notes
)
select 'cv-review-fact-unknown-' || id, 'costa-vida-sample', id,
       'allergen', 'Dairy, eggs, fish, shellfish, peanuts, tree nuts, wheat/gluten, soybeans, and sesame',
       'The allergen status of this assembled or customizable menu item is unknown in this draft. The official guide provides component markers, and this item configuration has not been mapped to those components. Unmarked information is not treated as absence.',
       'unknown', 'maintainer_interpretation', 'draft', 'draft',
       'Do not publish as suitable for an allergen restriction until the specific components and preparation have been reviewed.'
from costa_vida_review_menu
on conflict (id) do nothing;

insert into public.menu_fact_evidence (fact_id, evidence_id)
select 'cv-review-fact-unknown-' || id, 'cv-review-evidence-unknown-' || id
from costa_vida_review_menu
on conflict (fact_id, evidence_id) do nothing;

-- Keep repeated imports safe while refreshing the exact reviewed wording.
update public.catalog_evidence
set excerpt = 'cannot guarantee zero contamination due to the potential of flour in the air',
    source_location = 'Allergens > Wheat Gluten preparation note',
    excerpt_unavailable = false
where id = 'cv-review-evidence-gluten-air';

update public.catalog_evidence
set excerpt = 'Gluten-friendly Corn Tortilla',
    source_location = 'Provo pickup listing > tortilla choice',
    excerpt_unavailable = false
where id = 'cv-review-evidence-gluten-friendly-tortilla-menu';

update public.menu_facts
set statement = 'Costa Vida says: "We are proud to offer many gluten-friendly options to our guests through entrée customization. While we have processes in place to reduce gluten coming in contact with your food, we cannot guarantee zero contamination due to the potential of flour in the air."',
    uncertainty_notes = 'Use the Costa Vida term gluten-friendly; do not describe the option as gluten-free. The restaurant-wide flour-in-the-air warning also applies.',
    review_status = 'draft', record_status = 'draft'
where id = 'cv-review-fact-gluten-air';

update public.menu_facts
set statement = 'Costa Vida says the Corn Tortilla includes dairy when crisped on the flat grill. The source does not say whether another preparation is available; diners can ask staff about options.',
    claim_status = 'unclear', component_id = 'cv-component-corn-tortilla',
    review_status = 'draft', record_status = 'draft'
where id = 'cv-review-fact-corn-tortilla-dairy';

update public.menu_facts
set statement = 'Costa Vida says the Flour Tortilla includes dairy when crisped on the flat grill. The source does not say whether another preparation is available; diners can ask staff about options.',
    claim_status = 'unclear', component_id = 'cv-component-flour-tortilla',
    review_status = 'draft', record_status = 'draft'
where id = 'cv-review-fact-flour-tortilla-dairy';

update public.menu_facts
set statement = 'The Provo pickup listing names this option Gluten-friendly Corn Tortilla. Costa Vida says it offers many gluten-friendly options through entrée customization, but cannot guarantee zero contamination due to the potential of flour in the air.',
    uncertainty_notes = 'Use the Costa Vida term gluten-friendly; do not describe the option as gluten-free. The restaurant-wide flour-in-the-air warning also applies.',
    review_status = 'draft', record_status = 'draft'
where id = 'cv-review-fact-gluten-friendly-tortilla';

update public.menu_facts
set statement = 'Costa Vida says the Corn Tortilla includes dairy when crisped on the flat grill. The source does not say whether another preparation is available; diners can ask staff about options.',
    claim_status = 'unclear', review_status = 'draft', record_status = 'draft'
where id = 'cv-review-fact-gluten-friendly-tortilla-dairy';

update public.menu_facts
set review_status = 'needs_review', record_status = 'needs_review',
    uncertainty_notes = 'Retained as a draft source overview only. Component markers are now stored on individual menu_components; do not use this generic note as a restaurant-wide fact.'
where id = 'cv-review-fact-allergen-components';

commit;
