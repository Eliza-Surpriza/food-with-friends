-- Additional standard menu entries for the Utah County chain catalog.
-- This supplements the 1-item-per-chain starter import. Names/categories are
-- transcribed from each chain's official menu page linked in catalog_sources.
-- Item-specific ingredients/allergen facts are intentionally NOT inferred from
-- a category page; absent item facts remain explicitly unknown. This is a broad
-- expansion, not a guarantee that every local, digital-only, or rotating menu
-- listing is represented. Check the cited live menu for current availability.
-- Run after 20261130211000_allow_not_listed_allergen_facts.sql and the starter
-- catalog import. Costa Vida already has its separate 47-item menu import.

begin;

create temporary table expanded_menu_names (
  chain_id text not null,
  category text not null,
  serving_role text not null check (serving_role in ('full_meal','side','snack','drink')),
  names text not null
) on commit drop;

insert into expanded_menu_names values
('chick-fil-a','Breakfast','full_meal','Chick-fil-A Chicken Biscuit|Spicy Chicken Biscuit|Chick-fil-A Chick-n-Minis|Egg White Grill|Hash Brown Scramble Burrito|Hash Brown Scramble Bowl|Chicken, Egg & Cheese Biscuit|Bacon, Egg & Cheese Biscuit|Sausage, Egg & Cheese Biscuit|Chicken, Egg & Cheese Muffin|Bacon, Egg & Cheese Muffin|Sausage, Egg & Cheese Muffin'),
('chick-fil-a','Breakfast sides','side','Hash Browns|Fruit Cup|Berry Parfait'),
('chick-fil-a','Entrees','full_meal','Chick-fil-A Chicken Sandwich|Spicy Chicken Sandwich|Deluxe Sandwich|Spicy Deluxe Sandwich|Grilled Chicken Sandwich|Chick-fil-A Nuggets|Grilled Nuggets|Chick-fil-A Chick-n-Strips|Cool Wrap'),
('chick-fil-a','Kids meals','full_meal','5 Ct Nuggets Kid’s Meal|5 Ct Grilled Nuggets Kid’s Meal|2 Ct Chick-n-Strips Kid’s Meal|Mac & Cheese Kid’s Meal'),
('chick-fil-a','Salads & soups','full_meal','Cobb Salad|Market Salad|Spicy Southwest Salad|Chicken Noodle Soup|Chicken Tortilla Soup'),
('chick-fil-a','Sides','side','Waffle Potato Fries|Mac & Cheese|Side Salad|Kale Crunch Side|Fruit Cup|Buddy Fruits Apple Sauce'),
('chick-fil-a','Treats','snack','Chocolate Chunk Cookie|Chocolate Fudge Brownie|Frosted Lemonade|Frosted Coffee|Icedream Cup|Icedream Cone'),
('chick-fil-a','Beverages','drink','Freshly-Brewed Iced Tea|Lemonade|Diet Lemonade|Sunjoy|Iced Coffee|Coffee|Soft Drinks|Milk|Apple Juice'),

('via-313','Detroit-Style Pizza','full_meal','Classic Cheese|Herbivore|Original Pepperoni|Buffalo Chicken|The Detroiter|Hawaiian|Four Cheese|Cadillac|Carnivore|Marinara|Omnivore|500|Bobo Brazil|Ambassador Bridge|Jalapeño Poppa|Triple Threat'),
('via-313','Bar-Style Pizza','full_meal','Plain|Plain with Pepperoni|MC5|Funkadelic Chicken|Supreme|Temptation|Stooges|Continental'),
('via-313','Salads','side','House Salad|Caesar Salad|Beet Salad|Arugula Salad|Antipasto Salad'),
('via-313','Appetizers','side','Cheese Bread|Meatballs with Marinara|Roasted Broccoli|Roasted Cauliflower|Roasted Artichokes|Brussels Sprouts'),
('via-313','Desserts','snack','Boston Cooler|Cinnamon Sticks|Superman Ice Cream|Hub Caps'),
('via-313','Beverages','drink','Faygo Pop|Vernors Ginger Ale|Iced Tea|Assorted Pop|Topo Chico'),

('wendys','Hamburgers','full_meal','Dave’s Single|Dave’s Double|Dave’s Triple|Baconator|Son of Baconator|Jr. Bacon Cheeseburger|Jr. Cheeseburger|Jr. Hamburger|Double Stack|Bacon Double Stack|Big Bacon Classic|Big Bacon Classic Double|Big Bacon Classic Triple'),
('wendys','Chicken & nuggets','full_meal','Classic Chicken Sandwich|Spicy Chicken Sandwich|Grilled Chicken Ranch Wrap|Crispy Chicken Sandwich|Spicy Chicken Nuggets|Chicken Nuggets|Crispy Chicken BLT'),
('wendys','Kids meals','full_meal','Kids’ 4PC Nuggets|Kids’ 4 PC. Spicy Nuggets|Kids’ Hamburger|Kids’ Cheeseburger|Kids’ 2 PC. Tenders'),
('wendys','Breakfast','full_meal','Breakfast Baconator|Sausage, Egg & Swiss Croissant|Bacon, Egg & Swiss Croissant|Honey Butter Chicken Biscuit|Sausage, Egg & Cheese Biscuit|Bacon, Egg & Cheese Biscuit|Breakfast Burrito|English Muffin Sandwich'),
('wendys','Sides','side','Natural-Cut Fries|Baked Potato|Chili|Apple Bites|Sour Cream & Chive Baked Potato|Bacon Cheese Baked Potato|Broccoli & Cheese Baked Potato'),
('wendys','Salads','full_meal','Apple Pecan Chicken Salad|Cobb Salad|Parmesan Caesar Chicken Salad'),
('wendys','Desserts & beverages','snack','Classic Chocolate Frosty|Vanilla Frosty|Chocolate Chunk Cookie|Sugar Cookie|Cinnabon Pull-Apart|Lemonade|Iced Tea|Coffee|Soft Drinks'),

