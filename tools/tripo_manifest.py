# Tripo Studio asset manifest for Escape AFI.
# Each entry: stem -> (kit keys it replaces, size W x H x D in metres, faces, texture px, description)
# The game fits every model inside the bounding box of the kit model it replaces.
STYLE = ("Stylized cartoon 3D game asset in a bright toy-like Pixar and Roblox style, clean simple shapes, "
         "crisp well defined edges with small bevels, saturated friendly colors, sharp readable details, single isolated object, "
         "front side facing the viewer, no text, no letters, no logos, no background, no ground plane. ")

ASSETS = {
 # -- cooling and drinks
 "BeverageCooler": (["FridgeWall", "Studio1"], (2.5, 2.2, 0.9), 12000, 2048,
   "A double-door supermarket beverage cooler with glass doors, white and sky blue body, four lit shelves neatly stocked with rows of colorful soda cans and juice bottles, evenly spaced, not overlapping."),
 "IceCreamFreezer": (["Freezer"], (2.4, 0.9, 1.0), 9000, 2048,
   "A low supermarket chest freezer with a sliding glass top, white body with mint trim, filled with neat rows of colorful ice cream tubs and popsicle boxes."),
 "TallFridge": (["FridgeApp"], (0.7, 1.8, 0.7), 6000, 1024,
   "A modern single-door kitchen refrigerator, glossy pastel cream color, rounded corners, chrome handle, appliance store display model."),
 "SodaVending": (["SodaMachine"], (0.9, 1.3, 0.7), 7000, 1024,
   "A compact retro soda fountain dispenser machine on a cabinet, red and white, with three drink levers and a glowing front panel."),
 "VendingMachine": (["Vend"], (1.4, 2.4, 1.1), 9000, 2048,
   "A snack vending machine with a big glass front showing neat spiral rows of colorful snacks and drinks, cobalt blue body with rounded edges and a keypad."),
 # -- plants and trees
 "PottedMonstera": (["Plant"], (1.4, 1.9, 1.5), 9000, 2048,
   "A big lush monstera plant with large glossy split green leaves in a round terracotta and cream ceramic pot, full and healthy."),
 "PottedFicus": (["PlantTall"], (0.6, 1.75, 0.6), 7000, 1024,
   "A tall fiddle-leaf fig plant with broad glossy green leaves on a slim trunk in a white cylindrical ceramic pot."),
 "PlanterBox": (["Planter"], (1.8, 1.1, 0.9), 8000, 2048,
   "A long rectangular wooden planter box full of leafy green shrubs and small colorful flowers spilling over the edge."),
 "FlowerBedRaised": (["FlowerBed"], (2.4, 0.7, 1.2), 8000, 2048,
   "A low raised garden flower bed with a light stone border, packed with tulips and daisies in red, yellow, pink and purple among green leaves."),
 "BushRound": (["Bush", "FlowerBush"], (1.0, 0.7, 1.1), 4000, 1024,
   "A round puffy cartoon garden bush made of soft clustered green leaf clumps with a few tiny pink flowers."),
 "HedgeBox": (["Hedge"], (3.0, 1.0, 0.8), 4000, 1024,
   "A neatly trimmed rectangular boxwood hedge with soft rounded leafy surface, fresh green."),
 "TreePineToon": (["TreePine"], (3.0, 3.7, 3.2), 6000, 1024,
   "A chubby cartoon pine tree with three stacked rounded layers of deep green needles and a short brown trunk."),
 "TreeBlossomToon": (["TreeBlossom"], (2.0, 3.0, 2.0), 7000, 1024,
   "A cartoon cherry blossom tree with a round fluffy canopy of pink blossoms and a short curved brown trunk."),
 "TreeAutumnToon": (["TreeAutumn"], (2.0, 3.3, 2.0), 7000, 1024,
   "A cartoon autumn tree with a round fluffy canopy of orange and golden leaves and a short brown trunk."),
 "TreeSlimToon": (["TreeTall"], (1.2, 3.8, 1.2), 6000, 1024,
   "A tall slender cartoon poplar tree with an oval column of bright green leaf clumps and a thin brown trunk."),
 # -- supermarket
 "GondolaSnacksT": (["GondolaSnacks"], (2.4, 2.1, 1.0), 12000, 2048,
   "A double-sided supermarket gondola shelf unit, white metal with blue end caps, four shelves neatly stocked with colorful chip bags and snack boxes in tidy rows."),
 "GondolaCerealT": (["GondolaCereal"], (2.4, 2.1, 1.0), 12000, 2048,
   "A double-sided supermarket gondola shelf unit, white metal with yellow trim, four shelves neatly stocked with colorful cereal boxes standing upright in tidy rows."),
 "GondolaDrinksT": (["GondolaDrinks"], (2.4, 2.1, 1.0), 12000, 2048,
   "A double-sided supermarket gondola shelf unit, white metal with teal trim, four shelves neatly stocked with rows of water bottles, juice bottles and soda six-packs."),
 "GondolaPantryT": (["GondolaPantry"], (2.4, 2.1, 1.0), 12000, 2048,
   "A double-sided supermarket gondola shelf unit, white metal with red trim, four shelves neatly stocked with jars, canned food and pasta packs in tidy rows."),
 "GondolaHouseT": (["GondolaHouse"], (2.4, 2.1, 1.0), 12000, 2048,
   "A double-sided supermarket gondola shelf unit, white metal with purple trim, four shelves neatly stocked with detergent bottles, soap and paper towel rolls in tidy rows."),
 "ProduceStand": (["ProduceFruit", "ProduceVeg"], (2.5, 1.9, 1.3), 12000, 2048,
   "A tiered wooden supermarket produce display stand with angled crates full of apples, oranges, bananas, tomatoes, lettuce and carrots, tidy and colorful."),
 "MelonCrate": (["MelonBin"], (1.35, 1.25, 1.1), 7000, 1024,
   "A big wooden market bin crate full of green striped watermelons and yellow melons."),
 "CheckoutLane": (["Checkout"], (3.2, 1.6, 1.2), 10000, 2048,
   "A supermarket checkout counter with a black conveyor belt, a cash register with small screen, a card reader and a small candy rack, white and blue."),
 "MarketShelf": (["Shelf", "Studio42", "Studio21", "Studio22"], (3.0, 2.7, 0.55), 12000, 2048,
   "A tall wall-mounted grocery shelving unit, light wood and white metal, five shelves neatly stocked with jars, bottles, boxes and cans in tidy rows."),
 # -- shop shelving and displays
 "CafeWallShelf": (["CafeShelf"], (2.0, 2.3, 0.33), 9000, 2048,
   "A cafe wall shelf unit in warm wood with open shelves holding coffee bean bags, mugs, glass jars and a small potted plant, tidy."),
 "GiftWallShelf": (["GiftShelf"], (2.0, 2.0, 0.3), 9000, 2048,
   "A gift shop wall shelf unit in white and pastel pink with open shelves holding wrapped gift boxes, candles, mugs and small plush toys, tidy."),
 "ToyWallShelf": (["ToyShelf"], (2.4, 2.2, 0.46), 10000, 2048,
   "A toy store wall shelf unit in bright primary colors with open cubbies holding plush animals, toy cars, building blocks and boxed toys, tidy."),
 "BookWallShelf": (["BookShelf"], (2.0, 2.2, 0.4), 10000, 2048,
   "A bookstore wall bookshelf in warm oak with five shelves full of neatly standing colorful books, a few displayed face out."),
 "BookcaseSmall": (["Bookcase", "Studio49"], (1.2, 2.0, 0.36), 8000, 1024,
   "A narrow home bookcase in light wood with four shelves holding books, a vase and a small plant."),
 "ApplianceWallShelf": (["ApplianceShelf"], (2.4, 2.0, 0.45), 9000, 2048,
   "An electronics store wall shelf unit in white with open shelves holding blenders, coffee machines, toasters and kettles in pastel colors, tidy."),
 "CosmeticWallShelf": (["CosmeticShelf"], (2.0, 2.2, 0.3), 9000, 2048,
   "A cosmetics store wall display in white and blush pink with glass shelves holding perfume bottles, lipsticks and skincare jars in tidy rows, lit edges."),
 "ShoeWallShelf": (["ShoeWall", "ShoeWallPremium"], (2.4, 2.4, 0.36), 10000, 2048,
   "A shoe store wall display with floating light wood shelves holding pairs of colorful sneakers and boots evenly spaced."),
 "JewelWallCase": (["CaseWall"], (2.4, 2.4, 0.1), 6000, 1024,
   "A slim wall-mounted glass jewelry display panel with small lit niches holding necklaces, watches and rings, dark navy and gold."),
 "TechWallDisplay": (["TechWall"], (3.0, 2.8, 0.17), 8000, 2048,
   "A slim electronics store wall display panel in white with rows of mounted phones, tablets, headphones and smart watches, softly lit."),
 "BreadWallRack": (["BreadRack"], (2.4, 2.35, 0.5), 10000, 2048,
   "A bakery wall bread rack in warm wood with slanted shelves full of baguettes, round loaves, croissants and buns in wicker baskets."),
 "TVWallDisplay": (["TVWall"], (4.0, 3.0, 0.5), 8000, 2048,
   "An electronics store wall with a grid of six flat screen TVs showing bright colorful abstract pictures, white frame."),
 "BakeryCounter": (["BakeryCase"], (2.4, 1.7, 0.95), 10000, 2048,
   "A bakery glass display counter with curved glass front, warm wood base, filled with neat rows of pastries, donuts and cakes."),
 "DessertCounter": (["DessertCase"], (2.3, 1.6, 0.85), 10000, 2048,
   "A dessert shop refrigerated glass display case, pastel mint body, rows of cakes, macarons and cupcakes on lit shelves."),
 "JewelCounter": (["JewelCase", "Studio23", "Studio24"], (1.6, 1.45, 0.62), 8000, 1024,
   "A jewelry store glass display counter, dark navy base with gold trim, velvet trays with rings and necklaces under glass."),
 "SaladBarCounter": (["SaladBar"], (3.6, 2.6, 0.9), 10000, 2048,
   "A food court salad bar counter with a sneeze guard roof, metal trays of colorful vegetables, sauces and bowls, green and white."),
 "BeautyCounter": (["BeautyTable", "Studio27", "Studio28"], (1.45, 1.3, 0.75), 8000, 1024,
   "A makeup vanity counter with a large round mirror ringed with bulbs, white and pink, holding makeup brushes and bottles."),
 "TechCounter": (["TechTable", "MonitorTable", "Studio26"], (3.2, 1.1, 1.1), 9000, 2048,
   "A long light wood electronics store display table with laptops, tablets and phones neatly arranged on top, white base."),
 "PhoneCounter": (["PhoneTable", "PhoneTableWood", "Studio17"], (1.0, 1.0, 1.0), 6000, 1024,
   "A square light wood phone display table with four smartphones and a tablet neatly arranged on top."),
 "ShoeTableDisplay": (["ShoeTable"], (1.6, 0.95, 0.8), 6000, 1024,
   "A low light wood shoe store display table with three pairs of colorful sneakers neatly arranged on top."),
 "BookTableDisplay": (["BookTable"], (1.6, 0.94, 0.9), 7000, 1024,
   "A bookstore display table in warm oak with neat stacks of colorful books and a few books standing open."),
 "FoldTableDisplay": (["FoldColor", "FoldPremium", "FoldStreet", "Studio12"], (1.6, 1.0, 0.9), 7000, 1024,
   "A clothing store display table in light wood with neat stacks of folded colorful t-shirts and sweaters."),
 "ClothesRack": (["RackColor", "RackStreet", "Studio10", "Studio11"], (1.67, 1.52, 0.51), 9000, 2048,
   "A clothing store hanging rail rack in black metal with evenly spaced colorful hoodies, jackets and t-shirts on hangers."),
 "ClothesRackPremium": (["RackPremium", "RackSport", "Studio13"], (1.67, 1.6, 0.53), 9000, 2048,
   "A premium boutique clothing rail in brushed gold metal with evenly spaced elegant coats and dresses in muted pastel tones on wooden hangers."),
 "MannequinCasual": (["Mannequin", "MannequinStreet", "MannequinColor"], (0.64, 1.88, 0.36), 7000, 1024,
   "A white faceless store mannequin on a round stand wearing a bright yellow hoodie, blue jeans and white sneakers."),
 "MannequinCoatT": (["MannequinCoat", "MannequinSport"], (0.64, 1.88, 0.36), 7000, 1024,
   "A white faceless store mannequin on a round stand wearing a teal puffer jacket, black trousers and boots."),
 "CashCounter": (["CashDeskBlack", "CashDeskPink", "CashDeskWhite"], (2.06, 1.5, 0.74), 8000, 2048,
   "A boutique cash desk counter, white with a warm wood top, a small register screen, a card reader and a paper bag on top."),
 "FittingBooth": (["FittingRoom", "FittingRoomPink"], (2.66, 2.35, 1.36), 8000, 2048,
   "A clothing store fitting room booth with two cabins, light wood walls and soft coral curtains on a rail."),
 "FloorMirror": (["Mirror", "MirrorGold"], (0.7, 1.95, 0.4), 4000, 1024,
   "A tall standing floor mirror with a rounded top and a light gold frame on a small stand."),
 "WardrobeT": (["Wardrobe", "Sideboard"], (1.6, 2.1, 0.63), 6000, 1024,
   "A two-door wardrobe in pale oak with rounded edges and small brass handles, furniture store display."),
 "BoxStackT": (["BoxStack"], (1.1, 1.5, 0.8), 4000, 1024,
   "A neat stack of cardboard shipping boxes of different sizes with tape, tidy."),
 # -- food court
 "BurgerKitchen": (["KitchenBurger"], (4.0, 2.4, 0.9), 12000, 2048,
   "A food court burger stall kitchen counter with grill, fryer, steel hood and menu backboard with burger pictures, red and yellow, no text."),
 "TacoKitchen": (["KitchenTaco"], (4.0, 2.5, 0.8), 12000, 2048,
   "A food court taco stall kitchen counter with colorful tiles, ingredient trays, griddle and a striped awning, orange and turquoise, no text."),
 "WokKitchen": (["KitchenWok"], (4.0, 2.6, 0.9), 12000, 2048,
   "A food court asian noodle stall kitchen counter with wok burners, steam baskets, red lanterns and a wooden backboard, no text."),
 "CoffeeBarT": (["CoffeeBar"], (3.6, 2.1, 0.9), 10000, 2048,
   "A cafe coffee bar counter with an espresso machine, cups, a pastry glass dome and a wooden back shelf, warm wood and white."),
 "FoodCounter": (["Counter"], (4.0, 1.3, 1.3), 10000, 2048,
   "A long food court service counter, white quartz top, warm wood front panels, with a register and tray stack."),
 "FoodCourtChair": (["Chair0", "Chair1", "Chair2"], (0.58, 1.03, 0.59), 3000, 1024,
   "A modern food court chair with a molded bright mustard yellow plastic seat and thin light wood legs."),
 "CafeChair": (["ChairBlack", "ChairGreen", "ChairOrange", "ChairPurple", "ChairRed", "ChairWood"], (0.44, 1.03, 0.46), 3000, 1024,
   "A cute cafe chair with a curved backrest, soft teal seat and light wood legs."),
 "BistroChair": (["OutChair"], (0.44, 1.03, 0.46), 3000, 1024,
   "An outdoor bistro chair in cream painted metal with a slatted seat and back."),
 "FoodCourtTable": (["Desk0", "Desk1", "DiningTable"], (1.55, 0.94, 1.55), 3000, 1024,
   "A food court dining table with a light oak top and a white metal pedestal base."),
 "CafeTable": (["TableDark", "TableSquare", "TableWhite", "TableRound"], (0.8, 0.79, 0.8), 2500, 1024,
   "A small square cafe table with a white marble top and a slim black metal pedestal base."),
 "BistroTable": (["OutTable"], (0.8, 0.75, 0.8), 2500, 1024,
   "A round outdoor bistro table in cream painted metal with a slatted top."),
 "DinerBooth": (["BoothGreen", "BoothOrange", "BoothPurple", "BoothRed", "BoothTeal"], (1.64, 1.4, 0.71), 5000, 1024,
   "A diner booth bench seat with a tall padded backrest in coral red vinyl and a light wood frame."),
 "LoungeSofa": (["SofaBeige", "SofaBlue", "SofaCafe", "SofaSage", "Sofa", "Bench"], (2.3, 1.05, 0.91), 6000, 1024,
   "A plump three-seat lounge sofa in soft sage green fabric with round cushions and short wooden legs."),
 "LoungeArmchair": (["ArmchairGreen", "ArmchairMustard", "ArmchairRose"], (0.92, 1.05, 0.85), 5000, 1024,
   "A plump rounded lounge armchair in mustard yellow fabric with short wooden legs."),
 "CoffeeTableT": (["CoffeeTable"], (1.1, 0.41, 0.6), 3000, 1024,
   "A low oval coffee table in light oak with a lower shelf."),
 "TrashBin": (["Bin"], (0.78, 1.0, 0.78), 3000, 1024,
   "A round mall recycling bin with three colored openings, white body and teal, yellow and blue lids."),
 "StreetLampT": (["StreetLamp"], (0.97, 4.25, 0.3), 3000, 1024,
   "A tall modern park street lamp post in dark green metal with a curved arm and a round glowing lamp head."),
 "ParkBenchT": (["ParkBench"], (1.7, 0.85, 0.52), 3000, 1024,
   "A park bench with warm wood slats and dark green cast iron legs and armrests."),
 "ParasolT": (["Parasol", "ParasolRed"], (2.6, 2.55, 2.6), 4000, 1024,
   "An open patio parasol umbrella with white and coral striped canopy on a wooden pole with a round base."),
 # -- entertainment
 "ArcadeCabinet": (["Arcade", "ArcadeBlue"], (0.75, 2.0, 0.9), 7000, 1024,
   "A retro arcade game cabinet with a glowing screen showing colorful pixel shapes, joystick and buttons, purple and neon blue side art."),
 "ClawMachineT": (["ClawMachine"], (0.92, 1.9, 0.92), 7000, 1024,
   "A claw crane game machine with glass box full of colorful plush toys, a metal claw, pink and yellow cabinet."),
 "AirHockeyT": (["AirHockey"], (1.2, 0.9, 2.0), 5000, 1024,
   "An air hockey table, white playfield with blue and red lines, two mallets and a puck, sturdy black legs."),
 "KioskInfo": (["Kiosk", "AdTotem"], (0.6, 1.8, 0.4), 4000, 1024,
   "A mall information totem kiosk with a large touch screen showing a colorful map, white rounded body."),
 # -- products on shelves
 "MilkCartonT": (["MilkCarton"], (0.09, 0.24, 0.09), 1200, 512,
   "A small milk carton with blue and white pattern and a cartoon cow, gable top."),
 "ChipsBagT": (["Crunch"], (0.26, 0.34, 0.15), 1200, 512,
   "A puffy bag of potato chips, bright orange and red packaging with a cartoon potato, no text."),
 "CerealBoxT": (["CerealBox"], (0.19, 0.32, 0.07), 1000, 512,
   "A colorful cereal box with cartoon cereal rings and a bowl picture, no text."),
 # -- additions after the shop tour
 "HomeShelfT": (["Studio36"], (1.6, 1.2, 0.45), 8000, 2048,
   "A low home decor shelf unit in white oak with open cubbies holding ceramic vases, folded towels, candles and small plants, tidy."),
 "ToyKitchenT": (["Studio44"], (1.2, 1.1, 0.5), 7000, 1024,
   "A colorful children's play kitchen toy with a small stove, oven door, sink and tiny pots, pastel mint and pink."),
 "SodaCupT": (["Cola"], (0.67, 1.29, 0.67), 2000, 1024,
   "A fast food paper soda cup with a lid and a striped straw, red and white stripes."),
 "LatteCupT": (["Latte", "CoffeeCup"], (0.67, 0.89, 0.67), 2000, 1024,
   "A takeaway coffee cup with a white lid and a kraft brown sleeve."),
 "BurgerT": (["Burger"], (1.14, 0.83, 1.14), 3000, 1024,
   "A juicy cheeseburger with sesame bun, beef patty, melted cheese, lettuce and tomato."),
 "FriesT": (["Fries"], (0.43, 0.69, 0.26), 2500, 1024,
   "A red paper carton of golden french fries."),
 "FizzCanT": (["Fizz"], (0.22, 0.33, 0.24), 1200, 512,
   "A shiny soda can with bright turquoise and pink bubbles design."),
 "PuddingT": (["Pudding"], (0.36, 0.41, 0.37), 1500, 512,
   "A wobbly caramel pudding dessert in a clear cup with a cherry on top."),
 "AidKitT": (["Kit"], (0.37, 0.34, 0.22), 1500, 512,
   "A small red first aid kit box with a white cross and a handle."),
 "AppleT": (["Studio35"], (0.1, 0.1, 0.1), 1000, 512,
   "A shiny red apple with a green leaf."),
 "SoapT": (["Studio39"], (0.15, 0.2, 0.08), 1000, 512,
   "A colorful laundry soap box with bubbles design, no text."),
 "JamT": (["Studio40"], (0.1, 0.12, 0.1), 1000, 512,
   "A glass jar of strawberry jam with a red gingham lid."),
 "CannedT": (["Studio43"], (0.1, 0.12, 0.1), 1000, 512,
   "A food tin can with a bright red and yellow tomato label, no text."),
 "BananasT": (["Studio51"], (0.25, 0.12, 0.2), 1000, 512,
   "A bunch of yellow bananas."),
 "TeddyT": (["Teddy", "TeddyPink"], (0.43, 0.66, 0.3), 3000, 1024,
   "A cute plush teddy bear sitting, soft caramel fur, button eyes and a red bow."),
 "BoardGamesT": (["BoardGames", "Blocks"], (0.51, 0.28, 0.37), 1500, 512,
   "A small stack of colorful board game boxes, no text."),
 "CakeT": (["Cake"], (0.32, 0.17, 0.32), 2000, 512,
   "A round strawberry cream cake with berries on top."),
}

