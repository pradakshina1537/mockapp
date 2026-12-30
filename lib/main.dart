import 'package:material_ui/material_ui.dart';
import 'package:mockapp/app.dart';
import 'package:mockapp/services/progress_storage_service.dart';
import 'package:mockapp/state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final ProgressStorageService storage = await ProgressStorageService.create();
  final AppState appState = AppState(storage: storage);
  await appState.hydrate();
  runApp(HeritageQuizApp(appState: appState));
}