('dominos','Specialty Pizzas','full_meal','Pacific Veggie|Memphis BBQ Chicken|Honolulu Hawaiian|Philly Cheese Steak|Wisconsin 6 Cheese|ExtravaganZZa|Deluxe|MeatZZa|Ultimate Pepperoni|Spinach & Feta'),
('dominos','Build-your-own pizza bases','full_meal','Hand Tossed Pizza|Handmade Pan Pizza|Crunchy Thin Crust Pizza|New York Style Pizza|Gluten Free Crust Pizza'),
('dominos','Chicken','full_meal','Hot Buffalo Wings|Honey BBQ Wings|Garlic Parmesan Wings|Plain Wings|Boneless Chicken|Specialty Chicken Classic Hot Buffalo|Specialty Chicken Sweet BBQ Bacon'),
('dominos','Pasta','full_meal','Chicken Alfredo Pasta|Italian Sausage Marinara Pasta|Build Your Own Pasta|Chicken Carbonara Pasta|Pasta Primavera'),
('dominos','Sandwiches','full_meal','Philly Cheese Steak Sandwich|Chicken Bacon Ranch Sandwich|Italian Sandwich|Chicken Parm Sandwich|Mediterranean Veggie Sandwich'),
('dominos','Breads & sides','side','Bread Twists|Parmesan Bread Bites|Stuffed Cheesy Bread|Cinnamon Bread Twists|Loaded Tots|Garden Salad|Chicken Caesar Salad'),
('dominos','Desserts','snack','Chocolate Lava Crunch Cakes|Marbled Cookie Brownie|Cinnamon Bread Twists'),
('dominos','Beverages','drink','Coca-Cola|Diet Coke|Sprite|Fanta Orange|Bottled Water'),

('mcdonalds','Breakfast','full_meal','Egg McMuffin|Sausage McMuffin|Sausage McMuffin with Egg|Bacon, Egg & Cheese Biscuit|Sausage, Egg & Cheese Biscuit|Sausage Biscuit|Bacon, Egg & Cheese McGriddles|Sausage, Egg & Cheese McGriddles|Sausage Burrito|Big Breakfast|Hotcakes|Hotcakes and Sausage|Fruit & Maple Oatmeal'),
('mcdonalds','Burgers','full_meal','Big Mac|Quarter Pounder with Cheese|Double Quarter Pounder with Cheese|Quarter Pounder with Cheese Deluxe|McDouble|Daily Double|Bacon Quarter Pounder with Cheese|Cheeseburger|Double Cheeseburger|Hamburger'),
('mcdonalds','Chicken & fish','full_meal','McCrispy|Deluxe McCrispy|Spicy McCrispy|Spicy Deluxe McCrispy|McChicken|Filet-O-Fish|Chicken McNuggets|McCrispy Strips'),
('mcdonalds','Sides','side','World Famous Fries|Apple Slices|Hash Browns'),
('mcdonalds','Kids meals','full_meal','Hamburger Happy Meal|4 Piece Chicken McNuggets Happy Meal|6 Piece Chicken McNuggets Happy Meal'),
('mcdonalds','Desserts','snack','OREO McFlurry|M&M’S McFlurry|Vanilla Cone|Chocolate Shake|Vanilla Shake|Strawberry Shake|Hot Fudge Sundae|Baked Apple Pie|Chocolate Chip Cookie'),
('mcdonalds','Beverages','drink','Premium Roast Coffee|Iced Coffee|Coca-Cola|Sprite|Dr Pepper|Fanta Orange|Sweet Tea|Unsweetened Iced Tea|Minute Maid Orange Juice|Milk|Chocolate Milk'),

('cafe-rio','Entrees','full_meal','Burrito|Salad|Enchiladas|Tacos|Tostada|Quesadilla|Nachos'),
('cafe-rio','Kids meals','full_meal','Kids Quesadilla Meal|Kids Taco Meal|Niño Quesadilla'),
('cafe-rio','Soup & sides','side','Tortilla Soup|Chips & Salsa|Chips & Guacamole|Chips & Queso'),
('cafe-rio','Desserts','snack','Tres Leches|Fresh Lime Pie'),
('cafe-rio','Beverages','drink','Fresh Limeade|Fresh Strawberry Limeade|Fresh Mango Limeade|Iced Tea'),

('in-n-out','Burgers','full_meal','Double-Double|Cheeseburger|Hamburger'),
('in-n-out','Sides','side','French Fries'),
('in-n-out','Desserts & beverages','snack','Chocolate Shake|Vanilla Shake|Strawberry Shake'),
('in-n-out','Beverages','drink','Coca-Cola|Diet Coke|7UP|Dr Pepper|Root Beer|Pink Lemonade|Iced Tea|Milk'),

