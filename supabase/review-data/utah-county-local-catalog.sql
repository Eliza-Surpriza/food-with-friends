-- Utah County locally operated restaurant and bakery catalog expansion.
-- Adds 15 local businesses and six current menu listings per business.
-- Apply after the catalog migrations, including 20261130162000.
-- Menu sources checked 2026-12-08. Items/facts remain unreviewed; source
-- availability and menu-item availability at each location are not guarantees.
-- This script is idempotent and does not overwrite reviewer-approved status.

begin;

-- A missing item-specific allergen fact already represents unknown status.
-- Remove legacy blanket facts that applied the same unknown label to every item.
delete from public.menu_facts
where fact_type = 'allergen'
  and claim_status = 'unknown'
  and subject = 'Allergen information'
  and menu_item_id is not null
  and review_status = 'unreviewed';

create temporary table local_restaurants (
  chain_id text primary key,
  name text not null,
  cuisine_types text[] not null,
  city text not null,
  address text not null,
  menu_url text not null,
  menu_source_type text not null,
  menu_publisher text not null,
  menu_source_notes text not null
) on commit drop;

insert into local_restaurants values
('locals-provo','Locals',array['american','brunch'],'Provo','296 N University Ave, Provo, UT 84601','https://www.doordash.com/store/27803768?pickup=true&src=yp','third_party','DoorDash','Third-party ordering listing for the Provo location. Menu descriptions and availability can change; verify current ingredients and preparation with the restaurant.'),
('ambrosial-bakery','Ambrosial Bakery',array['bakery','desserts'],'Provo','275 E 300 S Unit B, Provo, UT 84606','https://www.ambrosialbakery.com/','official_menu','Ambrosial Bakery','The business posts a rotating weekly menu on Instagram; these are recurring offering types, not a claim that each is available today.'),
('bismarck-doughnuts','Bismarck Doughnuts',array['bakery','desserts'],'Orem','560 E University Pkwy, Orem, UT 84097','https://order.bismarckdoughnuts.com/','official_menu','Bismarck Doughnuts','Official Orem ordering menu. Seasonal flavors and daily selections change.'),
('good-hope-bakery','Good Hope Bakery',array['bakery','desserts'],'Springville','317 N 2000 W Suite A107, Springville, UT 84663','https://goodhopebakery.com/order-selection/','official_menu','Good Hope Bakery','Official online menu and local pickup page. The business describes this as a pickup/factory outlet; confirm pickup details before visiting.'),
('chicken-boy','Chicken Boy',array['american','chicken'],'Provo','1195 N Canyon Rd, Provo, UT 84604','https://www.chickenboy.us/menu','official_menu','Chicken Boy','Official menu. It states all items are gluten-free and dairy-free; confirm other allergens and preparation directly.'),
('roots-place','Root''s Place Burgers & More',array['american','burgers'],'American Fork','66 N West State Street, American Fork, UT 84003','https://rootsburgersandmore.com/menu/','official_menu','Root''s Place Burgers & More','Official American Fork menu; burger builds and availability can change.'),
('el-sarten','El Sarten',array['mexican','american'],'Provo','2265 W 620 N, Provo, UT 84601','https://www.elsartens.com/menu?menu=dinner-menu','official_menu','El Sarten','Official dinner menu. Its labels apply only to dishes specifically marked; confirm current ingredients and preparation.'),
('pizzeria-712','Pizzeria 712',array['italian','pizza'],'Orem','320 S State St #185, Orem, UT 84058','https://www.pizzeria712.com/menu','official_menu','Pizzeria 712','Official Orem menu with item descriptions and dietary markers. A gluten-free modification marker does not establish cross-contact safety.'),
('taste-117','Taste 117',array['cafe','desserts'],'Provo','117 N University Ave, Provo, UT 84601','https://havetaste.myshopify.com/pages/taste-provo-menu','official_menu','Taste 117','Official Provo cafe menu. The business states that its kitchen processes gluten, nuts, and dairy.'),
('savory-thai','Savory Thai',array['thai','asian'],'Orem','182 W Center St, Orem, UT 84057','https://www.savorythaiutah.com/dinner-menu','official_menu','Savory Thai','Official menu says food is cooked to order and gluten-free and vegan options are offered; confirm dish-specific ingredients and sauces.'),
('elevated-grounds','Elevated Grounds Coffee & Espresso',array['cafe','breakfast'],'Lindon','333 S 520 W #190, Lindon, UT 84042','https://order.online/store/elevated-grounds-coffee-%26-espresso-lindon-1096609','third_party','Order Online','Current local ordering listing. The business website separately advertises gluten-free and vegan breakfast/lunch options; this listing is not the restaurant allergen guide.'),
('vegan-sun','Vegan Sun',array['vietnamese','vegan','asian'],'Provo','225 W Center St, Provo, UT 84601','https://order.online/en/store/vegan-sun-center-st-892566','third_party','Order Online','Current Provo ordering listing. Vegan does not mean free of soy, sesame, nuts, or other allergens.'),
('black-sheep-cafe','Black Sheep Cafe',array['native_american','southwestern'],'Provo','19 N University Ave, Provo, UT 84601','https://www.blacksheepcafe.com/menus/dinner','official_menu','Black Sheep Cafe','Official Provo dinner menu. Dietary markers apply only to dishes carrying the marker; notify staff about allergies.'),
('communal','Communal',array['american','farm_to_table'],'Provo','102 N University Ave, Provo, UT 84601','https://www.communalrestaurant.com/menu','official_menu','Communal','Official Provo menu; selections rotate. This entry covers its Utah County location.'),
('mozz-sourdough-pizza','MOZZ Sourdough Pizza',array['pizza','italian'],'Provo','145 N University Ave, Provo, UT 84601','https://www.mozzartisanpizza.com/provo','official_menu','MOZZ Sourdough Pizza','Official Provo menu includes item-level ingredient and allergen indicators. It also lists other Utah locations; this catalog entry is Provo.')
on conflict (chain_id) do update set
  name = excluded.name,
  cuisine_types = excluded.cuisine_types;

create temporary table local_menu_items (
  item_id text primary key,
  chain_id text not null,
  name text not null,
  description text,
  category text not null,
  serving_role text not null,
  source_location text not null,
  evidence_excerpt text not null,
  ingredient_disclosure text not null default 'description_only'
) on commit drop;

