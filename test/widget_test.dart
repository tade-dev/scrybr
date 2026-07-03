import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:scrybr/app.dart';
import 'package:scrybr/features/corpus/presentation/widgets/corpus_sidebar.dart';

void main() {
  testWidgets('shows Scrybr shell', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ScrybrApp());
    await tester.pumpAndSettle();

    expect(find.text('Scrybr'), findsOneWidget);
    expect(find.byType(CorpusSidebar), findsOneWidget);
  });
}