# -- second pass (after play test): richer geometry, variants and light fixtures.
FURN = 18000
ASSETS.update({
 # lights (T_ keys are new fixtures with their own placeholder box)
 "RingLampT": (["T_RingLamp"], (2.5, 0.16, 2.5), 6000, 1024,
   "A large modern circular LED ring ceiling lamp, a thin flat glowing warm white ring with a slim brushed metal edge."),
 "TrackSpotT": (["T_TrackSpot"], (0.22, 0.42, 0.22), 4000, 512,
   "A single black ceiling track spotlight: a short cylindrical lamp head tilted down on a small adapter, glowing warm lens at the bottom."),
 "LedPanelT": (["T_LedPanel"], (2.4, 0.1, 0.4), 3000, 512,
   "A long slim linear LED ceiling light panel with a white glowing diffuser and thin aluminium frame."),
 "PendantConeT": (["Lamp"], (0.6, 1.0, 0.6), 5000, 1024,
   "A modern cone shaped pendant ceiling lamp in matte mustard yellow with a warm glowing bulb inside, hanging from a thin cable."),
 # tables and chairs
 "CafeTableB": (["TableDark", "TableSquare", "TableWhite", "TableRound"], (0.8, 0.79, 0.8), 9000, 1024,
   "A round cafe bistro table with a thick light oak wooden top with visible wood grain and a black cast iron pedestal base."),
 "CafeTableC": (["TableDark", "TableSquare", "TableWhite", "TableRound"], (0.8, 0.79, 0.8), 9000, 1024,
   "A square cafe table with a white marble look top, a rounded wooden edge and four slender tapered wooden legs."),
 "FoodCourtTableB": (["Desk0", "Desk1", "DiningTable"], (1.55, 0.94, 1.55), 10000, 1024,
   "A sturdy food court dining table with a warm walnut wooden top, rounded corners and a thick black metal X base."),
 "CafeChairB": (["ChairBlack", "ChairGreen", "ChairOrange", "ChairPurple", "ChairRed", "ChairWood"], (0.46, 0.9, 0.5), 9000, 1024,
   "A comfortable cafe chair with a curved wooden back, a padded red cushion seat and four wooden legs."),
 "FoodCourtChairB": (["Chair0", "Chair1", "Chair2"], (0.58, 0.9, 0.59), 9000, 1024,
   "A modern molded plastic food court chair in glossy orange with a curved backrest and thin metal legs."),
 # checkout and counters
 "CheckoutLaneB": (["Checkout"], (3.2, 1.3, 1.2), FURN, 2048,
   "A supermarket checkout counter with a long black conveyor belt, a cashier screen, a card terminal and a small candy rack, white and royal blue body."),
 "CashCounterB": (["CashDeskBlack", "CashDeskPink", "CashDeskWhite"], (2.06, 1.1, 0.74), 14000, 2048,
   "A boutique cash desk counter with a rounded front in light wood and white, a slim monitor, a card terminal and neat paper shopping bags."),
 # wall shelving variants
 "GiftWallShelfB": (["GiftShelf"], (2.0, 2.0, 0.3), FURN, 2048,
   "A gift shop wall shelf unit in light wood with open shelves holding scented candles, ceramic mugs, picture frames and wrapped presents."),
 "GiftWallShelfC": (["GiftShelf"], (2.0, 2.0, 0.3), FURN, 2048,
   "A gift shop wall shelf unit painted mint green with shelves of plush animals, colorful notebooks, snow globes and small gift boxes."),
 "BookWallShelfB": (["BookShelf"], (2.0, 2.2, 0.4), FURN, 2048,
   "A tall bookstore bookcase in dark walnut wood, five shelves packed with colorful books standing upright, some stacks lying flat."),
 "ToyWallShelfB": (["ToyShelf"], (2.4, 2.2, 0.46), FURN, 2048,
   "A toy store wall shelf in white with pastel blue cubbies holding dolls, dinosaurs, toy trains, robots and stacked toy boxes."),
 "ShoeWallShelfB": (["ShoeWall", "ShoeWallPremium"], (2.4, 2.4, 0.36), FURN, 2048,
   "A sneaker store wall display with backlit white floating shelves holding pairs of trendy sneakers in many colors."),
 "CosmeticWallShelfB": (["CosmeticShelf"], (2.0, 2.2, 0.3), FURN, 2048,
   "A cosmetics wall shelf in black and gold with tidy rows of lipsticks, nail polish bottles, compacts and perfume."),
 "CafeWallShelfB": (["CafeShelf"], (2.0, 2.3, 0.33), FURN, 2048,
   "A coffee shop wall shelf in dark wood and black metal with coffee bags, a coffee grinder, teapots and stacked cups."),
 "ApplianceWallShelfB": (["ApplianceShelf"], (2.4, 2.0, 0.45), FURN, 2048,
   "An appliance store wall shelf in light grey with microwaves, rice cookers, stand mixers and air fryers in tidy rows."),
 # clothing
 "ClothesRackB": (["RackColor", "RackStreet", "Studio10", "Studio11"], (1.67, 1.52, 0.51), FURN, 2048,
   "A boutique clothing rail in black metal with neatly hung colorful shirts, dresses and jackets on hangers, folded jeans on a low shelf."),
 # empty shelving for usable products
 "EmptyGondolaT": (["T_EmptyGondola"], (2.4, 2.0, 1.0), 12000, 2048,
   "An empty double sided supermarket gondola shelf unit in white metal with five flat empty shelves on each side and a blue top header."),
 "EmptyWallShelfT": (["T_EmptyWallShelf"], (2.0, 2.0, 0.45), 9000, 1024,
   "An empty wall shelf unit in light oak with four flat empty shelves and slim white metal sides."),
})
for k in ["FoodCourtChair","CafeChair","BistroChair","FoodCourtTable","CafeTable","BistroTable","DinerBooth","LoungeSofa","LoungeArmchair",
          "ClothesRack","ClothesRackPremium","CashCounter","FittingBooth","WardrobeT","BurgerKitchen","TacoKitchen","WokKitchen","CoffeeBarT",
          "FoodCounter","ArcadeCabinet","ClawMachineT","AirHockeyT","HomeShelfT","ToyKitchenT","PhoneCounter","ShoeTableDisplay",
          "BookTableDisplay","FoldTableDisplay","MannequinCasual","MannequinCoatT","StreetLampT","ParkBenchT","ParasolT","KioskInfo"]:
    v = ASSETS[k]
    ASSETS[k] = (v[0], v[1], max(v[2] * 2, 9000), max(v[3], 1024), v[4])