insert into local_menu_items values
-- Locals: current dish names are reported by a Utah gluten-free dining guide;
-- the restaurant's weekly menu should be checked before ordering.
('ut-local-locals-sweet-chili-chicken-waffles','locals-provo','Sweet Chili Chicken and Waffles','A chicken-and-waffles dish listed among the restaurant''s popular gluten-free dishes.','Brunch','full_meal','Popular Gluten-Free Dishes','Sweet chili chicken and waffles','description_only'),
('ut-local-locals-breakfast-sandwich','locals-provo','Breakfast Sandwich','Breakfast sandwich offering reported for the brunch menu; exact build varies.','Brunch','full_meal','About Locals','Breakfast sandwiches','description_only'),
('ut-local-locals-cinnamon-roll','locals-provo','Cinnamon Roll','Cinnamon roll offering reported for the brunch menu; confirm current availability.','Bakery','snack','About Locals','Cinnamon rolls','description_only'),
('ut-local-locals-breakfast-tacos','locals-provo','Breakfast Tacos','Potato, cheese, bacon, tomato, onion, eggs, arugula, avocado, cilantro, and tomatillo sauce.','Breakfast','full_meal','Menu > Breakfast Tacos','Potato, cheese, bacon, tomato, onion, eggs, arugula, avocado, cilantro and tomatillo sauce','description_only'),
('ut-local-locals-breakfast-fries','locals-provo','Breakfast Fries','Fries topped with cheese, bacon, scallions, buffalo sauce, pico de gallo, and a fried egg.','Breakfast','full_meal','Menu > Breakfast Fries','A shareable portion of crispy fries, cheese, bacon, scallions, buffalo sauce, pico de gallo, and a fried egg','description_only'),
('ut-local-locals-bacon-pancakes-eggs','locals-provo','Bacon, Lil Pancakes, and Eggs','Two slices of bacon, two small pancakes, and two fried eggs.','Breakfast','full_meal','Menu > Bacon, lil pancakes and eggs','Two slices of bacon, two lil pancakes, and two fried eggs','description_only'),
-- Ambrosial: the official site names these recurring offering types and says
-- its full weekly menu is posted separately on Instagram.
('ut-local-ambrosial-cinnamon-roll','ambrosial-bakery','Cinnamon Roll','The bakery describes a hot cinnamon roll with frosting; weekly availability varies.','Bakery','snack','Home > Visit','hot cinnamon roll with gooey frosting','description_only'),
('ut-local-ambrosial-custom-cake','ambrosial-bakery','Custom Cake','Made-to-order cakes for occasions; contact the bakery for current flavors and allergen details.','Cakes','snack','Home > Cakes','Cakes for birthdays, weddings, or other occasions','description_only'),
('ut-local-ambrosial-weekly-treat','ambrosial-bakery','Weekly Rotating Treat','Rotating bakery treat; check the bakery''s current weekly menu for the item and ingredients.','Treats','snack','Home > Treats','rotating menu and constant new creations','not_stated'),
('ut-local-ambrosial-flaky-pastry','ambrosial-bakery','Flaky Pastry','Pastry offering named by the bakery; specific varieties rotate and should be checked on its weekly menu.','Pastries','snack','Home > Visit','flakey pastry','not_stated'),
('ut-local-ambrosial-cookie','ambrosial-bakery','Cookie','Cookie offerings are mentioned by the bakery; flavors and availability rotate.','Cookies','snack','Home > Best Bakery, Cookies, and cupcakes','Bakery, Cookies, and cupcakes','not_stated'),
('ut-local-ambrosial-cupcake','ambrosial-bakery','Cupcake','Cupcake offerings are mentioned by the bakery; flavors and availability rotate.','Cupcakes','snack','Home > Best Bakery, Cookies, and cupcakes','Bakery, Cookies, and cupcakes','not_stated'),
-- Bismarck Doughnuts: the official live Orem menu describes these items and
-- labels its raised doughnuts gluten-free; other allergens are not inferred.
('ut-local-bismarck-chocolate-ring','bismarck-doughnuts','Chocolate Ring','Raised doughnut topped with house-made chocolate glaze.','Classics','snack','Classics > Chocolate Ring','Fluffy raised doughnut topped with our house made chocolate glaze','description_only'),
('ut-local-bismarck-maple-bacon-ring','bismarck-doughnuts','Maple Bacon Ring','Vanilla raised doughnut with maple glaze and bacon.','Classics','snack','Classics > Maple Bacon Ring','Soft vanilla raised doughnut dipped in our house made maple glaze then topped with bacon','description_only'),
('ut-local-bismarck-lemon-ring','bismarck-doughnuts','Lemon Ring','Raised doughnut dipped in lemon glaze.','Classics','snack','Classics > Lemon Ring','Dipped in house made lemon glaze made with real lemon juice','description_only'),
('ut-local-bismarck-vanilla-ring','bismarck-doughnuts','Vanilla Ring','Soft raised doughnut dipped in house-made vanilla bean glaze.','Classics','snack','Classics > Vanilla Ring','Soft pillowy raised doughnut, fried till golden brown and dipped in our house made vanilla bean glaze','description_only'),
('ut-local-bismarck-cinnamon-sugar-ring','bismarck-doughnuts','Cinnamon Sugar Ring','Raised doughnut tossed in Saigon cinnamon sugar.','Classics','snack','Classics > Cinnamon Sugar Ring','Soft and light raised doughnut hand tossed in Saigon Cinnamon sugar','description_only'),
('ut-local-bismarck-strawberry-ring','bismarck-doughnuts','Strawberry Ring','Raised doughnut coated in strawberry glaze made with purÃ©ed strawberries and powdered sugar.','Classics','snack','Classics > Strawberry Ring','Soft raised doughnut coated in our strawberry glaze made from fresh purÃ©ed strawberries and blended together with powdered sugar and buttermilk','description_only'),
-- Good Hope Bakery: official ordering page lists current treats; Brownie is
-- identified by the bakery as dairy-free. Other allergens remain unconfirmed.
('ut-local-goodhope-chocolate-chip-cookie','good-hope-bakery','Chocolate Chip Cookie','Individually sold or packaged chocolate chip cookie; see the bakery for current nutrition details.','Cookies','snack','Order Selection > Chocolate Chip','Chocolate Chip','description_only'),
('ut-local-goodhope-smores-cookie','good-hope-bakery','Sâ€™mores Cookie','Individually sold or packaged Sâ€™mores cookie.','Cookies','snack','Order Selection > Sâ€™mores','Sâ€™mores','description_only'),
('ut-local-goodhope-brownie','good-hope-bakery','Brownie (Dairy Free)','Bakery-listed dairy-free brownie; check the linked source for current ingredient and nutrition details.','Brownies','snack','Order Selection > Brownie (Dairy Free)','Brownie (Dairy Free)','description_only'),
('ut-local-goodhope-snickerdoodle','good-hope-bakery','GF Snickerdoodle','The bakery lists this cookie as gluten-free.','Cookies','snack','Order Selection > GF Snickerdoodle','GF Snickerdoodle','description_only'),
('ut-local-goodhope-sugar-cookie','good-hope-bakery','GF Sugar Cookie','The bakery lists this cookie as gluten-free.','Cookies','snack','Order Selection > GF Sugar Cookie','GF Sugar Cookie','description_only'),
('ut-local-goodhope-pumpkin-chocolate-chip','good-hope-bakery','Pumpkin Chocolate Chip','Pumpkin chocolate chip cookie listed on the bakery''s order page.','Cookies','snack','Order Selection > Pumpkin Chocolate Chip','Pumpkin Chocolate Chip','description_only'),
-- Chicken Boy: the restaurant menu states all items are gluten-free and dairy-free.
('ut-local-chickenboy-two-tender','chicken-boy','2 Piece Chicken Tender','Two tenders with two sauces and a small coleslaw.','Tenders','full_meal','Tenders > 2 Piece Chicken Tender','2 tenders, 2 sauces, small coleslaw','description_only'),
('ut-local-chickenboy-fried-chicken-taco','chicken-boy','1 Fried Chicken Taco','Tender, gluten-free flour tortilla, sauce, coleslaw, and pickled onions.','Tacos','full_meal','Tacos > 1 Fried Chicken Taco','1 tender, GF flour tortilla, choice of sauce, coleslaw, pickled onions','description_only'),
('ut-local-chickenboy-french-fries','chicken-boy','French Fries','Par-fried potatoes, deep-fried in tallow.','Sides','side','Sides > French Fries','Par-fried potatoes. Deep fried in tallow','description_only'),
('ut-local-chickenboy-three-tender','chicken-boy','3 Piece Chicken Tender','Three tenders with two sauces and a small coleslaw.','Tenders','full_meal','Tenders > 3 Piece Chicken Tender','3 tenders, 2 sauces, small coleslaw','description_only'),
('ut-local-chickenboy-four-tender','chicken-boy','4 Piece Chicken Tender','Four tenders with three sauces and a small coleslaw.','Tenders','full_meal','Tenders > 4 Piece Chicken Tender','4 tenders, 3 sauces, small coleslaw','description_only'),
('ut-local-chickenboy-two-tacos','chicken-boy','2 Fried Chicken Tacos','Two tenders in gluten-free flour tortillas, with choice of two sauces, coleslaw, and pickled onions.','Tacos','full_meal','Tacos > 2 Fried Chicken Tacos','2 tender, GF flour tortilla, choice of 2 sauces, coleslaw, pickled onions','description_only'),
-- Root's Place: official menu descriptions from the American Fork location.
('ut-local-roots-classic-burger','roots-place','Classic Burger','Seven-ounce chuck patty with lettuce, ketchup, mustard, red onions, tomato, and pickles; toppings can be customized.','Burgers','full_meal','Burgers > Classic Burger','7 Ounce Patty, Lettuce, Ketchup, Mustard, Red Onions, Tomato, Pickles','description_only'),
('ut-local-roots-birria-burger','roots-place','Birria Burger','Seven-ounce patty with slow-cooked birria, Chihuahua cheese, white onions, cilantro, and consommÃ©.','Burgers','full_meal','Burgers > Birria Burger','7 Ounce Patty, Slow Cooked Birria, Chihuahua Cheese, White Onions, Cilantro, Consome To Dip','description_only'),
('ut-local-roots-diablo-burger','roots-place','Diablo Burger','Seven-ounce patty with pepper guacamole, spicy ketchup, lettuce, tomato, red onions, and jalapeÃ±o rings.','Burgers','full_meal','Burgers > Diablo Burger','7 Ounce Patty, 4 Pepper Guacamole, Spicy Ketchup, Lettuce, Tomato, Red Onions, Jalapeno Rings','description_only'),
('ut-local-roots-3x-burger','roots-place','3X Burger','Two seven-ounce patties with smoked beef brisket, cheddar, lettuce, sweet heat preserves, and barbecue sauce.','Burgers','full_meal','Burgers > 3X Burger','2- 7 Ounce Patties, Smoked Beef Brisket, Cheddar Cheese, Lettuce, Sweet Heat Preserves, BBQ Sauce','description_only'),
('ut-local-roots-farm-burger','roots-place','Farm Burger','Seven-ounce patty with smoked bacon, chicken tender, cheddar, vegetables, fry sauce, and ranch.','Burgers','full_meal','Burgers > Farm Burger','7 Ounce Patty, Smoked Bacon, Chicken Tender, Cheddar Cheese, Lettuce, Tomato, Red Onions, Tangy Fry Sauce, House Made Ranch','description_only'),
('ut-local-roots-hangover-burger','roots-place','Hangover Burger','Seven-ounce patty with breakfast potatoes, smoked bacon, cheddar, over-easy egg, and spicy ketchup.','Burgers','full_meal','Burgers > Hangover Burger','7 Ounce Patty, Breakfast Potatoes, Smoked Bacon, Cheddar Cheese, Over Easy Egg, Spicy Ketchup','description_only'),
-- El Sarten: official dinner-menu listings. The peanut marking on the steak is
-- captured separately below as an item-specific contains fact.
('ut-local-elsarten-peanut-steak','el-sarten','Peanut Crusted Steak','Steak served with steamed vegetables; menu marks the dish for peanuts.','Mains','full_meal','Mains > Peanut crusted steak','Peanut crusted steak served with steamed vegetables; menu marks Peanuts','description_only'),
('ut-local-elsarten-tofu-skewers','el-sarten','Tofu Skewers','Grilled tofu skewers marinated with soy and sesame, served with seasonal roasted vegetables.','Mains','full_meal','Mains > Tofu skewers','Grilled tofu skewers, marinated in soy and sesame with seasonal roast vegetables','description_only'),
('ut-local-elsarten-tuna-sashimi','el-sarten','Tuna Sashimi','Seared fresh tuna with fresh herbs and chili.','Appetizers','side','Appetizers > Tuna sashimi','Seared fresh tuna, fresh herbs, and a touch of chili','description_only'),
('ut-local-elsarten-handmade-ravioli','el-sarten','Hand-made Ravioli','Hand-made ravioli filled with a blend of cheeses in basil pesto sauce.','Mains','full_meal','Mains > Hand-made ravioli','Artisanal hand-made ravioli, filled with a blend of cheeses in a basil pesto sauce','description_only'),
('ut-local-elsarten-fish-of-day','el-sarten','Fish of the Day','Fresh catch paired with asparagus and cream of sweet potato; menu indicates fish and shellfish.','Mains','full_meal','Mains > Fish of the day','Fresh catch of the day paired with asparagus & a cream of sweet potato','description_only'),
('ut-local-elsarten-sticky-date','el-sarten','Sticky Date and Ice Cream','Served with vanilla ice cream, toffee sauce, and peanut crumble.','Desserts','snack','Desserts > Sticky date & ice cream','Served with vanilla ice cream, toffee sauce & a peanut crumble','description_only'),
-- Pizzeria 712: official menu descriptions. Dietary markers are not generalized
-- to other dishes or to preparation conditions.
('ut-local-pizzeria712-margherita','pizzeria-712','Margherita Pizza','Tomato sauce, mozzarella, basil, olive oil, and Maldon salt.','Pizza','full_meal','Pizza > Margherita Pizza','Tomato sauce, mozzarella, basil, olive oil, maldon salt','description_only'),
('ut-local-pizzeria712-fennel-salad','pizzeria-712','Fennel Salad','Mixed greens, blood orange, pistachio, and honey balsamic vinaigrette; menu marks contains nuts.','Greens','full_meal','Greens > Fennel Salad','Mixed greens, blood orange, pisatchio, honey balsamic vinaigrette; Contains Nuts','description_only'),
('ut-local-pizzeria712-three-little-pigs','pizzeria-712','Three Little Pigs Pizza','Tomato sauce, mozzarella, house sausage, bacon, and Canadian bacon.','Pizza','full_meal','Pizza > Three Little Pigs Pizza','Tomato sauce, mozzarella, house sausage, bacon, Canadian bacon','description_only'),
('ut-local-pizzeria712-bianca-bread','pizzeria-712','Bianca Bread','Bread with rosemary, parmesan, truffle oil, olive oil, and balsamic.','A Little Something','side','A Little Something > Bianca Bread','Rosemary, parmesan, truffle oil, olive oil & balsamic','description_only'),
('ut-local-pizzeria712-meatballs','pizzeria-712','Meatballs','House-made meatballs with marinara, parmesan, and house bread.','A Little Something','side','A Little Something > Meatballs','House-made meatballs, marinara, parmesan and house bread','description_only'),
('ut-local-pizzeria712-braised-short-rib','pizzeria-712','Braised Beef Short Rib','Short rib with Anson Mills polenta, jus, horseradish crÃ¨me, and green onion.','Entrees','full_meal','Entrees > Braised Beef Short Rib','Anson Mills polenta, slow braised short rib, jus, horseradish creme, green onion','description_only'),
-- Taste 117: official Provo cafe menu; the whole kitchen processes gluten, nuts, dairy.
('ut-local-taste117-croque-monsieur','taste-117','Croque Monsieur','Prosciutto, bÃ©chamel, and GruyÃ¨re; served with a green side salad and seasonal soup.','Savory','full_meal','Savory > Croque Monsieur','Prosciutto ham, bechamel sauce, gruyere, fired in the oven; accompanied by a fresh green side salad and cup of seasonal soup','description_only'),
('ut-local-taste117-seasonal-soup','taste-117','Seasonal Soup','House-made soup; ask the server for the current selection.','Savory','side','Savory > Seasonal Soup','Made in house. Ask server for details.','not_stated'),
('ut-local-taste117-molten-cake','taste-117','Molten Cake','Made-to-order chocolate cake; raspberry or passion fruit vinegar drizzle is available on request.','Sweet','snack','Sweet > Molten Cake','Made to order, featuring Taste Artisan Chocolate; raspberry or passion fruit vinegar drizzle upon request','description_only'),
('ut-local-taste117-spanakopita','taste-117','Spanakopita','Grilled sandwich with spinach, feta, and gruyere; served with side salad and seasonal soup.','Savory','full_meal','Savory > Spanakopita','Grilled sandwich with spinach, feta, and gruyere. Accompanied by a fresh green side salad and cup of seasonal soup','description_only'),
('ut-local-taste117-turkey-prosciutto-sandwich','taste-117','Turkey Prosciutto Sandwich','Turkey, prosciutto, brie, and fig dressing on house-made focaccia; served with side salad and soup.','Savory','full_meal','Savory > Turkey Prosciutto Sandwich','Turkey, prosciutto, brie, and fig dressing served on house-made focaccia','description_only'),
('ut-local-taste117-chocolate-mousse','taste-117','Chocolate Mousse','French-style mousse featuring Taste Artisan Chocolate; menu notes it contains raw eggs.','Sweet','snack','Sweet > Chocolate Mousse','Luxurious French-style mousse featuring Taste Artisan Chocolate. (*Contains raw eggs).','description_only'),
-- Savory Thai: official menu lists dish names; recipes, sauces, and changes need
-- confirmation with the restaurant even though GF and vegan options are offered.
('ut-local-savorythai-pad-thai-veg','savory-thai','Pad Thai Mixed Vegetable','Listed on the restaurant''s current dinner menu. Ask about sauce ingredients and preparation for the selected order.','Stir Fried Noodles','full_meal','Dinner Menu > Stir Fried Noodle','Pad Thai Mixed Vegetable','not_stated'),
('ut-local-savorythai-green-curry','savory-thai','Green Curry','Listed among the restaurant''s curry options; confirm protein, curry paste, and other ingredients.','Curries','full_meal','Dinner Menu > Curries','Green Curry','not_stated'),
('ut-local-savorythai-tom-kha-gai','savory-thai','Chicken Coconut Soup Pot (Tom Kha Gai)','Listed among the restaurant''s favorite entrÃ©es.','EntrÃ©es','full_meal','Dinner Menu > Our Favorite EntrÃ©es','Chicken Coconut Soup Pot (Tom Kha Gai)','not_stated'),
('ut-local-savorythai-massamon-curry','savory-thai','Massamon Curry','Listed on the restaurant''s current menu; ask about protein and ingredients.','Curries','full_meal','Dinner Menu > Curries','Massamon Curry','not_stated'),
('ut-local-savorythai-pad-siew','savory-thai','Pad Si-Ew','Listed on the restaurant''s current menu; ask about protein, sauces, and preparation.','Stir Fried Noodles','full_meal','Dinner Menu > Stir Fried Noodle','Pad Si-Ew','not_stated'),
('ut-local-savorythai-cashew-chicken','savory-thai','Cashew Chicken','Listed on the restaurant''s current menu.','EntrÃ©es','full_meal','Dinner Menu > Our Favorite EntrÃ©es','Cashew Chicken','not_stated'),
-- Elevated Grounds: current local ordering listings, cross-checked against the
-- business page, which advertises GF and vegan breakfast/lunch options.
('ut-local-elevated-bacon-egg-cheese-bagel','elevated-grounds','Bacon Egg and Cheese Bagel','Menu listing describes bacon, egg, cheddar, cream cheese, and mayonnaise.','Breakfast Sandwiches','full_meal','Breakfast Sandwiches > Bacon Egg And Cheese Bagel','Bacon, egg, cheddar, cream cheese, mayo','description_only'),
('ut-local-elevated-vegetarian-frittata','elevated-grounds','Vegetarian Frittata','Vegetarian breakfast frittata listed by the Lindon ordering menu; check the restaurant for ingredients.','Frittatas','full_meal','Frittatas > Vegetarian Frittata','Vegetarian Frittata','not_stated'),
('ut-local-elevated-turkey-bacon-avocado','elevated-grounds','Turkey Bacon Avocado','Menu listing describes turkey, bacon, avocado spread, provolone, cream cheese, mayonnaise, mustard, and tomato.','Sandwiches','full_meal','Sandwiches > Turkey Bacon Avocado','Turkey, bacon, avocado spread, provolone, cream cheese, mayo, mustard, tomatoes','description_only'),
('ut-local-elevated-lotus-energy','elevated-grounds','Lotus Energy','Energy drink listed among featured beverages; ask about current flavors and ingredients.','Beverages','drink','Featured Items > Lotus Energy','Lotus Energy','not_stated'),
('ut-local-elevated-maple-bacon-three-cheese','elevated-grounds','Maple Bacon 3 Cheese','Menu item listed by the Lindon ordering service; full ingredient details are not provided in the listing.','Paninis','full_meal','Featured Items > Maple Bacon 3 Cheese','Maple Bacon 3 Cheese','not_stated'),
('ut-local-elevated-pesto-chicken','elevated-grounds','Pesto Chicken','Menu item listed by the Lindon ordering service; full ingredient details are not provided in the listing.','Paninis','full_meal','Featured Items > Pesto Chicken','Pesto Chicken','not_stated'),
-- Vegan Sun: current Provo ordering menu. Vegan items can still contain common allergens.
('ut-local-vegansun-tofu-pho','vegan-sun','Tofu PHO','Tofu noodle soup listed on the Provo menu; check broth, sauces, and preparation.','Noodle Soups','full_meal','Full Menu > Tofu PHO','Tofu PHO','not_stated'),
('ut-local-vegansun-teriyaki-banh-mi','vegan-sun','Teriyaki Banh Mi','Banh mi sandwich listed on the Provo menu; ask which bread and sauces are used.','Banh Mi Sandwiches','full_meal','Full Menu > Teriyaki Banh Mi','Teriyaki Banh Mi','not_stated'),
('ut-local-vegansun-potstickers','vegan-sun','Potstickers (4 pcs)','Four-piece potsticker appetizer listed on the Provo menu.','Appetizers','side','Full Menu > Potstickers','Potstickers (4 pcs)','not_stated'),
('ut-local-vegansun-ramen-tofu','vegan-sun','Ramen Stir-fried with Tofu','Stir-fried ramen with tofu listed on the Provo menu.','Stir-fried Ramen','full_meal','Full Menu > N8. Ramen Stir-fried w/ Tofu','N8. Ramen Stir-fried w/ Tofu','not_stated'),
('ut-local-vegansun-teriyaki-rice','vegan-sun','Teriyaki Rice','Teriyaki rice dish listed on the Provo menu.','Rice Plates','full_meal','Full Menu > R10. Teriyaki Rice','R10. Teriyaki Rice','not_stated'),
('ut-local-vegansun-lemongrass-tofu-rolls','vegan-sun','Lemongrass Tofu Rolls (2 pcs)','Two-piece lemongrass tofu roll appetizer listed on the Provo menu.','Appetizers','side','Full Menu > A11. Lemongrass Tofu Rolls','A11. Lemongrass Tofu Rolls (2 pcs)','not_stated'),
-- Black Sheep Cafe: official Provo dinner menu. Items marked GF on its live menu
-- retain that source marker; it is not treated as an allergy guarantee.
('ut-local-blacksheep-black-sheep-salad','black-sheep-cafe','Black Sheep Salad','Local greens, dried cranberries, candied pecans, Cotija, and cactus pear vinaigrette; menu marks GF.','Salads','full_meal','Soups, Stews, Salads > Black Sheep Salad','Local greens, sweet onion, dried cranberries, candied pecans, and cotija, drizzled with house-made cactus pear vinaigrette; GF','description_only'),
('ut-local-blacksheep-pozole','black-sheep-cafe','Pozole','Red chile broth, braised pork, hominy, purple cabbage, and choice of bread.','Soups, Stews, Salads','full_meal','Soups, Stews, Salads > Pozole','Fire-roasted red chili, braised pork, hominy, purple cabbage, and choice of bread','description_only'),
('ut-local-blacksheep-hog-jowl-tacos','black-sheep-cafe','Hog Jowl Tacos','Braised hog jowl in blue corn tortillas with slaw, cheeses, cilantro-lime rice, and pinto beans; menu marks GF*.','Dinner Entrees','full_meal','Dinner Entrees > Hog Jowl Tacos','Braised hog jowl in blue corn tortillas with slaw, cheeses, cilantro-lime rice, and pinto beans; GF*','description_only'),
('ut-local-blacksheep-hog-jowl-nachos','black-sheep-cafe','Hog Jowl Nachos','Corn tortilla chips, red chili queso, pinto beans, braised hog jowl, jalapeÃ±o, radish, green onion, crema, cotija, and salsa ranchero.','Small Plates','side','Small Plates > Hog Jowl Nachos','House-made corn tortilla chips, red chili queso, pinto beans, braised hog jowl, jalapeno, radish, green onion, crema, Cotija, and salsa ranchero','description_only'),
('ut-local-blacksheep-blues-fire-shrimp','black-sheep-cafe','Blueâ€™s Fire Shrimp','Blue corn cheddar grits, chipotle butter sauce, shrimp, bacon, pico, and cotija.','Small Plates','side','Small Plates > Blueâ€™s Fire Shrimp','Blue corn Cheddar grits, chipotle butter sauce, shrimp, bacon, pico, and Cotija','description_only'),
('ut-local-blacksheep-green-chili-goat-cheese-queso','black-sheep-cafe','Green Chili Goat Cheese Queso','Green chili sauce with melted goat cheese.','Small Plates','side','Small Plates > Green Chili Goat Cheese Queso','Green chili sauce with melted goat cheese','description_only'),
-- Communal: current official Provo menu; dishes and ingredients rotate.
('ut-local-communal-falafel-waffle','communal','Falafel Waffle','Waffle with zhoug, garlic hummus, cucumber-tomato salad, almond dukkah, pickled shallot, and tahini.','Breakfast','full_meal','Brunch > Falafel Waffle','zhoug, garlic hummus, cucumber tomato salad, marcona almond dukkah, pickled shallot, and tahini sauce','description_only'),
('ut-local-communal-korean-fried-chicken','communal','Korean Fried Chicken Sandwich','Sandwich with kimchi cabbage slaw, gochujang sauce, and marinated cucumber.','Lunch','full_meal','Lunch > Korean Fried Chicken Sandwich','kimchi cabbage slaw, gochujang sauce, marinated cucumber','description_only'),
('ut-local-communal-wild-mushroom-mafaldine','communal','Wild Mushroom Mafaldine','Mafaldine with roasted mushroom cream, caramelized onion purÃ©e, crispy shallot, and micro arugula.','Dinner Mains','full_meal','Dinner > Wild mushroom mafaldine','roasted mushroom cream, caramelized onion puree, crispy shallot, micro arugula','description_only'),
('ut-local-communal-coconut-breakfast-bowl','communal','Coconut Breakfast Bowl','Frozen coconut lime base, chocolate hazelnut sauce, pistachio cream, and micro flowers.','Breakfast','full_meal','Breakfast > Coconut breakfast bowl','Frozen coconut lime base, chocolate hazelnut sauce, pistachio cream, micro flowers','description_only'),
('ut-local-communal-tiramisu-french-toast','communal','Tiramisu French Toast','House-made brioche with mascarpone and espresso syrup.','Breakfast','full_meal','Breakfast > Tiramisu french toast','house made brioche, mascarpone, espresso syrup','description_only'),
('ut-local-communal-breakfast-burrito','communal','Breakfast Burrito','House-made chorizo, egg, crispy potatoes, bean purÃ©e, aji verde, and Oaxaca cheese.','Breakfast','full_meal','Breakfast > Breakfast burrito','house-made chorizo, egg, crispy potatoes, bean puree, aji verde, oaxaca','description_only'),
-- MOZZ: official Provo menu. Explicit source allergen indicators are captured
-- below for these pizzas; the Vegan Za is not treated as free of other allergens.
('ut-local-mozz-margherita','mozz-sourdough-pizza','Margherita','Tomato sauce, mozzarella, Parmigiano, basil, and extra-virgin olive oil; menu marks dairy and wheat.','Artisan Pizza','full_meal','Artisan Pizza > Margherita','Tomato Sauce, Mozzarella, Parmigiano, Basil, Extra Virgin Olive Oil; Contains Dairy; Contains Wheat','description_only'),
('ut-local-mozz-vegan-za','mozz-sourdough-pizza','Vegan Za','Tomato sauce, garlic confit, arugula, crimini mushroom, red onion, balsamic reduction, and olive oil; menu marks vegan.','Artisan Pizza','full_meal','Artisan Pizza > Vegan Za','Tomato Sauce, Garlic Confit, Arugula, Crimini Mushroom, Red Onion, Balsamic Reduction, Extra Virgin Olive Oil; Vegan','description_only'),
('ut-local-mozz-mediterranean-salad','mozz-sourdough-pizza','Entree Mediterranean Salad','Mixed lettuces, focaccia croutons, sun-dried tomato, olives, feta, and creamy Italian dressing; menu marks dairy, gluten, and egg.','Salad','full_meal','Salad > Entree Mediterranean Salad','Mixed Lettuces, House Made Focaccia Crouton, Sun-Dried Tomato, Castelvetrano Green Olive, Feta Cheese and House Made Creamy Italian Dressing; Allergens: Dairy, Gluten, Egg','description_only'),
('ut-local-mozz-pepperoni','mozz-sourdough-pizza','Pepperoni Pizza','Tomato sauce, mozzarella, pepperoni, and oregano; menu marks dairy and wheat.','Artisan Pizza','full_meal','Artisan Pizza > Pepperoni','Tomato Sauce, Mozzarella, Pepperoni, Oregano; Contains Dairy; Contains Wheat','description_only'),
('ut-local-mozz-sausage-mushroom','mozz-sourdough-pizza','Sausage Mushroom Pizza','Tomato sauce, mozzarella, crimini mushroom, and Italian sausage; menu marks dairy and wheat.','Artisan Pizza','full_meal','Artisan Pizza > Sausage Mushroom','Tomato Sauce, Mozzarella, Crimini Mushroom, Italian Sausage; Contains Dairy; Contains Wheat','description_only'),
('ut-local-mozz-chicken-pesto','mozz-sourdough-pizza','Chicken Pesto Pizza','Mozzarella, pesto, chicken, Pecorino Romano, and sun-dried tomatoes; menu marks dairy and wheat.','Artisan Pizza','full_meal','Artisan Pizza > Chicken Pesto Pizza','Mozzarella, Pesto, Chicken, Pecorino Romano, Sun Dried Tomatoes; Contains Dairy; Contains Wheat','description_only');

