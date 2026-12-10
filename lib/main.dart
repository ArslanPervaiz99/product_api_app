import 'package:material_ui/material_ui.dart';
import 'package:product_api_app/product_grid_page.dart';

// ============================================================
// FUNCTION: main()
// PURPOSE: Every Dart/Flutter app starts here.
// runApp() takes the first widget and shows it on the screen.
// ============================================================
void main() {
  runApp(const MyApp());
}

// ============================================================
// APP COLORS (global constants)
// PURPOSE: We keep our colors in one place. Other files import
// main.dart and use kPrimary, kPrimaryLight and kBackground.
// If you want to change the app color, change it only here.
// ============================================================
const Color kPrimary = Color(0xff6c4df6); // main purple color
const Color kPrimaryLight = Color(
  0xff9b7bff,
); // lighter purple (used in gradients)
const Color kBackground = Color(0xfff4f5fa); // light grey screen background

// ============================================================
// WIDGET: MyApp (StatelessWidget)
// PURPOSE: The root widget of the whole app.
// "Stateless" means it has no data that changes over time.
// ============================================================
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ==========================================================
    // WIDGET: MaterialApp
    // PURPOSE: Sets up the app: title, theme, and first screen.
    // ==========================================================
    return MaterialApp(
      title: "Product Api App", // app name (used by the system)
      debugShowCheckedModeBanner: false, // hides the red "DEBUG" ribbon
      // THEME: default look of every screen
      theme: ThemeData(
        useMaterial3: true, // use the newer Material 3 design
        scaffoldBackgroundColor:
            kBackground, // background color for all Scaffolds
        colorScheme: ColorScheme.fromSeed(
          seedColor: kPrimary,
        ), // creates a color set from our purple
      ),

      // HOME: the first screen the user sees
      home: ProductGridPage(),
    );
  }
}