('five-guys','Burgers','full_meal','Hamburger|Little Hamburger|Cheeseburger|Little Cheeseburger|Bacon Burger|Little Bacon Burger|Bacon Cheeseburger|Little Bacon Cheeseburger'),
('five-guys','Hot dogs','full_meal','Kosher Style Hot Dog|Cheese Dog|Bacon Dog|Bacon Cheese Dog'),
('five-guys','Sandwiches','full_meal','Veggie Sandwich|Cheese Veggie Sandwich|Grilled Cheese|BLT'),
('five-guys','Sides','side','Little Five Guys Style Fries|Regular Five Guys Style Fries|Large Five Guys Style Fries|Little Cajun Style Fries|Regular Cajun Style Fries|Large Cajun Style Fries'),
('five-guys','Desserts & beverages','snack','Five Guys Shake'),
('five-guys','Beverages','drink','Fountain Drink|Bottled Water'),

('red-robin','Burgers','full_meal','Royal Red Robin Burger|Bacon Cheeseburger|Whiskey River BBQ Burger|Guacamole Bacon Burger|Burnin’ Love Burger|Keep It Simple Burger|MadLove Burger|Monster Burger|Red Robin Gourmet Cheeseburger|The Impossible Cheeseburger'),
('red-robin','Chicken & sandwiches','full_meal','Crispy Chicken Sandwich|Grilled Chicken Sandwich|Crispy Chicken Tender Salad|BLTA Croissant|California Chicken Sandwich'),
('red-robin','Salads','full_meal','Simply Grilled Chicken Salad|Crispy Chicken Tender Salad|Cobb Salad|House Salad|Caesar Salad'),
('red-robin','Appetizers','side','Towering Onion Rings|Fried Pickle Nickels|Mozzarella Sticks|Pretzel Bites|Steak Fries|Sweet Potato Fries|Zucchini Fries'),
('red-robin','Kids','full_meal','Kids Cheeseburger|Kids Hamburger|Kids Corn Dog|Kids Mac & Cheese|Kids Chicken Tenders'),
('red-robin','Desserts','snack','Chocolate Fruffles|Mountain High Mudd Pie|Cinnamon Sugar Doh! Rings|Freckled Lemonade Cake'),
('red-robin','Beverages','drink','Freckled Lemonade|Soft Drinks|Iced Tea|Milkshake'),

('cafe-zupas','Soups','full_meal','Chicken Noodle Soup|Lobster Bisque|Wisconsin Cauliflower Soup|Tomato Basil Soup|Mushroom Bisque'),
('cafe-zupas','Salads','full_meal','Nuts About Berries Salad|Strawberry Harvest Salad|Southwest Protein Bowl|Mediterranean Protein Bowl|Thai Steak Salad|BBQ Chicken Salad|Chicken Caesar Salad'),
('cafe-zupas','Sandwiches','full_meal','Turkey Bacon Avocado Sandwich|Chicken Pesto Sandwich|Chipotle Chicken Avocado Sandwich|Napa Chicken Sandwich|Mushroom Melt Sandwich'),
('cafe-zupas','Sides & desserts','side','Chocolate-Dipped Strawberry|Chocolate-Dipped Coconut Macaroon|Chocolate-Dipped Oreo|Roll|Chips'),
('cafe-zupas','Beverages','drink','Fountain Drink|Lemonade|Strawberry Basil Lemonade|Cucumber Mint Limeade|Iced Tea'),

('mod-pizza','Pizzas','full_meal','Create Your Own Pizza|MOD Pizza|Maddy Pizza|Mad Dog Pizza|Caspian Pizza|Dillon James Pizza|Jasper Pizza|Lucy Sunshine Pizza|Maui Wowie Pizza|Mushy Mushroom Pizza|Caspian Pizza'),
('mod-pizza','Salads','full_meal','Create Your Own Salad|MOD Salad|Caspian Salad'),
('mod-pizza','Kids meals','full_meal','Kids Meal'),
('mod-pizza','Sides','side','Cheesy Garlic Bread|No Name Cake'),
('mod-pizza','Beverages','drink','Fountain Drink|Bottled Water|Iced Tea|Lemonade'),

('chipotle','Entrees','full_meal','Burrito|Burrito Bowl|Salad|Tacos|Quesadilla'),
('chipotle','Kids meals','full_meal','Build Your Own Kid’s Meal|Kid’s Quesadilla'),
('chipotle','Sides','side','Chips|Chips & Guacamole|Chips & Queso Blanco|Side of Guacamole|Side of Queso Blanco|Tortilla'),
('chipotle','Beverages','drink','Fountain Drink|Organic Lemonade|Organic Watermelon Limeade|Organic Berry Agua Fresca|Mexican Coca-Cola|Bottled Water'),