insert into public.restaurant_chains (id, name, cuisine_types, record_status)
select chain_id, name, cuisine_types, 'published' from local_restaurants
on conflict (id) do update set name = excluded.name,
  cuisine_types = excluded.cuisine_types, record_status = 'published', updated_at = now();

insert into public.restaurant_locations (id, chain_id, city, location_name, address, record_status)
select chain_id || '-utah-county', chain_id, city, name, address, 'published'
from local_restaurants
on conflict (id) do update set city = excluded.city,
  location_name = excluded.location_name, address = excluded.address,
  record_status = 'published', updated_at = now();

insert into public.catalog_sources
  (id, chain_id, url, source_type, publisher, title, last_checked_on,
   source_status, record_status, notes)
select chain_id || '-local-menu-source', chain_id, menu_url, menu_source_type,
  menu_publisher, 'Utah County menu', date '2026-12-08', 'available', 'published',
  menu_source_notes
from local_restaurants
on conflict (id) do update set url = excluded.url, source_type = excluded.source_type,
  publisher = excluded.publisher, title = excluded.title,
  last_checked_on = excluded.last_checked_on, source_status = excluded.source_status,
  record_status = 'published', notes = excluded.notes, updated_at = now();

insert into public.menu_items
  (id, chain_id, name, description, category, serving_role, serving_role_basis,
   ingredient_disclosure, availability_note, review_status, record_status)
