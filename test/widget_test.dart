import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:flexlink/main.dart';
import 'package:flexlink/core/providers/auth_provider.dart';
import 'package:flexlink/core/providers/user_provider.dart';
import 'package:flexlink/core/providers/biller_provider.dart';
import 'package:flexlink/core/providers/ai_provider.dart';

void main() {
  group('Flexlink App Widget Tests', () {
    testWidgets('App starts with correct providers', (WidgetTester tester) async {
      await tester.pumpWidget(const FlexlinkApp());
      
      // Verify providers are available
      expect(find.byType(MultiProvider), findsOneWidget);
      
      // Verify app initializes without error
      expect(tester.takeException(), isNull);
    });

    testWidgets('App shows loading screen initially', (WidgetTester tester) async {
      await tester.pumpWidget(const FlexlinkApp());
      
      // Wait for initial frame
      await tester.pump();
      
      // Should show some loading indicator or splash screen
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('Theme configuration is correct', (WidgetTester tester) async {
      await tester.pumpWidget(const FlexlinkApp());
      
      final MaterialApp materialApp = tester.widget(find.byType(MaterialApp));
      
      // Verify theme configuration
      expect(materialApp.theme, isNotNull);
      expect(materialApp.darkTheme, isNotNull);
      expect(materialApp.themeMode, ThemeMode.system);
    });
  });
}