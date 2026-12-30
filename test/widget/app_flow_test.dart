import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:suitmedia_mobile_test/core/theme/app_theme.dart';
import 'package:suitmedia_mobile_test/data/services/user_api_service.dart';
import 'package:suitmedia_mobile_test/providers/user_provider.dart';
import 'package:suitmedia_mobile_test/ui/screens/first_screen.dart';

Widget _buildTestApp(UserProvider provider) {
  return ChangeNotifierProvider<UserProvider>.value(
    value: provider,
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: const FirstScreen(),
    ),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Three-screen app flow', () {
    testWidgets('shows minimalist snackbar on empty input and dismisses on close',
        (tester) async {
      final provider = UserProvider(
        apiService: UserApiService(
          client: MockClient((_) async => http.Response('{}', 200)),
        ),
      );
      addTearDown(provider.dispose);

      await tester.pumpWidget(_buildTestApp(provider));

      await tester.tap(find.text('CHECK'));
      await tester.pumpAndSettle();
      expect(
        find.text('Please enter text in Palindrome to check'),
        findsOneWidget,
      );

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(
        find.text('Please enter text in Palindrome to check'),
        findsNothing,
      );

      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();
      expect(find.text('Please enter your name'), findsOneWidget);
    });

    testWidgets('displays exact palindrome dialog messages', (tester) async {
      final provider = UserProvider(
        apiService: UserApiService(
          client: MockClient((_) async => http.Response('{}', 200)),
        ),
      );
      addTearDown(provider.dispose);

      await tester.pumpWidget(_buildTestApp(provider));

      final palindromeField = find.byType(TextField).at(1);

      await tester.enterText(palindromeField, 'kasur rusak');
      await tester.tap(find.text('CHECK'));
      await tester.pumpAndSettle();
      expect(find.text('isPalindrome'), findsOneWidget);

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      await tester.enterText(palindromeField, 'suitmedia');
      await tester.tap(find.text('CHECK'));
      await tester.pumpAndSettle();
      expect(find.text('not palindrome'), findsOneWidget);
    });

    testWidgets(
        'navigates through all 3 screens and updates existing Second Screen',
        (tester) async {
      final client = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'page': 1,
            'per_page': 10,
            'total': 2,
            'total_pages': 1,
            'data': [
              {
                'id': 1,
                'email': 'george.bluth@reqres.in',
                'first_name': 'George',
                'last_name': 'Bluth',
                'avatar': '',
              },
              {
                'id': 2,
                'email': 'janet.weaver@reqres.in',
                'first_name': 'Janet',
                'last_name': 'Weaver',
                'avatar': '',
              },
            ],
          }),
          200,
        );
      });

      final provider = UserProvider(
        apiService: UserApiService(client: client, apiKey: 'test-key'),
      );
      addTearDown(provider.dispose);

      await tester.pumpWidget(_buildTestApp(provider));

      await tester.enterText(find.byType(TextField).first, 'Maxwell');
      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();

      expect(find.text('Second Screen'), findsOneWidget);
      expect(find.text('Welcome'), findsOneWidget);
      expect(find.text('Maxwell'), findsOneWidget);
      expect(find.text('Selected User Name'), findsOneWidget);

      await tester.tap(find.text('Choose a User'));
      await tester.pumpAndSettle();

      expect(find.text('Third Screen'), findsOneWidget);
      expect(find.text('George Bluth'), findsOneWidget);
      expect(find.text('george.bluth@reqres.in'), findsOneWidget);
      expect(find.text('Janet Weaver'), findsOneWidget);

      await tester.tap(find.text('Janet Weaver'));
      await tester.pumpAndSettle();

      expect(find.text('Second Screen'), findsOneWidget);
      expect(find.text('Janet Weaver'), findsOneWidget);

      // Popping once must return directly to First Screen (no duplicate Second Screen)
      await tester.tap(find.byIcon(Icons.chevron_left_rounded));
      await tester.pumpAndSettle();
      expect(find.text('CHECK'), findsOneWidget);
    });

    testWidgets('renders empty state when API returns empty list',
        (tester) async {
      final client = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'page': 1,
            'per_page': 10,
            'total': 0,
            'total_pages': 1,
            'data': <dynamic>[],
          }),
          200,
        );
      });

      final provider = UserProvider(
        apiService: UserApiService(client: client),
      );
      addTearDown(provider.dispose);

      await tester.pumpWidget(_buildTestApp(provider));

      await tester.enterText(find.byType(TextField).first, 'Maxwell');
      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Choose a User'));
      await tester.pumpAndSettle();

      expect(find.text('No Users Found'), findsOneWidget);
    });
  });
}
