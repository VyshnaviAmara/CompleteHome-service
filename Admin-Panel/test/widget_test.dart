import 'package:admin_panel/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Admin panel loads dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const AdminPanelApp());
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Home Services Admin'), findsWidgets);
  });
}
