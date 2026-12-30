import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reviso/app/app.dart';
import 'package:reviso/core/constants/app_constants.dart';

void main() {
  testWidgets('RevisoApp renders placeholder home screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: RevisoApp()));

    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text(AppConstants.appTagline), findsOneWidget);
  });
}