for k, v in list(ASSETS.items()):
    if v[1][0] < 0.7 and v[1][1] < 0.7 and v[2] < 4000: ASSETS[k] = (v[0], v[1], 4000, v[3], v[4])
# Extra colour variants (hue turns). Only for painted or plastic things, never wood or food.
TINTS = {"CafeChairB": [0.33, 0.6], "FoodCourtChairB": [0.5, 0.78], "FoodCourtChair": [0.3, 0.6], "CafeChair": [0.45],
         "DinerBooth": [0.25, 0.55], "LoungeArmchair": [0.3, 0.62], "LoungeSofa": [0.5], "ClothesRack": [0.2, 0.7],
         "ClothesRackB": [0.4], "ArcadeCabinet": [0.33, 0.66], "ParasolT": [0.15, 0.55], "ToyWallShelf": [0.5],
         "GiftWallShelfC": [0.6], "CashCounterB": [0.55]}
# Generated models that must not be used (baked dimension text and the like).
RETIRED = {"GiftWallShelf", "CheckoutLane"}


# -- third pass: emissive props, roof terrace, plaza and street density.
ASSETS.update({
 "PendantGlobeT": (["T_PendantGlobe"], (0.5, 1.2, 0.5), 5000, 1024,
   "A modern pendant ceiling lamp with a big glowing opal white glass globe on a thin brass rod."),
 "FloorLanternT": (["T_FloorLantern"], (0.45, 0.9, 0.45), 6000, 1024,
   "A tall outdoor floor lantern in black metal with warm glowing frosted glass panels and a little roof."),
 "StringLightsT": (["T_StringLights"], (4.0, 0.5, 0.2), 6000, 1024,
   "A long sagging festoon string of round warm glowing light bulbs on a black cable."),
 "BollardLightT": (["T_Bollard"], (0.25, 0.8, 0.25), 3000, 512,
   "A short modern garden bollard light, dark grey round post with a glowing warm white band near the top."),
 "OutdoorSofaT": (["T_OutdoorSofa"], (2.1, 0.85, 0.9), 14000, 2048,
   "A cozy outdoor lounge sofa with a teak wooden frame and thick cream cushions with a few colorful throw pillows."),
 "PergolaT": (["T_Pergola"], (4.0, 3.0, 4.0), 14000, 2048,
   "A wooden garden pergola with four square posts and a slatted roof, green climbing vines and small glowing lanterns hanging under it."),
 "FountainT": (["T_Fountain"], (4.0, 1.8, 4.0), 16000, 2048,
   "A round stone plaza fountain with a wide basin of bright turquoise water and a two tier center spout splashing water."),
 "CarHatchT": (["T_CarHatch"], (3.9, 1.5, 1.8), 14000, 2048,
   "A cute small hatchback city car in glossy cherry red with big round headlights, shiny windows and chunky tires, seen from the side front."),
 "CarSuvT": (["T_CarSuv"], (4.5, 1.75, 1.9), 14000, 2048,
   "A friendly compact SUV car in glossy sky blue with roof rails, big tinted windows and chunky black tires."),
 "BikeRackT": (["T_BikeRack"], (2.4, 1.0, 0.7), 12000, 1024,
   "A metal bike rack with three colorful city bicycles parked in it, one teal, one yellow and one red."),
 "OliveTreePotT": (["T_OliveTree"], (1.1, 2.4, 1.1), 9000, 1024,
   "A small olive tree with silvery green leaves in a large square dark grey concrete planter."),
 "DeckChairT": (["T_DeckChair"], (0.7, 0.9, 1.4), 8000, 1024,
   "A wooden outdoor deck lounge chair with striped yellow and white fabric, reclined backrest."),
 "OutdoorBarT": (["T_OutdoorBar"], (3.0, 2.6, 1.2), 16000, 2048,
   "A small open air terrace bar kiosk in light wood with a striped awning, bottles on shelves, a counter with stools and glowing bulbs."),
 "BusStopT": (["T_BusStop"], (3.5, 2.6, 1.5), 12000, 2048,
   "A modern glass bus stop shelter with a slim metal roof, a bench inside and a lit advertising panel with a colorful abstract picture."),
 "FlowerCartT": (["T_FlowerCart"], (1.8, 1.6, 1.0), 12000, 2048,
   "A charming wooden flower market cart with big wheels and buckets full of colorful tulips, roses and sunflowers."),
 "ScooterT": (["T_Scooter"], (1.2, 1.1, 0.5), 6000, 1024,
   "A shared electric kick scooter in mint green and white standing on its kickstand."),
 "PlanterBenchT": (["T_PlanterBench"], (2.4, 1.3, 1.0), 12000, 2048,
   "A long modern concrete planter with ornamental grasses and flowers, with a warm wooden bench seat along its front side."),
 "IceCreamCartT": (["T_IceCreamCart"], (1.8, 2.2, 1.0), 12000, 2048,
   "A cheerful ice cream cart with a pink and white striped umbrella, a glass freezer of colorful ice cream tubs and two wheels."),
 "BalloonStandT": (["T_Balloons"], (0.8, 2.2, 0.8), 6000, 1024,
   "A bunch of shiny colorful helium balloons tied to a small weighted stand."),
 "GlassRailingT": (["T_GlassRailing"], (2.5, 1.1, 0.12), 4000, 1024,
   "A section of modern frameless glass balustrade with a brushed steel handrail on top and small steel clamps at the base."),
})
TINTS.update({"CarHatchT": [0.15, 0.55, 0.75], "CarSuvT": [0.4, 0.85], "OutdoorSofaT": [0.5], "DeckChairT": [0.5, 0.8], "ScooterT": [0.3, 0.6]})
GLOW_STEMS = ["RingLampT", "TrackSpotT", "LedPanelT", "PendantConeT", "PendantGlobeT", "FloorLanternT", "StringLightsT", "BollardLightT"]

