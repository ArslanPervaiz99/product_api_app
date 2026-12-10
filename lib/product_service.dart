import 'package:dio/dio.dart';
import 'package:product_api_app/product.dart';

// ============================================================
// SERVICE: ProductService
// PURPOSE: This class is ONLY responsible for talking to the API.
// Keeping network code here (and not inside the screens) makes
// the app cleaner and easier to understand.
// ============================================================
class ProductService {
  // A Dio object. We use it to send requests like GET.
  final Dio _dio = Dio();

  // ----------------------------------------------------------
  // METHOD: getProduct()
  // PURPOSE: Downloads the products and returns them as a list
  // of Product objects.
  // "Future" means the result is NOT ready immediately; we have
  // to wait for the internet. "async/await" lets us wait nicely.
  // ----------------------------------------------------------
  Future<List<Product>> getProduct() async {
    // 1) Send a GET request and wait for the answer.
    final response = await _dio.get('https://dummyjson.com/products');

    // 2) The API answer looks like: { "products": [ ... ], "total": 194 }
    //    So the list we need is inside the key "products".
    final List productJson = response.data['products'];

    // 3) Turn every JSON item into a Product object and return the list.
    return productJson.map((json) => Product.fromJson(json)).toList();
  }
}
