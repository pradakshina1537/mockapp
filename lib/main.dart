import 'package:material_ui/material_ui.dart';
import 'package:mockapp/app.dart';
import 'package:mockapp/theme/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final ThemeController themeController = await ThemeController.load();
  runApp(MockApp(themeController: themeController));
}
