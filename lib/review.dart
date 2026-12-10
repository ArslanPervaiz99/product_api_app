// ============================================================
// MODEL: Review
// PURPOSE: A "model" is a Dart class that holds data.
// One Review object = one customer review of a product.
//
// The API sends reviews as JSON like this:
// { "rating": 4, "comment": "Great!", "reviewerName": "Sam", ... }
// This class turns that JSON into a Dart object we can use.
// ============================================================
class Review {
  // ---------- FIELDS (the data a review holds) ----------
  // "final" means the value can't change after it is created.
  final double rating; // stars given, e.g. 4.0
  final String comment; // the review text
  final String reviewerName; // who wrote it

  // ---------- CONSTRUCTOR ----------
  // Used to create a Review. "required" means we must pass every value.
  Review({
    required this.rating,
    required this.comment,
    required this.reviewerName,
  });

  // ---------- FACTORY: Review.fromJson ----------
  // PURPOSE: Builds a Review from the JSON map the API gives us.
  // The keys ('rating', 'comment', ...) must match the API exactly.
  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      // The API may send rating as int (4) or double (4.5).
      // "as num" accepts both, and .toDouble() makes it a double.
      rating: (json['rating'] as num).toDouble(),
      comment: json['comment'],
      reviewerName: json['reviewerName'],
    );
  }
}
