import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'config/supabase_bootstrap.dart';
import 'features/tasks/data/tasks_repository.dart';
import 'features/tasks/presentation/app_shell.dart';
import 'features/tasks/presentation/tasks_controller.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {}
  await SupabaseBootstrap.init();
  runApp(const ToDoApp());
}

class ToDoApp extends StatelessWidget {
  const ToDoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => TasksRepository()),
        ChangeNotifierProvider(
          create: (ctx) => TasksController(ctx.read<TasksRepository>()),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'To-Do',
        theme: AppTheme.light(),
        home: const AppShell(),
      ),
    );
  }
}