select i.item_id, i.chain_id, i.name, i.description, i.category, i.serving_role,
  'Listed in the linked menu source under the recorded category.',
  i.ingredient_disclosure,
  'Menu and location availability can change. Check the restaurant''s current menu and confirm ingredients, preparation, and availability before ordering.',
  'unreviewed', 'published'
from local_menu_items i
on conflict (id) do update set name = excluded.name, description = excluded.description,
  category = excluded.category, serving_role = excluded.serving_role,
  serving_role_basis = excluded.serving_role_basis,
  ingredient_disclosure = excluded.ingredient_disclosure,
  availability_note = excluded.availability_note,
  review_status = case when public.menu_items.review_status = 'reviewed' then 'reviewed' else excluded.review_status end,
  record_status = 'published', updated_at = now();

insert into public.menu_item_locations (menu_item_id, location_id, availability_status, record_status)
select i.item_id, i.chain_id || '-utah-county', 'unknown', 'published'
from local_menu_items i
on conflict (menu_item_id, location_id) do update set
  availability_status = 'unknown', record_status = 'published';

insert into public.catalog_evidence
  (id, source_id, excerpt, source_location, excerpt_unavailable, record_status)
select i.item_id || '-menu-evidence', i.chain_id || '-local-menu-source',
  i.evidence_excerpt, i.source_location, false, 'published'
