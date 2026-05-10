import 'package:flutter_test/flutter_test.dart';
import 'package:ohho/main.dart';

void main() {
  testWidgets('renders splash branding', (tester) async {
    await tester.pumpWidget(const OhhoApp());

    expect(find.text('OHHO'), findsOneWidget);
    expect(find.text('Premium Food Delivery'), findsOneWidget);
  });
}
