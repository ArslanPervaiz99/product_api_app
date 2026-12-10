import 'package:material_ui/material_ui.dart';
import 'package:product_api_app/main.dart';
import 'package:product_api_app/product.dart';

// ============================================================
// WIDGET: ProductCard (StatelessWidget)
// PURPOSE: One product tile in the grid. It shows the image, a
// discount badge, a favourite heart, the category, the title, the
// price and the rating.
//
// "Stateless" = the card does not change by itself. It just draws
// what the grid page gives it. When the heart is tapped, the card
// tells the grid page (onFavouriteTap), and the grid page redraws it.
// ============================================================
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.isFavourite,
    required this.onFavouriteTap,
    required this.onTap,
  });

  // ---------- DATA PASSED IN FROM THE GRID PAGE ----------
  final Product product; // the product this card shows
  final bool isFavourite; // true -> the heart is filled red

  // VoidCallback = a function with no inputs and no result.
  // The grid page gives us these, and we call them when the user taps.
  final VoidCallback onFavouriteTap; // runs when the heart is tapped
  final VoidCallback
  onTap; // runs when the card is tapped (opens the detail page)

  // ----------------------------------------------------------
  // METHOD: build()
  // PURPOSE: Describes how the card looks.
  // ----------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    // ==========================================================
    // WIDGET: GestureDetector
    // PURPOSE: Makes the whole card tappable.
    // ==========================================================
    return GestureDetector(
      onTap: onTap,
      // ========================================================
      // WIDGET: Container
      // PURPOSE: The white rounded card with a soft shadow.
      // ========================================================
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22), // rounded corners
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06), // very light shadow
              blurRadius: 16, // how soft the shadow is
              offset: const Offset(0, 6), // shadow moves 6px down
            ),
          ],
        ),
        // ======================================================
        // WIDGET: Column
        // PURPOSE: Image on top, text details below it.
        // ======================================================
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, // align to the left
          children: [
            // ==================================================
            // IMAGE AREA
            // Expanded -> the image takes all the height that the
            // text area below does not need.
            // ==================================================
            Expanded(child: _buildImg()),

            // ==================================================
            // WIDGET: Padding (details area)
            // PURPOSE: Adds space around the text under the image.
            // ==================================================
            Padding(
              padding: EdgeInsets.fromLTRB(
                12,
                10,
                12,
                12,
              ), // left, top, right, bottom
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category in small grey capital letters
                  Text(
                    product.category.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8, // space between letters
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4), // small gap
                  // Product title (one line only, "..." if too long)
                  Text(
                    product.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xff1e1e2d),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),

                  // ==========================================
                  // WIDGET: Row (price on the left, rating on the right)
                  // ==========================================
                  Row(
                    children: [
                      // Price. "\$" prints a real dollar sign in Dart strings,
                      // and toStringAsFixed(2) shows 2 decimals (e.g. 9.99).
                      Text(
                        "\$${product.price.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: kPrimary,
                        ),
                      ),

                      // Spacer pushes everything after it to the far right
                      const Spacer(),

                      // Golden star icon
                      const Icon(
                        Icons.star_rounded,
                        size: 15,
                        color: Color(0xffffb238),
                      ),
                      const SizedBox(width: 2),

                      // Rating number with 1 decimal (e.g. 4.3)
                      Text(
                        product.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xff1e1e2d),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // WIDGET METHOD: _buildImg()
  // PURPOSE: Builds the image area of the card. It stacks three
  // things on top of each other:
  //   1. the product image (bottom layer)
  //   2. the red discount badge (top-left corner)
  //   3. the favourite heart button (top-right corner)
  // ----------------------------------------------------------
  Widget _buildImg() {
    // ==========================================================
    // WIDGET: Stack
    // PURPOSE: Puts widgets ON TOP of each other (like layers).
    // StackFit.expand makes the first layer fill the whole area.
    // ==========================================================
    return Stack(
      fit: StackFit.expand,
      children: [
        // ======================================================
        // LAYER 1: THE PRODUCT IMAGE
        // WIDGET: ClipRRect
        // PURPOSE: Cuts (clips) its child with rounded corners, so the
        // image follows the card's rounded top corners.
        // ======================================================
        ClipRRect(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(22),
          ), // round only the top
          child: Container(
            color: Color(0xfff1f1f6), // light grey background behind the image
            // ==================================================
            // WIDGET: Hero
            // PURPOSE: Makes the image "fly" smoothly to the detail
            // page. The detail page uses the SAME tag, so Flutter
            // connects the two images. Each product needs its own
            // tag, so we add the product id.
            // ==================================================
            child: Hero(
              tag: 'product-${product.id}',
              // ================================================
              // WIDGET: Image.network
              // PURPOSE: Downloads and shows an image from the internet.
              // ================================================
              child: Image.network(
                product.thumbnail,
                fit: BoxFit.cover, // fill the area, cropping if needed
                // Shown if the image FAILS to load
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.broken_image, color: Colors.grey),
              ),
            ),
          ),
        ),

        // ======================================================
        // LAYER 2: DISCOUNT BADGE
        // WIDGET: Positioned
        // PURPOSE: Places a widget at an exact spot inside a Stack.
        // Here: 10px from the top and 10px from the left.
        // ======================================================
        Positioned(
          top: 10,
          left: 10,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xffff5470), // red-pink
              borderRadius: BorderRadius.circular(20), // pill shape
            ),
            child: Text(
              // toStringAsFixed(0) = no decimals, so 10.5 shows as "-11%"
              "-${product.discountPercentage.toStringAsFixed(0)}%",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),

        // ======================================================
        // LAYER 3: FAVOURITE HEART BUTTON
        // Positioned -> 6px from the top and 6px from the right.
        // ======================================================
        Positioned(
          top: 6,
          right: 6,
          // GestureDetector -> only the heart is tappable here.
          // Because it is on top of the card, tapping the heart does
          // NOT also open the detail page.
          child: GestureDetector(
            onTap: onFavouriteTap,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle, // round white background
              ),
              child: Icon(
                // Filled heart if favourite, outline heart if not
                isFavourite ? Icons.favorite : Icons.favorite_border,
                size: 18,
                color: isFavourite ? Colors.red : Colors.grey,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