from local_menu_items i
on conflict (id) do update set source_id = excluded.source_id,
  excerpt = excluded.excerpt, source_location = excluded.source_location,
  excerpt_unavailable = false, record_status = 'published';

-- Give every imported menu item an item-specific, evidence-backed menu
-- description fact. The search loader requires this link before it will
-- consider an item; this records what the source says without claiming the
-- item is free of any allergen.
insert into public.menu_facts
  (id, chain_id, menu_item_id, fact_type, subject, statement, claim_status,
   ingredient_evidence_type, attribution, review_status, record_status, uncertainty_notes)
select i.item_id || '-menu-description', i.chain_id, i.item_id,
  'ingredient', 'Menu description', i.name || ': ' || i.evidence_excerpt, 'stated',
  'menu_description',
  case when r.menu_source_type in ('official_menu', 'official_restaurant_page', 'official_nutrition_allergen_information')
    then 'restaurant' else 'third_party' end,
  'unreviewed', 'published',
  'Source excerpt records the menu listing; it is not a complete ingredient list or an allergen-free claim.'
from local_menu_items i
join local_restaurants r on r.chain_id = i.chain_id
on conflict (id) do update set
  subject = excluded.subject,
  statement = excluded.statement,
  claim_status = excluded.claim_status,
  ingredient_evidence_type = excluded.ingredient_evidence_type,
  attribution = excluded.attribution,
  review_status = case when public.menu_facts.review_status = 'reviewed' then 'reviewed' else excluded.review_status end,
  record_status = 'published',
  uncertainty_notes = excluded.uncertainty_notes,
  updated_at = now();

