//============================================================
// MODEL: Product
// PURPOSE: Holds all the data of ONE product.
// The API sends products as JSON; this class converts that JSON
// into a Dart object so the rest of the app can use it easily
// (for example: product.title, product.price).
// ============================================================
import 'package:product_api_app/review.dart';

class Product {
  // ---------- FIELDS (the data a product holds) ----------
  // "final" means the value can't change after it is created.
  final int id; // unique number of the product
  final String title; // product name
  final String description; // long text about the product
  final String category; // e.g. "beauty", "groceries"
  final String brand; // brand name (some products have none)
  final double price; // current price
  final double discountPercentage; // discount in %, e.g. 10.5
  final double rating; // average stars
  final int stock; // how many items are left
  final String thumbnail; // image link
  final String shippingInformation; // e.g. "Ships in 1 week"
  final String warrantyInformation; // e.g. "1 year warranty"
  final String returnPolicy; // e.g. "30 days return policy"
  final List<Review> reviews; // list of customer reviews

  // ---------- CONSTRUCTOR ----------
  // Creates a Product. Every value is "required", so we must
  // pass all of them when we create one.
  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.brand,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.thumbnail,
    required this.shippingInformation,
    required this.warrantyInformation,
    required this.returnPolicy,
    required this.reviews,
  });

  // ---------- GETTER: oldPrice ----------
  // PURPOSE: Works out the price BEFORE the discount.
  // Example: price 90 with 10% discount -> old price 100.
  // The detail page shows it crossed out.
  double get oldPrice => price / (1 - discountPercentage / 100);

  // ---------- FACTORY: Product.fromJson ----------
  // PURPOSE: Builds a Product from the JSON map sent by the API.
  // Each key in quotes (like 'title') must match the API's key exactly.
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      category: json['category'],

      // "??" means: if the value is missing (null), use 'No Brand' instead.
      brand: json['brand'] ?? 'No Brand',

      // The API may send a number as int (10) or double (10.5).
      // "as num" accepts both, and .toDouble() makes it a double.
      price: (json['price'] as num).toDouble(),
      discountPercentage: (json['discountPercentage'] as num).toDouble(),
      rating: (json['rating'] as num).toDouble(),

      stock: json['stock'],
      thumbnail: json['thumbnail'],
      shippingInformation: json['shippingInformation'],
      warrantyInformation: json['warrantyInformation'],
      returnPolicy: json['returnPolicy'],

      // The API sends the reviews as a list of maps.
      // .map() goes through each one and turns it into a Review object,
      // then .toList() collects them into a List<Review>.
      reviews: (json['reviews'] as List)
          .map((prodReviews) => Review.fromJson(prodReviews))
          .toList(),
    );
  }
}
