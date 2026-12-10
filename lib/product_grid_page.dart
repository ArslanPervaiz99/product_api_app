// ============================================================
// WIDGET: ProductGridPage (StatefulWidget)
// PURPOSE: The home screen. It shows a header with a search box
// and a grid of product cards.
//
// "Stateful" = the screen has data that changes (the product list,
// the search text, loading, errors, favourites).
// ============================================================
import 'package:material_ui/material_ui.dart';
import 'package:product_api_app/main.dart';
import 'package:product_api_app/product.dart';
import 'package:product_api_app/product_card.dart';
import 'package:product_api_app/product_detail_page.dart';
import 'package:product_api_app/product_service.dart';

class ProductGridPage extends StatefulWidget {
  const ProductGridPage({super.key});

  // Creates the State object that holds the changing data
  @override
  State<StatefulWidget> createState() {
    return _ProductGridPageState();
  }
}

// ============================================================
// STATE CLASS: _ProductGridPageState
// PURPOSE: Holds the data of the home screen and builds its UI.
// The "_" at the start means it is private to this file.
// ============================================================
class _ProductGridPageState extends State<ProductGridPage> {
  // ---------- STATE VARIABLES (values that can change) ----------
  final ProductService _service = ProductService(); // our API helper
  List<Product> _products = []; // all products downloaded from the API

  String _search = ''; // text typed in the search box

  final Set<int> _favourites =
      {}; // ids of favourite products (a Set has no duplicates)

  bool _isLoading = true; // true while we wait for the internet
  String _error = ''; // error message ('' means no error)

  // ----------------------------------------------------------
  // METHOD: initState()
  // PURPOSE: Runs ONCE when the screen is first created.
  // We start downloading the products here.
  // ----------------------------------------------------------
  @override
  void initState() {
    super.initState();
    _loadProduct();
  }

  // ----------------------------------------------------------
  // METHOD: _loadProduct()
  // PURPOSE: Downloads the products and updates the screen.
  // It is also used by the refresh and Retry buttons.
  // ----------------------------------------------------------
  Future<void> _loadProduct() async {
    // Step 1: show the loading skeleton and clear any old error
    setState(() {
      _isLoading = true;
      _error = '';
    });

    // try/catch: "try" runs the risky code, "catch" runs if it fails
    try {
      // Step 2: ask the service for the products and wait for them
      final products = await _service.getProduct();

      // Step 3 (success): save the products and stop loading
      setState(() {
        _products = products;
        _isLoading = false;
      });
    } catch (e) {
      // Step 3 (failure): save the error message and stop loading
      setState(() {
        _error = "Something Went Wrong: $e";
        _isLoading = false;
      });
    }
  }

  // ----------------------------------------------------------
  // GETTER: _visibleProducts
  // PURPOSE: The list we actually show in the grid.
  // No search text -> all products.
  // Search text -> only products whose title contains that text
  // (lowercase on both sides so "PHONE" matches "phone").
  // ----------------------------------------------------------
  List<Product> get _visibleProducts {
    if (_search.isEmpty) return _products;

    return _products
        .where(
          (prod) => prod.title.toLowerCase().contains(_search.toLowerCase()),
        )
        .toList();
  }