('qdoba','Bowls','full_meal','Create Your Own Bowl|Queso Bowl|Street Style Pulled Pork Bowl|Chicken Protein Bowl'),
('qdoba','Burritos','full_meal','Create Your Own Burrito|Queso Burrito|Grilled Chicken Burrito|Fajita Vegan Burrito'),
('qdoba','Quesadillas & nachos','full_meal','Three-Cheese Queso Quesadilla|Create Your Own Quesadilla|Chicken Quesadilla|Create Your Own Nachos'),
('qdoba','Salads & tacos','full_meal','Create Your Own Salad|Citrus Lime Shrimp Salad|Street Style Chicken Tacos|Create Your Own Tacos'),
('qdoba','Kids meals','full_meal','Kids Quesadilla|Kids Taco|Kids Nachos'),
('qdoba','Sides & desserts','side','Chips & Queso|Chips & Guacamole|Chips & Salsa|Chips|Side of Queso|Side of Guacamole|Chocolate Chunk Cookie|Brownie'),
('qdoba','Beverages','drink','Fountain Drink|Fountain Drink (Kids)|Bottled Water|Iced Tea'),

('taco-bell','Tacos','full_meal','Crunchy Taco|Soft Taco|Soft Taco Supreme|Crunchy Taco Supreme|Doritos Locos Taco|Doritos Locos Taco Supreme'),
('taco-bell','Burritos','full_meal','Bean Burrito|Burrito Supreme|Beefy 5-Layer Burrito|Cheesy Bean and Rice Burrito|Chicken Enchilada Burrito'),
('taco-bell','Specialties','full_meal','Crunchwrap Supreme|Chalupa Supreme|Mexican Pizza|Cheesy Gordita Crunch|Quesadilla|Nachos BellGrande'),
('taco-bell','Breakfast','full_meal','Breakfast Crunchwrap|Breakfast Quesadilla|Cheesy Toasted Breakfast Burrito|Hash Brown'),
('taco-bell','Sides & sweets','side','Cinnamon Twists|Cheesy Fiesta Potatoes|Black Beans|Pintos N Cheese|Chips & Nacho Cheese Sauce'),
('taco-bell','Kids & beverages','drink','Baja Blast|Pepsi|Mountain Dew|Brisk Iced Tea|Lemonade|Bottled Water'),

('panda-express','Entrees','full_meal','The Original Orange Chicken|Grilled Teriyaki Chicken|Kung Pao Chicken|Beijing Beef|Broccoli Beef|Honey Sesame Chicken Breast|Mushroom Chicken|String Bean Chicken Breast|Black Pepper Chicken|SweetFire Chicken Breast'),
('panda-express','Bases','side','Chow Mein|Fried Rice|White Steamed Rice|Brown Steamed Rice|Super Greens'),
('panda-express','Appetizers & sides','side','Chicken Egg Roll|Veggie Spring Roll|Cream Cheese Rangoon|Apple Pie Roll'),
('panda-express','Kids meals','full_meal','Panda Cub Meal'),
('panda-express','Beverages','drink','Fountain Drink|Bottled Water|Iced Tea|Lemonade'),

('subway','Sandwiches','full_meal','Oven-Roasted Turkey Sandwich|Tuna Sandwich|Italian B.M.T. Sandwich|Meatball Marinara Sandwich|Steak & Cheese Sandwich|Rotisserie-Style Chicken Sandwich|Cold Cut Combo Sandwich|Veggie Delite Sandwich|Subway Club Sandwich|Black Forest Ham Sandwich'),
('subway','Wraps & salads','full_meal','Oven-Roasted Turkey Wrap|Tuna Wrap|Italian B.M.T. Wrap|Oven-Roasted Turkey Salad|Tuna Salad|Steak & Cheese Salad|Veggie Delite Salad'),
('subway','Breakfast','full_meal','Bacon, Egg & Cheese Sandwich|Egg & Cheese Sandwich|Steak, Egg & Cheese Sandwich|Black Forest Ham, Egg & Cheese Sandwich'),
('subway','Kids meals','full_meal','Fresh Fit for Kids Steak Sandwich|Fresh Fit for Kids 5 Meat Italian Sandwich|Fresh Fit for Kids Pizza Sub'),
('subway','Sides & snacks','side','Chips|Chocolate Chip Cookie|Double Chocolate Cookie|White Chip Macadamia Nut Cookie|Raspberry Cheesecake Cookie|Apple Slices'),
('subway','Beverages','drink','Fountain Drink|Bottled Water|Iced Tea|Lemonade'),

('jimmy-johns','Sandwiches','full_meal','The Pepe|Big John|Totally Tuna|Turkey Tom|Vito|The Veggie|J.J.B.L.T.|The J.J. Gargantuan|Club Lulu|Club Tuna|Beach Club|Bootlegger Club|Country Club|Italian Night Club|Hunter’s Club'),
('jimmy-johns','Wraps','full_meal','Chicken Caesar Wrap|Chicken Bacon Ranch Wrap|Beach Club Wrap|J.J. Gargantuan Wrap'),
('jimmy-johns','Sides','side','Jumbo Kosher Dill Pickle|Jimmy Chips|Thinny Chips|Kickin’ Ranch Chips|Regular Chips|Salt & Vinegar Chips'),
('jimmy-johns','Desserts','snack','Chocolate Chip Cookie|Oatmeal Raisin Cookie|Triple Chocolate Cookie|Brownie'),
('jimmy-johns','Beverages','drink','Coca-Cola|Diet Coke|Sprite|Bottled Water|Lemonade'),