insert into public.menu_fact_evidence (fact_id, evidence_id)
select i.item_id || '-menu-description', i.item_id || '-menu-evidence'
from local_menu_items i
on conflict do nothing;

-- Ingredient-based contains observations follow the user's catalog rule:
-- infer only when the menu description directly names the allergen or a clear
-- ingredient source. These are interpretations, not restaurant guarantees.
insert into public.menu_facts
  (id, chain_id, menu_item_id, fact_type, subject, statement, claim_status,
   ingredient_evidence_type, attribution, review_status, record_status, uncertainty_notes)
values
('ut-local-locals-breakfast-tacos-contains-dairy','locals-provo','ut-local-locals-breakfast-tacos','allergen','Dairy','The menu description names cheese.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from the named menu ingredient; verify current recipe and preparation.'),
('ut-local-locals-breakfast-tacos-contains-eggs','locals-provo','ut-local-locals-breakfast-tacos','allergen','Eggs','The menu description names eggs.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from the named menu ingredient; verify current recipe and preparation.'),
('ut-local-locals-breakfast-fries-contains-dairy','locals-provo','ut-local-locals-breakfast-fries','allergen','Dairy','The menu description names cheese.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from the named menu ingredient; verify current recipe and preparation.'),
('ut-local-locals-breakfast-fries-contains-eggs','locals-provo','ut-local-locals-breakfast-fries','allergen','Eggs','The menu description names a fried egg.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from the named menu ingredient; verify current recipe and preparation.'),
('ut-local-roots-farm-burger-contains-dairy','roots-place','ut-local-roots-farm-burger','allergen','Dairy','The menu description names cheddar cheese and ranch.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from named menu ingredients; verify current recipe and preparation.'),
('ut-local-roots-hangover-burger-contains-dairy','roots-place','ut-local-roots-hangover-burger','allergen','Dairy','The menu description names cheddar cheese.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from the named menu ingredient; verify current recipe and preparation.'),
('ut-local-roots-hangover-burger-contains-eggs','roots-place','ut-local-roots-hangover-burger','allergen','Eggs','The menu description names an over-easy egg.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from the named menu ingredient; verify current recipe and preparation.'),
('ut-local-elsarten-handmade-ravioli-contains-dairy','el-sarten','ut-local-elsarten-handmade-ravioli','allergen','Dairy','The menu description names a filling made with cheeses.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from named menu ingredients; verify current recipe and preparation.'),
('ut-local-elsarten-fish-of-day-contains-dairy','el-sarten','ut-local-elsarten-fish-of-day','allergen','Dairy','The menu description names cream of sweet potato.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from the named menu ingredient; verify current recipe and preparation.'),
('ut-local-elsarten-sticky-date-contains-dairy','el-sarten','ut-local-elsarten-sticky-date','allergen','Dairy','The menu description names vanilla ice cream.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from the named menu ingredient; verify current recipe and preparation.'),
('ut-local-elsarten-sticky-date-contains-peanuts','el-sarten','ut-local-elsarten-sticky-date','allergen','Peanuts','The menu description names peanut crumble.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from the named menu ingredient; verify current recipe and preparation.'),
('ut-local-pizzeria712-bianca-bread-contains-dairy','pizzeria-712','ut-local-pizzeria712-bianca-bread','allergen','Dairy','The menu description names parmesan.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from the named menu ingredient; verify current recipe and preparation.'),
('ut-local-pizzeria712-bianca-bread-contains-wheat','pizzeria-712','ut-local-pizzeria712-bianca-bread','allergen','Wheat','The menu item is bread; wheat is inferred from this item name.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from the item name; verify flour and preparation with the restaurant.'),
('ut-local-pizzeria712-meatballs-contains-dairy','pizzeria-712','ut-local-pizzeria712-meatballs','allergen','Dairy','The menu description names parmesan.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from the named menu ingredient; verify current recipe and preparation.'),
('ut-local-pizzeria712-meatballs-contains-wheat','pizzeria-712','ut-local-pizzeria712-meatballs','allergen','Wheat','The menu description names house bread.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from the named menu ingredient; verify current recipe and preparation.'),
('ut-local-taste117-spanakopita-contains-dairy','taste-117','ut-local-taste117-spanakopita','allergen','Dairy','The menu description names feta and gruyere.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from named menu ingredients; verify current recipe and preparation.'),
('ut-local-taste117-turkey-prosciutto-contains-dairy','taste-117','ut-local-taste117-turkey-prosciutto-sandwich','allergen','Dairy','The menu description names brie.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from the named menu ingredient; verify current recipe and preparation.'),
('ut-local-taste117-turkey-prosciutto-contains-wheat','taste-117','ut-local-taste117-turkey-prosciutto-sandwich','allergen','Wheat','The menu description names focaccia.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from the named bread; verify flour and preparation with the restaurant.'),
('ut-local-taste117-chocolate-mousse-contains-eggs','taste-117','ut-local-taste117-chocolate-mousse','allergen','Eggs','The restaurant menu says this item contains raw eggs.','contains','menu_description','restaurant','unreviewed','published','Restaurant menu disclosure; verify current recipe and preparation.'),
('ut-local-savorythai-cashew-chicken-contains-tree-nuts','savory-thai','ut-local-savorythai-cashew-chicken','allergen','Tree nuts','The menu item name identifies cashew as an ingredient.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from the menu item name; verify current recipe and preparation.'),
('ut-local-blacksheep-blues-fire-shrimp-contains-shellfish','black-sheep-cafe','ut-local-blacksheep-blues-fire-shrimp','allergen','Shellfish','The menu description names shrimp.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from the named menu ingredient; verify current recipe and preparation.'),
('ut-local-blacksheep-blues-fire-shrimp-contains-dairy','black-sheep-cafe','ut-local-blacksheep-blues-fire-shrimp','allergen','Dairy','The menu description names cheddar grits, butter sauce, and cotija.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from named menu ingredients; verify current recipe and preparation.'),
('ut-local-blacksheep-goat-cheese-contains-dairy','black-sheep-cafe','ut-local-blacksheep-green-chili-goat-cheese-queso','allergen','Dairy','The menu description names goat cheese.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from the named menu ingredient; verify current recipe and preparation.'),
('ut-local-communal-coconut-bowl-contains-tree-nuts','communal','ut-local-communal-coconut-breakfast-bowl','allergen','Tree nuts','The menu description names hazelnut and pistachio.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from named menu ingredients; verify current recipe and preparation.'),
('ut-local-communal-tiramisu-toast-contains-dairy','communal','ut-local-communal-tiramisu-french-toast','allergen','Dairy','The menu description names mascarpone.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from the named menu ingredient; verify current recipe and preparation.'),
('ut-local-communal-tiramisu-toast-contains-wheat','communal','ut-local-communal-tiramisu-french-toast','allergen','Wheat','The menu description names brioche.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from the named bread; verify flour and preparation with the restaurant.'),
('ut-local-mozz-pepperoni-contains-dairy','mozz-sourdough-pizza','ut-local-mozz-pepperoni','allergen','Dairy','The restaurant menu labels this item as containing dairy.','contains','menu_description','restaurant','unreviewed','published','Source marker applies to the listed menu item; verify current recipe and preparation.'),
('ut-local-mozz-pepperoni-contains-wheat','mozz-sourdough-pizza','ut-local-mozz-pepperoni','allergen','Wheat','The restaurant menu labels this item as containing wheat.','contains','menu_description','restaurant','unreviewed','published','Source marker applies to the listed menu item; verify current recipe and preparation.'),
('ut-local-mozz-sausage-mushroom-contains-dairy','mozz-sourdough-pizza','ut-local-mozz-sausage-mushroom','allergen','Dairy','The restaurant menu labels this item as containing dairy.','contains','menu_description','restaurant','unreviewed','published','Source marker applies to the listed menu item; verify current recipe and preparation.'),
('ut-local-mozz-sausage-mushroom-contains-wheat','mozz-sourdough-pizza','ut-local-mozz-sausage-mushroom','allergen','Wheat','The restaurant menu labels this item as containing wheat.','contains','menu_description','restaurant','unreviewed','published','Source marker applies to the listed menu item; verify current recipe and preparation.'),
('ut-local-mozz-chicken-pesto-contains-dairy','mozz-sourdough-pizza','ut-local-mozz-chicken-pesto','allergen','Dairy','The restaurant menu labels this item as containing dairy.','contains','menu_description','restaurant','unreviewed','published','Source marker applies to the listed menu item; verify current recipe and preparation.'),
('ut-local-mozz-chicken-pesto-contains-wheat','mozz-sourdough-pizza','ut-local-mozz-chicken-pesto','allergen','Wheat','The restaurant menu labels this item as containing wheat.','contains','menu_description','restaurant','unreviewed','published','Source marker applies to the listed menu item; verify current recipe and preparation.'),
('ut-local-pizzeria712-fennel-salad-contains-tree-nuts','pizzeria-712','ut-local-pizzeria712-fennel-salad','allergen','Tree nuts','The menu labels this salad as containing nuts and lists pistachio.','contains','menu_description','restaurant','unreviewed','published','Menu marker and listed ingredient apply to this item; verify current recipe and preparation.'),
('ut-local-pizzeria712-three-little-pigs-contains-dairy','pizzeria-712','ut-local-pizzeria712-three-little-pigs','allergen','Dairy','The menu description names mozzarella.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from the named menu ingredient; verify current recipe and preparation.'),
('ut-local-pizzeria712-three-little-pigs-contains-wheat','pizzeria-712','ut-local-pizzeria712-three-little-pigs','allergen','Wheat','Pizza is typically made with wheat dough; the menu does not publish the crust ingredients.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from the menu item type, not a complete ingredient disclosure; confirm crust ingredients.')
on conflict (id) do update set
  subject = excluded.subject, statement = excluded.statement,
  claim_status = excluded.claim_status,
  ingredient_evidence_type = excluded.ingredient_evidence_type,
  attribution = excluded.attribution,
  review_status = case when public.menu_facts.review_status = 'reviewed' then 'reviewed' else excluded.review_status end,
  record_status = 'published', uncertainty_notes = excluded.uncertainty_notes,
  updated_at = now();