  // ----------------------------------------------------------
  // METHOD: build()
  // PURPOSE: Describes the whole screen. Flutter calls it again
  // every time setState() is used.
  // ----------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    // ==========================================================
    // WIDGET: Scaffold
    // PURPOSE: The basic page layout (gives us a body area).
    // ==========================================================
    return Scaffold(
      // ========================================================
      // WIDGET: Column
      // PURPOSE: Puts the header on top and the body below it.
      // ========================================================
      body: Column(
        children: [
          _buildHeader(), // purple header with title and search box
          // Expanded makes the body use ALL the remaining height
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  // ============================================================
  // SECTION: Header
  // ============================================================

  // ----------------------------------------------------------
  // WIDGET METHOD: _buildHeader()
  // PURPOSE: The purple gradient header with the title
  // "Discover", a refresh button and the search box.
  // ----------------------------------------------------------
  Widget _buildHeader() {
    // ==========================================================
    // WIDGET: Container
    // PURPOSE: A box we can color, round and size. Here it is the
    // purple background of the header.
    // ==========================================================
    return Container(
      width: double.infinity, // full screen width
      decoration: const BoxDecoration(
        // Gradient = a color that fades from one color to another
        gradient: LinearGradient(
          colors: [kPrimary, kPrimaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        // Round only the bottom corners
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      // ========================================================
      // WIDGET: SafeArea
      // PURPOSE: Keeps content away from the phone's status bar /
      // notch. bottom: false -> only protect the top.
      // ========================================================
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsetsGeometry.fromLTRB(
            20,
            12,
            20,
            20,
          ), // space: left, top, right, bottom
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, // align to the left
            children: [
              // ================================================
              // WIDGET: Row (title area + refresh button)
              // PURPOSE: Puts the title on the left and the
              // refresh button on the right.
              // ================================================
              Row(
                children: [
                  // Expanded -> the titles take all space except the button
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Discover",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w800, // extra bold
                          ),
                        ),
                        SizedBox(height: 2), // tiny gap
                        Text(
                          "Product Loaded with DIO",
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),

                  // ============================================
                  // WIDGET: IconButton (refresh)
                  // PURPOSE: A tappable icon. Tapping it downloads
                  // the products again.
                  // ============================================
                  IconButton(
                    onPressed: _loadProduct,
                    icon: Icon(Icons.refresh, color: Colors.white),
                  ),
                ],
              ),
              SizedBox(height: 16), // gap between the title and the search box
              // ================================================
              // WIDGET: Search box (Container + TextField)
              // The Container gives the white rounded background.
              // ================================================
              // searched Box
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                // ==============================================
                // WIDGET: TextField
                // PURPOSE: Lets the user type text.
                // onChanged runs on EVERY letter typed: we save the
                // text in _search and setState redraws the grid, so
                // the products are filtered live.
                // ==============================================
                child: TextField(
                  onChanged: (value) => setState(() => _search = value),
                  decoration: const InputDecoration(
                    hintText: "Search Product...", // grey text shown when empty
                    prefixIcon: Icon(
                      Icons.search,
                      color: Colors.grey,
                    ), // icon on the left
                    border: InputBorder.none, // no outline (the Container already has the shape)
                    contentPadding: EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SECTION: Body (loading / error / empty / grid)
  // ============================================================

  // ----------------------------------------------------------
  // WIDGET METHOD: _buildBody()
  // PURPOSE: Decides WHAT to show under the header. The checks
  // run from top to bottom and the first match wins:
  //   1. still loading        -> skeleton (grey placeholder cards)
  //   2. an error happened    -> error message with Retry button
  //   3. nothing matches      -> "No Product Found" message
  //   4. otherwise            -> the grid of product cards
  // ----------------------------------------------------------
  Widget _buildBody() {
    // 1) Loading
    if (_isLoading) {
      return const _SkeletonGrid();
    }

    // 2) Error
    // FIX: was `_error.isEmpty`, which is inverted
    // (isNotEmpty = "there IS an error message")
    if (_error.isNotEmpty) {
      return _buildMsg(
        icon: Icons.wifi_off_rounded,
        title: "Couldn't Load Products",
        message: _error,
        showRetry: true, // show the Retry button
      );
    }

    // 3) No results (for example the search matches nothing)
    if (_visibleProducts.isEmpty) {
      return _buildMsg(
        icon: Icons.search_off_rounded,
        title: "No Product Found",
        message: "Try searching for something else.",
        showRetry: false, // retrying would not help here
      );
    }

    // 4) Show the products
    // ==========================================================
    // WIDGET: GridView.builder
    // PURPOSE: A scrollable grid. "builder" means it only creates
    // the cards that are visible on screen, so it stays fast even
    // with many products.
    // ==========================================================
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      // FIX: itemCount was missing (it tells the grid how many items exist)
      itemCount: _visibleProducts.length,

      // gridDelegate = the grid's layout rules
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // 2 cards per row
        crossAxisSpacing: 14, // horizontal gap between cards
        mainAxisSpacing: 14, // vertical gap between cards
        childAspectRatio: 0.72, // card shape: width / height
      ),

      // itemBuilder runs once for each card. "index" is its position (0, 1, 2...).
      itemBuilder: (context, index) {
        final product = _visibleProducts[index];

        // ======================================================
        // WIDGET: ProductCard (our own widget, product_card.dart)
        // PURPOSE: One product tile in the grid.
        // ======================================================
        return ProductCard(
          product: product,
          isFavourite: _favourites.contains(product.id), // is the heart filled?
          // Runs when the heart on the card is tapped:
          // add the id to favourites, or remove it if already there.
          onFavouriteTap: () {
            setState(() {
              if (_favourites.contains(product.id)) {
                _favourites.remove(product.id);
              } else {
                _favourites.add(product.id);
              }
            });
          },

          // Runs when the card itself is tapped: open the detail page.
          onTap: () {
            // Navigator.push puts a new screen on top of this one.
            // Navigator.pop (used on the detail page) removes it again.
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailPage(
                  product: product, // which product to show
                  isFavourite: _favourites.contains(
                    product.id,
                  ), // current heart state
                  // The detail page calls this when ITS heart is tapped,
                  // so this grid's favourites stay in sync.
                  onFavouriteChanged: (fav) {
                    setState(() {
                      if (fav) {
                        _favourites.add(product.id);
                      } else {
                        _favourites.remove(product.id);
                      }
                    });
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ----------------------------------------------------------
  // WIDGET METHOD: _buildMsg()
  // PURPOSE: A reusable centered message (icon + title + text and
  // an optional Retry button). We use it for BOTH the error screen
  // and the "No Product Found" screen, so we write it only once.
  // ----------------------------------------------------------
  Widget _buildMsg({
    required IconData icon, // big icon on top
    required String title, // bold heading
    required String message, // small text under the heading
    required bool showRetry, // true -> show the Retry button
  }) {
    // ==========================================================
    // WIDGET: LayoutBuilder
    // PURPOSE: Tells us how much space is available
    // (constraints.maxHeight) so we can center the message
    // vertically in that space.
    // ==========================================================
    return LayoutBuilder(
      builder: (context, constraints) {
        const padding = EdgeInsets.symmetric(horizontal: 32, vertical: 24);

        // ========================================================
        // WIDGET: SingleChildScrollView
        // PURPOSE: Makes the content scrollable so it never
        // overflows on small screens or when the keyboard is open.
        // ========================================================
        return SingleChildScrollView(
          padding: padding,
          // ======================================================
          // WIDGET: ConstrainedBox
          // PURPOSE: Forces a minimum height equal to the free space,
          // so the Column below can sit in the vertical center.
          // ======================================================
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight - padding.vertical,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center, // center vertically
              mainAxisSize: MainAxisSize.min,
              children: [
                // Big grey icon
                Icon(icon, size: 56, color: Colors.grey.shade400),
                const SizedBox(height: 6),

                // Heading
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),

                // Message text (max 3 lines, then "...")
                Text(
                  message,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.black54, fontSize: 13),
                ),

                // "if" inside a list: these widgets appear only when showRetry is true
                if (showRetry) const SizedBox(height: 16),
                if (showRetry)
                  // ==========================================
                  // WIDGET: ElevatedButton.icon (Retry)
                  // PURPOSE: A filled button with an icon and text.
                  // Tapping it tries to download the products again.
                  // ==========================================
                  ElevatedButton.icon(
                    onPressed: _loadProduct,
                    label: const Text("Retry"),
                    icon: Icon(Icons.refresh),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimary,
                      foregroundColor: Colors.white, // text and icon color
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ============================================================
// WIDGET: _SkeletonGrid (StatelessWidget)
// PURPOSE: A "loading skeleton": a grid of grey placeholder cards
// shown while the products are downloading. It looks nicer than a
// blank screen and tells the user that content is coming.
// It is private ("_") because only this file uses it.
// ============================================================
class _SkeletonGrid extends StatelessWidget {
  const _SkeletonGrid();

  @override
  Widget build(BuildContext context) {
    // Same grid layout as the real grid, so nothing "jumps" when the data arrives
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      physics: const NeverScrollableScrollPhysics(), // the skeleton cannot be scrolled
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 0.72,
      ),
      // Builds one grey placeholder card for each grid position
      itemBuilder: (context, index) {
        // ======================================================
        // WIDGET: Container (the white card shape)
        // ======================================================
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ================================================
              // WIDGET: Expanded + DecoratedBox (fake image area)
              // PURPOSE: A big grey rectangle where the product
              // image will be.
              // ================================================
              const Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(0xFFEDEDF3), // light grey
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(22), // round only the top corners
                    ),
                  ),
                  child: SizedBox(width: double.infinity),
                ),
              ),

              // ================================================
              // Fake text lines (three grey bars)
              // PURPOSE: Stand in for the category, title and price.
              // ================================================
              const Padding(
                padding: EdgeInsets.all(12),
                child: Column(
                  children: [
                    _GreyBar(width: 60, height: 8), // fake category
                    SizedBox(height: 10),
                    _GreyBar(width: 110, height: 12), // fake title
                    SizedBox(height: 10),
                    _GreyBar(width: 70, height: 12), // fake price
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================
// WIDGET: _GreyBar (StatelessWidget)
// PURPOSE: One small rounded grey bar. It is the building block of
// the skeleton: it pretends to be a line of text that is loading.
// ============================================================
class _GreyBar extends StatelessWidget {
  const _GreyBar({required this.width, required this.height});

  final double width; // how wide the bar is
  final double height; // how tall the bar is

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFEDEDF3),
        borderRadius: BorderRadius.circular(6), // softly rounded corners
      ),
    );
  }
}
