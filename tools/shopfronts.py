"""Modular (toy brick) shop front pieces: per style family a window bay, an entrance portal and a pilaster.
Every shop front is assembled from its family's pieces, in a hue variant, so no two neighbours match."""
FAMILIES = {
 "Food": ("fast food restaurant with a striped awning band and burger and fries ornaments", "tomato red, mustard yellow and white"),
 "Cafe": ("cozy cafe and bakery with a scalloped awning and coffee cup and croissant ornaments", "chocolate brown, cream and mint green"),
 "Sweet": ("candy and dessert shop with cupcake, macaron and lollipop ornaments", "pastel pink, lavender and vanilla cream"),
 "Mode": ("modern fashion boutique with slim gold trims and arched details", "dusty rose, cream and brushed gold"),
 "Lux": ("luxury jewelry boutique with fluted marble and polished brass details", "black marble, ivory and polished gold"),
 "Tech": ("sleek electronics and phone store with rounded corners and glowing light lines", "white, graphite grey and cyan light"),
 "Kids": ("toy store and game arcade with building block, star and pixel ornaments", "sky blue, sunny yellow and red"),
 "Home": ("home decor shop and bookshop with warm carved wood, small plants and little lanterns", "warm oak wood, forest green and cream"),
 "Sport": ("sports and streetwear store with bold stripes, rivets and corrugated metal panels", "charcoal, white and neon orange"),
}
KIND = {"burger": "Food", "fries": "Food", "pizza": "Food", "taco": "Food", "wok": "Food", "grill": "Food", "salad": "Food",
        "cafe": "Cafe", "bakery": "Cafe", "dessert": "Sweet", "femme": "Mode", "color": "Mode", "beauty": "Mode",
        "premium": "Lux", "jewelry": "Lux", "tech": "Tech", "electronics": "Tech", "phone": "Tech", "toys": "Kids",
        "arcade": "Kids", "gifts": "Kids", "home": "Home", "furniture": "Home", "books": "Home", "hyper": "Home",
        "sport": "Sport", "sneakers": "Sport", "street": "Sport"}
PIECES = {
 "Bay": ("A single modular storefront window bay piece for a {d}, in {c}: a tall rectangular frame around one large empty "
         "window opening that is an open see-through hole with no glass, a low decorated base panel under the window and a "
         "small cornice on top. Designed to be lined up side by side like toy building bricks.", (2.6, 4.2, 0.5)),
 "Door": ("A single modular storefront entrance portal piece for a {d}, in {c}: a wide open doorway with nothing inside, an "
          "open see-through passage reaching down to the floor, thick decorated side posts and a decorated lintel on top, no "
          "door leaves. Designed to fit between window bays like toy building bricks.", (4.2, 4.2, 0.5)),
 "Post": ("A single modular storefront pilaster piece for a {d}, in {c}: a tall decorated square post with a sturdy base and "
          "a capital on top. Designed to cap the ends of a row of window bays like toy building bricks.", (0.6, 4.2, 0.5)),
}
def stem(fam, piece): return f"Front{fam}{piece}T"
def key(fam, piece): return f"T_{fam}{piece}"