insert into public.menu_fact_evidence (fact_id, evidence_id)
select f.id, f.menu_item_id || '-menu-evidence'
from public.menu_facts f
where f.id like 'ut-local-%-contains-%'
  and f.menu_item_id in (select item_id from local_menu_items)
on conflict do nothing;

-- Carry forward explicit menu labels and narrowly supported ingredient-based
-- contains observations. Do not infer a negative allergen claim from silence.
insert into public.menu_facts
  (id, chain_id, menu_item_id, fact_type, subject, statement, claim_status,
   ingredient_evidence_type, attribution, review_status, record_status, uncertainty_notes)
values
('ut-local-elsarten-peanut-steak-contains-peanuts','el-sarten','ut-local-elsarten-peanut-steak','allergen','Peanuts','The restaurant menu marks this item for peanuts.','contains',null,'restaurant','unreviewed','published','Source marker applies to the listed menu item; verify current recipe and preparation.'),
('ut-local-pizzeria712-margherita-contains-dairy','pizzeria-712','ut-local-pizzeria712-margherita','allergen','Dairy','The menu description names mozzarella.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from the named menu ingredient; verify current recipe and preparation.'),
('ut-local-pizzeria712-margherita-contains-wheat','pizzeria-712','ut-local-pizzeria712-margherita','allergen','Wheat','Pizza is typically made with wheat dough; the menu does not publish the crust ingredients.','contains','menu_description','maintainer_interpretation','unreviewed','published','Inference from the menu item type, not a complete ingredient disclosure; confirm crust ingredients.'),
('ut-local-mozz-margherita-contains-dairy','mozz-sourdough-pizza','ut-local-mozz-margherita','allergen','Dairy','The restaurant menu labels this item as containing dairy.','contains',null,'restaurant','unreviewed','published','Source marker applies to the listed menu item; verify current recipe and preparation.'),
('ut-local-mozz-margherita-contains-wheat','mozz-sourdough-pizza','ut-local-mozz-margherita','allergen','Wheat','The restaurant menu labels this item as containing wheat.','contains',null,'restaurant','unreviewed','published','Source marker applies to the listed menu item; verify current recipe and preparation.'),
('ut-local-mozz-mediterranean-contains-dairy','mozz-sourdough-pizza','ut-local-mozz-mediterranean-salad','allergen','Dairy','The restaurant menu labels this item as containing dairy.','contains',null,'restaurant','unreviewed','published','Source marker applies to the listed menu item; verify current recipe and preparation.'),
('ut-local-mozz-mediterranean-contains-wheat','mozz-sourdough-pizza','ut-local-mozz-mediterranean-salad','allergen','Wheat','The restaurant menu labels this item as containing gluten.','contains',null,'restaurant','unreviewed','published','Source marker applies to the listed menu item; verify current recipe and preparation.'),
('ut-local-mozz-mediterranean-contains-egg','mozz-sourdough-pizza','ut-local-mozz-mediterranean-salad','allergen','Eggs','The restaurant menu labels this item as containing egg.','contains',null,'restaurant','unreviewed','published','Source marker applies to the listed menu item; verify current recipe and preparation.')
on conflict (id) do update set
  subject = excluded.subject, statement = excluded.statement,
  claim_status = excluded.claim_status,
  review_status = case when public.menu_facts.review_status = 'reviewed' then 'reviewed' else excluded.review_status end,
  record_status = 'published', uncertainty_notes = excluded.uncertainty_notes,
  updated_at = now();