# -- fixes after lineup 7-9: the ring came out tilted, the salad bar has a baked size label.
RETIRED |= {"SaladBarCounter", "RingLampT"}
ASSETS["LedPanelT"] = (["T_LedPanel"], (2.4, 0.8, 0.62), 3000, 512, ASSETS["LedPanelT"][4])
ASSETS.update({
 "RingLampB": (["T_RingLamp"], (2.5, 0.9, 2.5), 6000, 1024,
   "A large circular LED ring chandelier hanging perfectly level from three thin steel cables, a flat glowing warm white ring band with a slim gold rim, seen from the side."),
 "SaladBarB": (["SaladBar"], (3.6, 2.6, 0.9), FURN, 2048,
   "A fresh salad bar counter in white and leaf green with a glass sneeze guard and rows of bowls with lettuce, tomatoes, corn, cucumbers and olives, under a small green roof canopy."),
})

# Box sizes matched to the generated proportions (fitted uniformly, no squashing).
for k, size in {"StringLightsT": (4.3, 1.42, 0.45), "OutdoorSofaT": (2.1, 1.0, 1.5), "PergolaT": (4.0, 3.6, 4.0),
                "FountainT": (4.5, 2.9, 4.5), "OutdoorBarT": (3.4, 2.6, 3.0), "PlanterBenchT": (2.6, 1.4, 1.75),
                "GlassRailingT": (2.5, 1.25, 0.55)}.items():
    v = ASSETS[k]
    ASSETS[k] = (v[0], size, v[2], v[3], v[4])
