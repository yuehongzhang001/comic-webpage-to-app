import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:webtoapp/app.dart';

void main() {
  testWidgets('app boots to the library page', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: WebToAppApp()));
    await tester.pump();

    expect(find.text('书架'), findsOneWidget);
  });
}
