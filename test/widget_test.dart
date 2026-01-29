import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sheet_music_scanner/app.dart';

void main() {
  testWidgets('App loads successfully', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: SheetMusicApp(),
      ),
    );

    // Verify the app title is displayed
    expect(find.text('Sheet Music Scanner'), findsOneWidget);
  });
}