# Upgrade the existing kit pieces too: parked cars, park fountain, loungers.
for k, keys in {"CarHatchT": ["CarRed", "CarYellow", "CarGreen"], "CarSuvT": ["CarBlue", "CarWhite"],
                "FountainT": ["T_Fountain", "Fountain"], "DeckChairT": ["T_DeckChair", "Lounger"],
                "PendantGlobeT": ["T_PendantGlobe"]}.items():
    v = ASSETS[k]
    ASSETS[k] = (keys, v[1], v[2], v[3], v[4])
ASSETS["CarHatchT"] = (ASSETS["CarHatchT"][0], (1.83, 1.4, 3.82)) + ASSETS["CarHatchT"][2:]
ASSETS["CarSuvT"] = (ASSETS["CarSuvT"][0], (1.9, 1.6, 4.2)) + ASSETS["CarSuvT"][2:]
ASSETS.update({
 "BeautyIslandT": (["T_BeautyIsland"], (2.4, 1.55, 1.3), FURN, 2048,
   "A big double sided cosmetics island display in white and blush pink with tiered glass shelves of lipsticks, perfume bottles and palettes, small round mirrors and soft glowing edge lights."),
 "EmptyCubeShelfT": (["T_EmptyCubeShelf"], (1.6, 1.6, 0.45), 8000, 1024,
   "An empty modern cube shelf unit in light oak with nine square open compartments, nothing inside."),
})
ASSETS["BusStopT"] = (["T_BusStop", "BusStop"],) + ASSETS["BusStopT"][1:]
# Proportions of batch 8: cars become their own fixtures (the kit car box is far too low for them).
for k, size in {"IceCreamCartT": (1.8, 2.2, 1.8), "BikeRackT": (2.4, 1.6, 2.2), "CarHatchT": (1.8, 1.6, 3.6),
                "CarSuvT": (1.9, 1.75, 4.2), "RingLampB": (2.5, 2.5, 2.5)}.items():
    v = ASSETS[k]
    ASSETS[k] = (v[0], size, v[2], v[3], v[4])
