import 'package:flexeon/app.dart';
import 'package:flexeon/services/supabase_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('renders login screen on bootstrap', (tester) async {
    final service = SupabaseService();
    await service.initialize();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [supabaseServiceProvider.overrideWithValue(service)],
        child: const FlexeonApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign in'), findsWidgets);
  });
}
