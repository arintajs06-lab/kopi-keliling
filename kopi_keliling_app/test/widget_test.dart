import 'package:flutter_test/flutter_test.dart';
import 'package:kopi_keliling_app/main.dart';

void main() {
  testWidgets('Landing screen appears', (WidgetTester tester) async {
    await tester.pumpWidget(const KopiKelilingApp());

    expect(find.text('RacikRute'), findsOneWidget);
    expect(find.text('Masuk ke Aplikasi'), findsOneWidget);
  });
}
