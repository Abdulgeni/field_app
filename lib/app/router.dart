import 'package:field_app/app/routes.dart';
import 'package:field_app/features/forms/forms_page.dart';
import 'package:field_app/features/map/map_page.dart';
import 'package:field_app/features/map/offline_regions_page.dart';
import 'package:field_app/features/records/record_editor_page.dart';
import 'package:field_app/features/records/records_page.dart';
import 'package:field_app/features/review/conflict_history_page.dart';
import 'package:field_app/features/review/review_queue_page.dart';
import 'package:field_app/features/forms/form_builder_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

GoRouter buildRouter() {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.home,
        builder: (BuildContext context, GoRouterState state) =>
            const FormsPage(),
        routes: <RouteBase>[
          GoRoute(
            path: 'review',
            builder: (BuildContext context, GoRouterState state) =>
                const ReviewQueuePage(),
          ),
          GoRoute(
            path: 'history',
            builder: (BuildContext context, GoRouterState state) =>
                const ConflictHistoryPage(),
          ),
          GoRoute(
            path: 'map',
            builder: (BuildContext context, GoRouterState state) =>
                const MapPage(),
            routes: <RouteBase>[
              GoRoute(
                path: 'offline',
                builder: (BuildContext context, GoRouterState state) =>
                    const OfflineRegionsPage(),
              ),
            ],
          ),
          // Form builder route

          GoRoute(

            path: 'forms/new',

            builder: (BuildContext context, GoRouterState state) =>

                const FormBuilderPage(),

          ),

          GoRoute(
            path: 'forms/:formId',
            builder: (BuildContext context, GoRouterState state) =>
                RecordsPage(formId: state.pathParameters['formId'] ?? ''),
            routes: <RouteBase>[
              GoRoute(
                path: 'records/new',
                builder: (BuildContext context, GoRouterState state) =>
                    RecordEditorPage(
                      formId: state.pathParameters['formId'] ?? '',
                    ),
              ),
              GoRoute(
                path: 'records/:recordId',
                builder: (BuildContext context, GoRouterState state) =>
                    RecordEditorPage(
                      formId: state.pathParameters['formId'] ?? '',
                      recordId: state.pathParameters['recordId'],
                    ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

final Provider<GoRouter> routerProvider = Provider<GoRouter>((Ref ref) {
  final GoRouter router = buildRouter();
  ref.onDispose(router.dispose);
  return router;
});