('jersey-mikes','Cold subs','full_meal','The Original Italian|The Super Sub|The American Classic|The Veggie|The Cancro Special|The Number Four|The Number Five|The Number Seven|The Number Eight|The Number Nine|The Number Ten|The Number Thirteen|Turkey and Provolone|Club Sub|Club Supreme|Tuna Fish'),
('jersey-mikes','Hot subs','full_meal','Mike’s Famous Philly|Chipotle Cheese Steak|Big Kahuna Cheese Steak|Mike’s Chicken Philly|Buffalo Chicken Cheese Steak|Grilled Portabella Mushroom & Swiss'),
('jersey-mikes','Sides','side','Chips|Cookie|Brownie|Pickle'),
('jersey-mikes','Beverages','drink','Fountain Drink|Bottled Water|Iced Tea|Lemonade'),

('noodles-company','Noodles','full_meal','Wisconsin Mac & Cheese|Pesto Cavatappi|Japanese Pan Noodles|Pad Thai|Spaghetti & Meatballs|Penne Rosa|Zucchini Pesto with Grilled Chicken|Leanguini Lemon Parmesan|Buttered Noodles|Marinara'),
('noodles-company','Ramen','full_meal','Sesame Steak Ramen|Gochujang Carbonara Ramen|Spicy Korean Steak Ramen'),
('noodles-company','Salads & soups','full_meal','Chicken Caesar Salad|Mediterranean Chicken Salad|Chicken Noodle Soup|Garden Salad'),
('noodles-company','Kids meals','full_meal','Buttery Parmesan Noodles|Creamy Cheddar Mac|Spaghetti & Meatballs|Grilled Chicken Breast with Marinara'),
('noodles-company','Sides','side','Broccoli|Applesauce|Crispy Chicken'),
('noodles-company','Beverages','drink','Dasani Water|Milk|Organic Juice|Fountain Drink'),

('olive-garden','Appetizers','side','Fried Mozzarella|Calamari|Stuffed Ziti Fritta|Lasagna Fritta|Toasted Ravioli|Chicken & Shrimp Carbonara Fritta'),
('olive-garden','Soups & salads','side','Famous House Salad|Chicken & Gnocchi Soup|Pasta e Fagioli Soup|Minestrone Soup|Zuppa Toscana'),
('olive-garden','Classic entrees','full_meal','Spaghetti with Tomato Sauce|Spaghetti with Meat Sauce|Fettuccine Alfredo|Five Cheese Ziti al Forno|Lasagna Classico|Chicken Parmigiana|Tour of Italy|Eggplant Parmigiana|Cheese Ravioli|Ravioli Carbonara'),
('olive-garden','Chicken & seafood','full_meal','Chicken Alfredo|Chicken Scampi|Chicken Tortelloni Alfredo|Shrimp Scampi|Shrimp Alfredo|Herb-Grilled Salmon'),
('olive-garden','Kids','full_meal','Kids Cheese Ravioli|Kids Chicken Fingers|Kids Spaghetti with Meat Sauce|Kids Fettuccine Alfredo'),
('olive-garden','Desserts','snack','Tiramisu|Black Tie Mousse Cake|Strawberry Cream Cake|Warm Italian Doughnuts|Sicilian Cheesecake'),

('texas-roadhouse','Starters','side','Cactus Blossom|Fried Pickles|Rattlesnake Bites|Boneless Buffalo Wings|Cheese Fries|Grilled Shrimp'),
('texas-roadhouse','Steaks','full_meal','USDA Choice Sirloin|Dallas Filet|Filet Medallions|New York Strip|Ft. Worth Ribeye|Bone-In Ribeye|Road Kill|Steak Kabob|Porterhouse T-Bone'),
('texas-roadhouse','Ribs & combos','full_meal','Fall-Off-The-Bone Ribs|Grilled BBQ Chicken|Sirloin & Grilled Shrimp|Filet & Grilled Shrimp|Ribeye & Ribs'),
('texas-roadhouse','Chicken & country dinners','full_meal','Country Fried Chicken|Grilled Chicken|Herb Crusted Chicken|Country Fried Sirloin|Pulled Pork Dinner|Grilled Pork Chop|Smothered Chicken'),
('texas-roadhouse','Salads & sandwiches','full_meal','Grilled Chicken Salad|Chicken Caesar Salad|House Salad|Chicken Critters Salad|All-American Cheeseburger|Smokehouse Burger|Pulled Pork Sandwich'),
('texas-roadhouse','Sides','side','Fresh-Baked Bread|Buttered Corn|Green Beans|Seasoned Rice|Steak Fries|Baked Potato|Sweet Potato|Mashed Potatoes|Sauteed Mushrooms|Sauteed Onions|Steamed Broccoli|House Salad'),
('texas-roadhouse','Kids','full_meal','All-Beef Hot Dog|Jr. Chicken Tenders|Grilled Chicken|Lil’ Dillo Steak Bites|Macaroni and Cheese|Mini-Cheeseburgers'),
('texas-roadhouse','Desserts','snack','Granny’s Apple Classic|Strawberry Cheesecake|Big Ol’ Brownie|Cinnamon Bear|Margarita'),

