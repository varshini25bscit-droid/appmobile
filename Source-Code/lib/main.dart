import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'providers/auth_provider.dart';
import 'providers/supply_share_provider.dart';
import 'services/local_auth_service.dart';
import 'services/local_storage_service.dart';
import 'services/supply_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await LocalStorageService.create();
  final repository = SupplyRepository(storage);
  final authService = LocalAuthService(storage);
  final provider = SupplyShareProvider(repository);
  final authProvider = AuthProvider(authService);
  runApp(SupplyShareApp(provider: provider, authProvider: authProvider));
}