ASSETS["CarHatchT"] = (["T_CarHatch"],) + ASSETS["CarHatchT"][1:]
ASSETS["CarSuvT"] = (["T_CarSuv"],) + ASSETS["CarSuvT"][1:]
# The LED panel came out purple and blobby; the built-in light strips look better.
RETIRED |= {"LedPanelT"}
# Empty Tripo shelves carry the interactive stock (products stand on the measured boards).
ASSETS["EmptyWallShelfT"] = (["T_EmptyWallShelf", "Stock"],) + ASSETS["EmptyWallShelfT"][1:]
ASSETS["EmptyCubeShelfT"] = (["T_EmptyCubeShelf", "Stock"],) + ASSETS["EmptyCubeShelfT"][1:]
# Fourth pass: architecture and fit-out that replaces primitive geometry.
ASSETS.update({
 "MallColumnT": (["T_MallColumn"], (1.2, 6.0, 1.2), 12000, 2048,
   "A tall round shopping mall column with a smooth warm cream plaster shaft, a wide polished teal metal base ring and a flared warm wooden collar at the top."),
 "StorefrontPilasterT": (["T_Pilaster"], (0.7, 4.6, 0.5), 10000, 2048,
   "A tall slim modern storefront pilaster, a rectangular column cladding in glossy dark navy with polished gold edges and a vertical warm glowing light strip down its face."),
 "SignBoxT": (["T_SignBox"], (4.0, 0.9, 0.35), 8000, 2048,
   "A long blank shop sign lightbox, a rounded rectangle frame in glossy dark navy with a softly glowing warm white edge, an empty flat face with nothing printed on it."),
 "HangingSignT": (["T_HangingSign"], (3.0, 1.8, 0.2), 8000, 1024,
   "A blank hanging mall wayfinding sign, an empty dark navy rounded panel with a golden trim, hanging from two thin metal rods, nothing printed on it."),
 "WallSlatPanelT": (["T_WallSlats"], (2.4, 3.0, 0.12), 12000, 2048,
   "A flat decorative wall cladding panel made of vertical light oak wooden slats with small gaps, a thin brass trim along the bottom, very flat."),
 "PlanterRailT": (["T_PlanterRail"], (2.3, 0.9, 0.6), 14000, 2048,
   "A long rectangular balcony planter box in glossy terracotta with lush green trailing ivy spilling over the front edge and a few small pink flowers, neat and full."),
 "PrizeCounterT": (["T_PrizeCounter"], (3.0, 2.2, 0.9), 16000, 2048,
   "An arcade prize counter with a glass front full of plush toys, candy jars and small toys, glowing pink and cyan trim, and a shelf of big plush prizes on top."),
 "DanceMachineT": (["T_DanceMachine"], (1.8, 2.4, 2.2), 14000, 2048,
   "A rhythm dance arcade machine with a tall glowing screen cabinet and a raised floor platform with four glowing arrow pads, purple and cyan neon colors."),
 "LaptopTableT": (["T_LaptopTable"], (2.4, 1.0, 1.1), 16000, 2048,
   "An electronics store display table with a light wood top and white base, four open laptops placed neatly in a row with even spacing, each screen showing a colorful wallpaper."),
})
TINTS.update({"PlanterRailT": [], "HangingSignT": []})
GLOW_STEMS += ["StorefrontPilasterT", "SignBoxT"]
# CafeTableC came out low (coffee-table height): use it only as a coffee table.
ASSETS["CafeTableC"] = (["CoffeeTable"],) + ASSETS["CafeTableC"][1:]
# Fifth pass (high quality: detailed geometry, 4K textures): storefront facades, wall planters
# and the wall cladding of each mall zone. No text anywhere; everything mounts flat on a wall.
HQ = {"StorefrontNavyT", "StorefrontOakT", "StorefrontNeonT", "StorefrontPastelT", "WallPlanterT", "WallPlanterRoundT",
      "TravertineWallT", "CeramicTileWallT", "GreenWallT", "FabricWallT"}
