import 'package:material_ui/material_ui.dart';
import 'zone3/home_screen.dart';

void main() => runApp(const DateResolverApp());

class DateResolverApp extends StatelessWidget {
  const DateResolverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Date Resolver',
      theme: ThemeData(useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}
