import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_track/main.dart';

void main() {
  testWidgets('LaundryTrackApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const LaundryTrackApp());
    expect(find.textContaining('LaundryTrack'), findsWidgets);
  });
}