('ihop','Pancakes & french toast','full_meal','Original Buttermilk Pancakes|Chocolate Chocolate Chip Pancakes|Strawberry Banana Pancakes|French Toast|Stuffed French Toast'),
('ihop','Breakfast','full_meal','World-Famous Pancake Combo|Breakfast Sampler|T-Bone Steak & Eggs|Colorado Omelette|Spinach & Mushroom Omelette|Big Steak Omelette|Chicken & Waffles|Classic Eggs Benedict|Breakfast Burrito|Country Fried Steak & Eggs'),
('ihop','Lunch & dinner','full_meal','Classic Cheeseburger|Bacon Avocado Ranch Burger|Philly Cheese Steak Stacker|Crispy Chicken Sandwich|Buttermilk Crispy Chicken|Tilapia|Sirloin Steak Tips'),
('ihop','Sides','side','Hash Browns|Crispy Breakfast Potatoes|Bacon Strips|Pork Sausage Links|Pork Sausage Patty|Fresh Fruit|Buttermilk Biscuit'),
('ihop','Kids','full_meal','Jr. Cupcake Pancake Combo|Jr. Chicken & Waffles|Jr. Cheeseburger|Jr. French Toast'),
('ihop','Desserts & beverages','snack','Milkshake|Ice Cream Sundae|Chocolate Cake'),
('ihop','Beverages','drink','Coffee|Iced Coffee|Hot Chocolate|Orange Juice|Lemonade|Soft Drinks'),

('dennys','Breakfast','full_meal','Build Your Own Grand Slam|All-American Slam|Moons Over My Hammy|Lumberjack Slam|Fit Slam|Double Berry Banana Pancake Slam|French Toast Slam|Country Fried Steak & Eggs|Steak & Eggs|Santa Fe Skillet'),
('dennys','Burgers & sandwiches','full_meal','Bourbon Bacon Burger|Double Cheeseburger|Classic Cheeseburger|Super Bird|Philly Cheesesteak'),
('dennys','Dinners','full_meal','Crazy Spicy Sizzlin’ Skillet|T-Bone Steak|Country-Fried Steak|Classic Chicken Tenders|Wild Alaska Salmon'),
('dennys','Sides','side','Seasoned Fries|Hash Browns|Red-Skinned Potatoes|Bacon Strips|Sausage Links|English Muffin|Fruit'),
('dennys','Kids','full_meal','Jr. Grand Slam|Jr. Cheeseburger|Jr. Chicken Tenders|Jr. Mac & Cheese'),
('dennys','Desserts','snack','Build Your Own Sundae|New York Style Cheesecake|Brownie Sundae'),
('dennys','Beverages','drink','Coffee|Hot Tea|Iced Tea|Lemonade|Soft Drinks|Milk|Juice'),

('applebees','Appetizers','side','Boneless Wings|Double Crunch Bone-In Wings|Mozzarella Sticks|Spinach & Artichoke Dip|Chicken Quesadilla|Brew Pub Pretzels & Beer Cheese Dip|Chicken Wonton Tacos'),
('applebees','Burgers & sandwiches','full_meal','Classic Cheeseburger|Whisky Bacon Burger|Bacon Cheeseburger|Classic Burger|Quesadilla Burger|Bourbon Street Mushroom Swiss Burger|Chicken Fajita Rollup|Grilled Chicken Sandwich'),
('applebees','Entrees','full_meal','Chicken Tenders Platter|Bourbon Street Chicken & Shrimp|Grilled Chicken Breast|Double-Glazed Baby Back Ribs|Fiesta Lime Chicken|Shrimp ’N Parmesan Sirloin|Three-Cheese Chicken Penne'),
('applebees','Salads','full_meal','Grilled Chicken Caesar Salad|Oriental Chicken Salad|House Salad|Crispy Chicken Tender Salad'),
('applebees','Sides','side','Garlic Mashed Potatoes|Seasoned Fries|Steamed Broccoli|Four Cheese Mac & Cheese|Rice Pilaf'),
('applebees','Kids','full_meal','Cheeseburger|Chicken Tenders|Grilled Chicken|Macaroni & Cheese|Corn Dog'),
('applebees','Desserts','snack','Triple Chocolate Meltdown|Brownie Bite|Blue Ribbon Brownie|Classic Cookie Sundae'),

('chilis','Appetizers','side','Southwestern Eggrolls|Skillet Queso|Chips & Salsa|Boneless Wings|Fried Pickles|Big Mouth Bites'),
('chilis','Burgers & sandwiches','full_meal','Oldtimer with Cheese|Big Mouth Bites|Bacon Rancher Burger|Just Bacon Burger|Alex’s Santa Fe Burger|Mushroom Swiss Burger|Crispy Chicken Sandwich|Buffalo Chicken Ranch Sandwich'),
('chilis','Fajitas & entrees','full_meal','Chicken Fajitas|Steak Fajitas|Mix & Match Fajitas|Chicken Crispers|Cajun Chicken Pasta|Cajun Shrimp Pasta|Margarita Grilled Chicken|Ancho Salmon|Classic Ribeye|Baby Back Ribs'),
('chilis','Salads','full_meal','Quesadilla Explosion Salad|Santa Fe Chicken Salad|Boneless Buffalo Chicken Salad|House Salad|Caesar Salad'),
('chilis','Sides','side','Mexican Rice|Black Beans|Loaded Mashed Potatoes|Street Corn|Fries|Corn on the Cob|Steamed Broccoli'),
('chilis','Kids','full_meal','Pepper Pals Cheeseburger Bites|Pepper Pals Crispy Chicken Crispers|Pepper Pals Grilled Chicken Bites|Pepper Pals Cheese Quesadilla|Pepper Pals Mac & Cheese'),
('chilis','Desserts','snack','Molten Chocolate Cake|Skillet Chocolate Chip Cookie|Cheesecake|Brownie Sundae'),