insert into public.menu_fact_evidence (fact_id, evidence_id)
select f.id, f.menu_item_id || '-menu-evidence'
from public.menu_facts f
where f.id in (
  'ut-local-elsarten-peanut-steak-contains-peanuts',
  'ut-local-pizzeria712-margherita-contains-dairy',
  'ut-local-pizzeria712-margherita-contains-wheat',
  'ut-local-mozz-margherita-contains-dairy',
  'ut-local-mozz-margherita-contains-wheat',
  'ut-local-mozz-mediterranean-contains-dairy',
  'ut-local-mozz-mediterranean-contains-wheat',
  'ut-local-mozz-mediterranean-contains-egg'
)
on conflict do nothing;

-- Record business-published allergy/environment statements as restaurant-level
-- preparation notes. They are not guarantees for other allergens or cross-contact.
create temporary table local_restaurant_notes (
  chain_id text primary key,
  source_url text not null,
  source_type text not null,
  source_title text not null,
  subject text not null,
  statement text not null,
  excerpt text not null,
  source_location text not null,
  attribution text not null
) on commit drop;

insert into local_restaurant_notes values
('locals-provo','https://www.slcgf.com/locations/locals','third_party','Gluten Free SLC listing','Gluten-free kitchen information','A third-party dining guide describes Locals as a fully gluten-free restaurant with a dedicated kitchen.','fully gluten-free restaurant and dedicated kitchen','Celiac Safety Overview','third_party'),
('ambrosial-bakery','https://www.ambrosialbakery.com/','official_restaurant_page','About Ambrosial Bakery','Gluten-free menu statement','The bakery describes its offerings as 100% gluten-free.','100% gluten free','Home > Best Bakery, Cookies, and cupcakes in Utah County','restaurant'),
('bismarck-doughnuts','https://bismarckdoughnuts.com/faq/','official_restaurant_page','Bismarck Doughnuts FAQ','Gluten-free menu statement','The business says every doughnut and beignet is gluten-free; it asks customers with other allergies to contact the shop.','Every single doughnut and beignet at Bismarck is 100% gluten-free','FAQ > Gluten-free doughnuts','restaurant'),
('good-hope-bakery','https://goodhopebakery.com/','official_restaurant_page','Good Hope Bakery','Facility information','The business describes a dedicated gluten-free and nut-free facility.','Dedicated gluten-free & nut-free bakery','Home page','restaurant'),
('chicken-boy','https://www.chickenboy.us/menu','official_menu','Chicken Boy Menu','Menu allergen statement','The restaurant menu states all items are gluten-free and dairy-free. Confirm other allergens and preparation directly.','All items are GF and DF','Menu','restaurant'),
('taste-117','https://havetaste.myshopify.com/pages/taste-provo-menu','official_menu','Taste CafÃ© Menu','Shared-kitchen statement','The business states the kitchen processes gluten, nuts, and dairy.','All items made in a kitchen that processes gluten, nuts, and dairy','Menu footer','restaurant'),
('savory-thai','https://www.savorythaiutah.com/dinner-menu','official_menu','Savory Thai Dinner Menu','Customization statement','The business says food is cooked to order and gluten-free and vegan options are offered; this does not identify which exact dishes qualify.','Our menu is cooked to order ... We also offer Gluten Free and Vegan options','Menu introduction','restaurant'),
('elevated-grounds','https://www.elevatedgroundsutah.com/','official_restaurant_page','Elevated Grounds website','Menu options statement','The business advertises gluten-free and vegan breakfast and lunch items and milk substitutes; exact items and shared-preparation details require confirmation.','We also offer Gluten Free and Vegan breakfast and lunch items as well as several organic milk substitutes','Home > Welcome','restaurant');

insert into public.catalog_sources
  (id, chain_id, url, source_type, publisher, title, last_checked_on,
   source_status, record_status, notes)
select chain_id || '-local-notes-source', chain_id, source_url, source_type,
  case when attribution = 'third_party' then 'Gluten Free SLC' else r.name end,
  source_title, date '2026-12-08', 'available', 'published',
  'Source statement captured 2026-12-08. This is source-attributed restaurant/environment context, not a guarantee of item safety or cross-contact controls.'
from local_restaurant_notes n join local_restaurants r using (chain_id)
on conflict (id) do update set url = excluded.url, source_type = excluded.source_type,
  publisher = excluded.publisher, title = excluded.title,
  last_checked_on = excluded.last_checked_on, source_status = excluded.source_status,
  record_status = 'published', notes = excluded.notes, updated_at = now();

insert into public.catalog_evidence
  (id, source_id, excerpt, source_location, excerpt_unavailable, record_status)
select chain_id || '-local-note-evidence', chain_id || '-local-notes-source',
  excerpt, source_location, false, 'published'
from local_restaurant_notes
on conflict (id) do update set source_id = excluded.source_id,
  excerpt = excluded.excerpt, source_location = excluded.source_location,
  excerpt_unavailable = false, record_status = 'published';

insert into public.menu_facts
  (id, chain_id, menu_item_id, fact_type, subject, statement, claim_status,
   ingredient_evidence_type, attribution, review_status, record_status, uncertainty_notes)
select chain_id || '-local-preparation-note', chain_id, null, 'preparation',
  subject, statement, 'stated', null, attribution, 'unreviewed', 'published',
  'This source statement is not a guarantee for every allergen, item, location, or preparation condition.'
from local_restaurant_notes
on conflict (id) do update set subject = excluded.subject,
  statement = excluded.statement, attribution = excluded.attribution,
  review_status = case when public.menu_facts.review_status = 'reviewed' then 'reviewed' else excluded.review_status end,
  record_status = 'published', uncertainty_notes = excluded.uncertainty_notes, updated_at = now();

insert into public.menu_fact_evidence (fact_id, evidence_id)
select chain_id || '-local-preparation-note', chain_id || '-local-note-evidence'
from local_restaurant_notes
on conflict do nothing;

do $$
begin
  if (select count(*) from local_restaurants) <> 15 then
    raise exception 'Expected 15 Utah County local restaurant records';
  end if;
  if (select count(*) from local_menu_items) <> 90 then
    raise exception 'Expected 90 menu listings (six per restaurant)';
  end if;
  if exists (
    select chain_id from local_menu_items group by chain_id having count(*) < 6
  ) then
    raise exception 'Each restaurant must have at least six menu listings';
  end if;
end $$;

commit;
