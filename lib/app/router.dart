import 'package:atlas/features/map/map_screen.dart';
import 'package:atlas/features/plate/plate_screen.dart';
import 'package:go_router/go_router.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const MapScreen()),
    GoRoute(
      path: '/plate/:id',
      builder: (context, state) => PlateScreen(
        topicId: state.pathParameters['id']!,
        initialTier: state.uri.queryParameters['tier'],
      ),
    ),
  ],
);