('raising-canes','Combos','full_meal','The Box Combo|The Caniac Combo|The 3 Finger Combo|The Sandwich Combo|The Kids Combo'),
('raising-canes','Individual items & sides','side','Chicken Finger|Crinkle-Cut Fries|Texas Toast|Coleslaw|Cane’s Sauce'),
('raising-canes','Beverages','drink','Freshly Squeezed Lemonade|Sweet Tea|Unsweet Tea|Fountain Drink|Bottled Water'),

('kfc','Chicken meals & entrees','full_meal','Original Recipe Chicken|Extra Crispy Chicken|Kentucky Fried Chicken Tenders|Famous Bowl|Chicken Pot Pie|Classic Chicken Sandwich|Spicy Chicken Sandwich|KFC Snacker|Chicken Little Sandwich'),
('kfc','Sides','side','Mashed Potatoes with Gravy|Mac & Cheese|Cole Slaw|Biscuits|Secret Recipe Fries|Sweet Kernel Corn|Green Beans'),
('kfc','Kids','full_meal','Kids Chicken Tenders Meal'),
('kfc','Desserts & beverages','snack','Chocolate Chip Cookie|Chocolate Chip Cake'),
('kfc','Beverages','drink','Pepsi|Mountain Dew|Sierra Mist|Sweet Tea|Lemonade|Bottled Water'),

('sonic','Burgers','full_meal','Sonic Cheeseburger|SuperSONIC Double Cheeseburger|Bacon Cheeseburger|Quarter Pound Double Cheeseburger'),
('sonic','Chicken & sandwiches','full_meal','Crispy Chicken Sandwich|Grilled Cheese Sandwich|Jumbo Popcorn Chicken|Chicken Slinger|Chicken Strip Dinner'),
('sonic','Hot dogs','full_meal','All-American Dog|Footlong Quarter Pound Coney|Chili Cheese Coney|Plain Hot Dog'),
('sonic','Breakfast','full_meal','SuperSONIC Breakfast Burrito|Sausage Breakfast Toaster|Bacon Breakfast Toaster|Breakfast Burrito|French Toast Sticks|Cinnasnacks'),
('sonic','Kids meals','full_meal','Hamburger Wacky Pack|Chicken Tenders Wacky Pack|Crispy Tenders Wacky Pack|Hot Dog Wacky Pack|Corn Dog Wacky Pack|Grilled Cheese Wacky Pack'),
('sonic','Sides','side','Tots|Onion Rings|Mozzarella Sticks|Cheese Tots|Chili Cheese Tots|Ched R Peppers'),
('sonic','Desserts','snack','Vanilla Cone|Sundae|Classic Shake|Master Shake|SONIC Blast'),
('sonic','Beverages','drink','Cherry Limeade|Lemonade|Slush|Ocean Water|Soft Drinks|Iced Tea|Coffee'),

('little-caesars','Pizzas','full_meal','Hot-N-Ready Classic Cheese Pizza|Hot-N-Ready Pepperoni Pizza|Detroit-Style Deep Dish Pizza|Old World Fanceroni Pepperoni Pizza|Thin Crust Pizza|Stuffed Crust Pizza|Veggie Pizza|Ultimate Supreme Pizza'),
('little-caesars','Chicken','full_meal','Crazy Puffs Pepperoni|Crazy Puffs Cheese|Oven-Roasted Caesar Wings|Oven-Roasted Buffalo Wings'),
('little-caesars','Sides','side','Crazy Bread|Italian Cheese Bread|Crazy Sauce|Caesar Salad'),
('little-caesars','Desserts','snack','Cookie Dough Brownie'),
('little-caesars','Beverages','drink','Pepsi|Mountain Dew|Bottled Water'),

('mcdonalds','Happy Meal sides','side','Go-GURT Low Fat Strawberry Yogurt'),
('via-313','Additional sides','side','Detroit Duo'),
('cafe-rio','Sides','side','Sweet Pork Barbacoa|Shredded Chicken|Shredded Beef|Cilantro Lime Rice|Pinto Beans|Black Beans'),
('mod-pizza','Sides','side','Garlic Rub|Red Sauce|Pesto|BBQ Sauce|Ranch'),
('chipotle','Kids meals','full_meal','Kids Build Your Own Meal'),
('qdoba','Breakfast','full_meal','Breakfast Burrito|Breakfast Bowl'),
('subway','Sides & snacks','side','Pretzel|Footlong Cookie'),
('raising-canes','Combos','full_meal','The Sandwich'),
('kfc','Sides','side','Chicken Nuggets|Potato Wedges');

-- Normalize the unique chain/menu names and join each chain's official starter
-- menu link. The new source row gives the expanded set a clear check date.
create temporary table expanded_items on commit drop as
select distinct on (n.chain_id, lower(trim(item_name))) n.chain_id,
  trim(item_name) as item_name,
  n.category,
  n.serving_role,
  coalesce(c.name, n.chain_id) as chain_name,
  s.url as menu_url,
  (n.chain_id || '-utah-county') as location_id,
  ('ut-exp-' || n.chain_id || '-' ||
    trim(both '-' from regexp_replace(lower(trim(item_name)), '[^a-z0-9]+', '-', 'g'))) as item_id
