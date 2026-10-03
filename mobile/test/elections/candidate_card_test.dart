import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:votechain_mobile/features/elections/data/models/election_model.dart';
import 'package:votechain_mobile/features/elections/domain/entities/candidate.dart';
import 'package:votechain_mobile/features/elections/presentation/widgets/candidate_card.dart';
import 'package:votechain_mobile/features/elections/presentation/widgets/candidate_symbol_tile.dart';
import 'package:votechain_mobile/l10n/generated/app_localizations.dart';
import 'package:votechain_mobile/theme/app_theme.dart';

/// A 1x1 transparent PNG.
const _png =
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';

Future<void> _pump(
  WidgetTester tester,
  Candidate candidate, {
  bool selected = false,
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(
        body: SingleChildScrollView(
          child: CandidateCard(
            candidate: candidate,
            electionTitle: 'Demo',
            selected: selected,
            onSelect: () {},
            onViewProfile: () {},
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  const withImage = Candidate(
    id: '1',
    name: 'Abdullah',
    party: 'IND',
    symbol: 'Pencil',
    symbolImage: _png,
  );
  const withoutImage = Candidate(id: '2', name: 'Usman', symbol: 'Book');

  test('the server field symbolImage is read', () {
    final model = CandidateModel.fromJson({
      '_id': 'abc',
      'name': 'A',
      'symbolImage': _png,
    });
    expect(model.toEntity().symbolImage, _png);
    expect(CandidateModel.fromJson({'_id': 'x', 'name': 'B'}).symbolImage, isNull);
  });

  test('only real picture data counts as an image', () {
    expect(CandidateSymbolTile.hasImage(_png), isTrue);
    expect(CandidateSymbolTile.hasImage(null), isFalse);
    expect(CandidateSymbolTile.hasImage(''), isFalse);
    expect(CandidateSymbolTile.hasImage('http://example.com/a.png'), isFalse);
  });

  testWidgets('the ballot card shows the symbol picture', (tester) async {
    await _pump(tester, withImage);

    expect(find.byType(CandidateSymbolTile), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.textContaining('Election symbol'), findsOneWidget);
    expect(find.textContaining('Pencil'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('without a picture the symbol stays a text line', (tester) async {
    await _pump(tester, withoutImage);

    expect(find.byType(Image), findsNothing);
    expect(find.textContaining('Book'), findsOneWidget);
  });

  testWidgets('a broken picture does not break the card', (tester) async {
    await _pump(
      tester,
      const Candidate(
        id: '3',
        name: 'Broken',
        symbolImage: 'data:image/png;base64,%%%not-base64%%%',
      ),
    );

    expect(find.text('Broken'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the card lays out in Urdu with a picture', (tester) async {
    await _pump(tester, withImage, selected: true, locale: const Locale('ur'));

    expect(find.byType(CandidateSymbolTile), findsOneWidget);
    expect(find.textContaining('انتخابی نشان'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
