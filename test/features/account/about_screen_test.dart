import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:travel_planner/features/account/about_screen.dart';

void main() {
  testWidgets('AboutScreen shows version, mode, env, hosts, and licences', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AboutScreen(
          loadInfo: () async => PackageInfo(
            appName: 'Travel Planner',
            packageName: 'kz.rassul.travelplanner',
            version: '1.0.0',
            buildNumber: '1',
            buildSignature: 'sig',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1.0.0 (1)'), findsOneWidget);
    expect(find.text('debug'), findsOneWidget);
    expect(find.text('local'), findsOneWidget);
    expect(find.text('countries.dev'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('about-licenses-tile')));
    await tester.pumpAndSettle();
    expect(find.byType(LicensePage), findsOneWidget);
  });
}