from expanded_menu_names n
cross join lateral unnest(string_to_array(n.names, '|')) as item_name
join public.restaurant_chains c on c.id = n.chain_id
join public.catalog_sources s on s.id = n.chain_id || '-starter-menu-source'
where trim(item_name) <> ''
  and not exists (
    select 1
    from public.menu_items existing
    where existing.chain_id = n.chain_id
      and existing.id not like ('ut-exp-' || n.chain_id || '-%')
      and regexp_replace(lower(trim(existing.name)), '[^a-z0-9]+', '', 'g')
        = regexp_replace(lower(trim(item_name)), '[^a-z0-9]+', '', 'g')
  )
order by n.chain_id, lower(trim(item_name)), n.category;

insert into public.catalog_sources
  (id, chain_id, url, source_type, publisher, title, last_checked_on, source_status, record_status, notes)
select chain_id || '-expanded-menu-source', chain_id, menu_url,
  'official_menu', chain_name, 'Official standard menu', date '2026-11-30',
  'available', 'published',
  'Broad standard menu expansion checked 2026-11-30. Identifiable limited-time promotions and custom sampler combinations are omitted. This may not enumerate every digital-only or location-specific listing. Prices and unsupported ingredient/allergen claims are not inferred.'
from (select distinct chain_id, menu_url, chain_name from expanded_items) x
on conflict (id) do update set url = excluded.url, last_checked_on = excluded.last_checked_on,
  source_status = excluded.source_status, record_status = 'published', notes = excluded.notes,
  updated_at = now();

insert into public.menu_items
  (id, chain_id, name, description, category, serving_role, serving_role_basis,
   price, ingredient_disclosure, availability_note, review_status, record_status)
select item_id, chain_id, item_name, null, category, serving_role,
  'Listed in the official menu category shown in the linked source.', null,
  'not_stated',
  'Standard chain menu listing; confirm current item availability, exact build, price, and preparation at the selected Utah County location.',
  'unreviewed', 'published'
from expanded_items
on conflict (id) do update set name = excluded.name, category = excluded.category,
  serving_role = excluded.serving_role, serving_role_basis = excluded.serving_role_basis,
  availability_note = excluded.availability_note, review_status = 'unreviewed',
  record_status = 'published', updated_at = now();

insert into public.menu_item_locations (menu_item_id, location_id, availability_status, record_status)
select e.item_id, l.id, 'unknown', 'published'
from expanded_items e join public.restaurant_locations l on l.chain_id = e.chain_id
on conflict (menu_item_id, location_id) do update set availability_status = 'unknown', record_status = 'published';

insert into public.catalog_evidence
  (id, source_id, excerpt, source_location, excerpt_unavailable, record_status)
select item_id || '-menu-evidence', chain_id || '-expanded-menu-source', null,
  category || ' > ' || item_name, true, 'published'
from expanded_items
on conflict (id) do update set source_id = excluded.source_id,
  source_location = excluded.source_location, excerpt_unavailable = true, record_status = 'published';

insert into public.catalog_evidence
  (id, source_id, excerpt, source_location, excerpt_unavailable, record_status)
select item_id || '-allergen-unknown-evidence',
  case when exists (select 1 from public.catalog_sources a where a.id = chain_id || '-starter-allergen-source')
    then chain_id || '-starter-allergen-source' else chain_id || '-expanded-menu-source' end,
  null, 'No item-specific allergen finding is captured for this menu listing.', true, 'published'
from expanded_items
on conflict (id) do update set source_id = excluded.source_id,
  source_location = excluded.source_location, excerpt_unavailable = true, record_status = 'published';

insert into public.menu_facts
  (id, chain_id, menu_item_id, fact_type, subject, statement, claim_status,
   ingredient_evidence_type, attribution, review_status, record_status, uncertainty_notes)
select item_id || '-allergen-unknown', chain_id, item_id, 'allergen',
  'Allergen information',
  'The official source linked in this catalog does not provide a captured item-specific allergen finding for this menu listing.',
  'unknown', null, 'maintainer_interpretation', 'unreviewed', 'published',
  'Unknown does not mean allergen-free. Confirm ingredients and preparation with the restaurant; chain recipes and local availability can vary.'
from expanded_items
on conflict (id) do update set statement = excluded.statement, claim_status = 'unknown',
  review_status = 'unreviewed', record_status = 'published',
  uncertainty_notes = excluded.uncertainty_notes, updated_at = now();

insert into public.menu_fact_evidence (fact_id, evidence_id)
select item_id || '-allergen-unknown', item_id || '-allergen-unknown-evidence'
from expanded_items on conflict do nothing;

insert into public.menu_fact_evidence (fact_id, evidence_id)
select item_id || '-allergen-unknown', item_id || '-menu-evidence'
from expanded_items on conflict do nothing;

do $$
begin
  if (select count(distinct chain_id) from expanded_items) <> 29 then
    raise exception 'Expected standard menu additions for all 29 starter chains';
  end if;
  if (select count(*) from expanded_items) < 300 then
    raise exception 'Expanded standard menu import unexpectedly contains fewer than 300 entries';
  end if;
end $$;

commit;
