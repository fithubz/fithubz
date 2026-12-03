import 'package:flutter_test/flutter_test.dart';

import 'package:fithubz/app.dart';

void main() {
  testWidgets('App starts and shows the navigation', (tester) async {
    await tester.pumpWidget(const FitHubzApp());

    expect(find.text('Home'), findsWidgets);
    expect(find.text('Workouts'), findsWidgets);
    expect(find.text('Progress'), findsWidgets);
    expect(find.text('Profile'), findsWidgets);
  });
}
