import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'providers/supply_share_provider.dart';
import 'services/local_storage_service.dart';
import 'services/supply_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await LocalStorageService.create();
  final repository = SupplyRepository(storage);
  final provider = SupplyShareProvider(repository);
  runApp(SupplyShareApp(provider: provider));
}