_FRONT = ("A modern shopping mall storefront facade seen straight from the front, flat and wall-mounted, two tall glass "
          "display windows on the sides, a wide open doorway in the center, a blank lightbox sign band across the top "
          "with nothing written on it and a warm LED strip under the band, ")
ASSETS.update({
 "StorefrontNavyT": (["T_FrontNavy"], (8.0, 4.6, 0.6), 60000, 4096, _FRONT + "framed in glossy dark navy panels with polished gold trims."),
 "StorefrontOakT": (["T_FrontOak"], (8.0, 4.6, 0.6), 60000, 4096, _FRONT + "framed in warm light oak wood and white panels with brass details."),
 "StorefrontNeonT": (["T_FrontNeon"], (8.0, 4.6, 0.6), 60000, 4096, _FRONT + "framed in matte black panels with glowing pink and cyan neon outlines."),
 "StorefrontPastelT": (["T_FrontPastel"], (8.0, 4.6, 0.6), 60000, 4096, _FRONT + "framed in soft mint green and peach panels with rounded corners and white trims."),
 "WallPlanterT": (["T_WallPlanter"], (2.2, 1.1, 0.5), 40000, 4096,
   "A wall-mounted long rectangular planter box in light oak wood held by brass brackets, overflowing with lush trailing ivy, ferns and small white flowers, the back side flat against the wall."),
 "WallPlanterRoundT": (["T_WallPlanterRound"], (1.0, 1.3, 0.5), 30000, 4096,
   "A wall-mounted half-round glossy terracotta planter on a brass bracket with long cascading pothos vines spilling down, the back side flat against the wall."),
 "TravertineWallT": (["T_WallTravertine"], (3.0, 3.0, 0.1), 20000, 4096,
   "A flat square wall cladding panel of warm cream travertine stone tiles with thin brass joint lines, perfectly flat."),
 "CeramicTileWallT": (["T_WallCeramic"], (3.0, 3.0, 0.1), 20000, 4096,
   "A flat square wall panel of glossy ceramic tiles in a cheerful teal, white and coral pattern, perfectly flat."),
 "GreenWallT": (["T_WallGreen"], (3.0, 3.0, 0.3), 40000, 4096,
   "A flat square living green wall panel densely covered with moss, ferns and small leafy plants inside a thin dark wooden frame."),
 "FabricWallT": (["T_WallFabric"], (3.0, 3.0, 0.12), 20000, 4096,
   "A flat square padded upholstered wall panel with diamond stitching in soft blush pink fabric inside a slim gold frame."),
})
# Sign boxes and pilasters come in a few hues so neighbouring shop fronts differ.
TINTS.update({"SignBoxT": [0.12, 0.35, 0.6, 0.82], "StorefrontPilasterT": [0.5], "WallSlatPanelT": [], "FabricWallT": [0.5, 0.75]})
# The terrace bar kiosk read as a lumpy shed: the terrace uses the new curved coffee bar instead.
RETIRED |= {"OutdoorBarT"}
# String light bulbs were the size of melons: a slimmer, higher strand.
ASSETS["StringLightsT"] = ASSETS["StringLightsT"][:1] + ((4.3, 0.75, 0.25),) + ASSETS["StringLightsT"][2:]
# Sixth pass: modular shop front bricks (see shopfronts.py), high quality, tinted per shop.
from shopfronts import FAMILIES as _F, PIECES as _P, stem as _fs, key as _fk
for _f, (_d, _c) in _F.items():
    for _p, (_text, _size) in _P.items():
        ASSETS[_fs(_f, _p)] = ([_fk(_f, _p)], _size, 40000 if _p != "Post" else 20000, 4096, _text.format(d=_d, c=_c))
        HQ.add(_fs(_f, _p))
        TINTS[_fs(_f, _p)] = [0.08, 0.5, 0.85]
# The sign box frame around shop names looked heavy: names now sit straight on the front.
RETIRED |= {"SignBoxT"}
TINTS.update({"FabricWallT": [], "StorefrontPilasterT": []})
# Blue sign boards were not wanted at all: the hypermarket section signs keep their plain coloured boards.
RETIRED |= {"HangingSignT"}
# The rainbow pilaster clashed with every shop colour; the modular fronts replace it.
RETIRED |= {"StorefrontPilasterT"}
# Pilot full shop front (pink cosmetics house with open window holes and doorway), on the beauty shops.
ASSETS["Shop_0_0T"] = (["T_FrontBeauty"], (8.0, 6.0, 0.6), 60000, 4096, "Pink cosmetics boutique full front with open window holes and open doorway.")
HQ.add("Shop_0_0T")
