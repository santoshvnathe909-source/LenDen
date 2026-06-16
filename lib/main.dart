import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/remote_service.dart';
import 'services/local_data_source.dart';
import 'services/remote_data_source.dart';
import 'services/repository.dart';
import 'models/app_state.dart';
import 'models/app_models.dart';
import 'theme.dart';
import 'screens/dashboard_screen.dart';
import 'screens/list_screen.dart';
import 'screens/borrower_detail_screen.dart';
import 'screens/provider_detail_screen.dart';
import 'screens/new_transaction_screen.dart';
import 'screens/products_screen.dart';
import 'screens/reports_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive local storage
  final localDataSource = LocalDataSource();
  await localDataSource.init();
  
  // Initialize Firebase remote sync (safe no-op if Firebase not configured)
  await RemoteService().init();
  
  // Create repository with local and remote data sources
  final repository = Repository(
    local: localDataSource,
    remote: RemoteDataSource(),
  );
  
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(repository: repository),
      child: const DairyApp(),
    ),
  );
}

class DairyApp extends StatelessWidget {
  const DairyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Len Den',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      initialRoute: '/',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(
                builder: (_) => const DashboardScreen());

          case '/list':
            final tab = settings.arguments as String? ?? 'borrowers';
            return MaterialPageRoute(
                builder: (_) => ListScreen(tabType: tab));

          case '/borrower-detail':
            final borrower = settings.arguments as Borrower;
            return MaterialPageRoute(
                builder: (_) =>
                    BorrowerDetailScreen(borrower: borrower));

          case '/provider-detail':
            final provider = settings.arguments as DairyProvider;
            return MaterialPageRoute(
                builder: (_) =>
                    ProviderDetailScreen(provider: provider));

          case '/new-transaction':
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
                builder: (_) => NewTransactionScreen(
                      person: args['person'],
                      type: args['type'] as String,
                    ));

          case '/products':
            return MaterialPageRoute(
                builder: (_) => const ProductsScreen());

          case '/reports':
            return MaterialPageRoute(
                builder: (_) => const ReportsScreen());

          default:
            return MaterialPageRoute(
                builder: (_) => const DashboardScreen());
        }
      },
    );
  }
}
