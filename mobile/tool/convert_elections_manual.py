# -*- coding: utf-8 -*-
"""Hand-written parts of the elections migration (interpolated strings etc.)."""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(__file__))
from convlib import ERRORS, L10N, ensure_import, read, sub, write  # noqa: E402

E = 'features/elections/presentation/'

# ---- election details ----------------------------------------------------
p = E + 'pages/election_details_page.dart'
s = read(p)
s = sub(s, "ElectionFormatters.phaseLabel(election.phase)",
        "ElectionFormatters.phaseLabel(context.l10n, election.phase)")
s = sub(s, """            label: 'Voting starts '
                '${ElectionFormatters.dateTime(election.startDate)}',""",
        """            label: context.l10n.actionVotingStarts(
              ElectionFormatters.dateTime(election.startDate),
            ),""")
write(p, s)

# ---- badges ----------------------------------------------------------------
p = E + 'widgets/election_badges.dart'
s = read(p)
s = sub(s, "label ?? ElectionFormatters.phaseLabel(phase)",
        "label ?? ElectionFormatters.phaseLabel(context.l10n, phase)")
write(p, s)

# ---- election card ---------------------------------------------------------
p = E + 'widgets/election_card.dart'
s = read(p)
s = sub(s, "ElectionFormatters.timing(election, now)",
        "ElectionFormatters.timing(context.l10n, election, now)")
s = sub(s, """                      '${election.candidates.length} '
                      '${election.candidates.length == 1 ? 'candidate' : 'candidates'}',""",
        "                      context.l10n.electionCandidates(\n                        election.candidates.length,\n                      ),")
s = sub(s, "label: 'Starts ${ElectionFormatters.dateTime(election.startDate)}',",
        "label: context.l10n.actionStarts(\n            ElectionFormatters.dateTime(election.startDate),\n          ),")
write(p, s)

# ---- results ----------------------------------------------------------------
p = E + 'pages/election_results_page.dart'
s = read(p)
s = sub(s, """              '${results.totalVotes} '
              '${results.totalVotes == 1 ? 'vote' : 'votes'} cast',""",
        "              context.l10n.resultsVotesCast(results.totalVotes),")
s = sub(s, "'${result.votes} ${result.votes == 1 ? 'vote' : 'votes'}',",
        "context.l10n.resultsVotes(result.votes),")
s = sub(s, "semanticsLabel: '${result.name} share',",
        "semanticsLabel: context.l10n.resultsShare(result.name),")
write(p, s)

# ---- candidates -----------------------------------------------------------
p = E + 'widgets/candidate_card.dart'
s = read(p)
s = sub(s, "label: '${candidate.name}${selected ? ', selected' : ''}',",
        "label: selected\n          ? context.l10n.candidateSelectedSemantics(candidate.name)\n          : candidate.name,")
s = sub(s, "'Symbol: ${candidate.symbol}',",
        "context.l10n.candidateSymbol(candidate.symbol!),")
write(p, s)

p = E + 'pages/candidate_profile_page.dart'
s = read(p)
s = sub(s, "label: 'Symbol: ${candidate.symbol}',",
        "label: context.l10n.candidateSymbol(candidate.symbol!),")
write(p, s)

# ---- list filter chips -----------------------------------------------------
p = E + 'providers/election_list_filter.dart'
s = read(p)
s = sub(s, """enum ElectionListFilter {
  all('All'),
  active('Active'),
  upcoming('Upcoming'),
  ended('Ended');

  const ElectionListFilter(this.label);

  final String label;
""", """enum ElectionListFilter {
  all,
  active,
  upcoming,
  ended;

  /// The chip text in the voter's language.
  String label(AppLocalizations l10n) {
    switch (this) {
      case ElectionListFilter.all:
        return l10n.filterAll;
      case ElectionListFilter.active:
        return l10n.filterActive;
      case ElectionListFilter.upcoming:
        return l10n.filterUpcoming;
      case ElectionListFilter.ended:
        return l10n.filterEnded;
    }
  }
""")
s = ensure_import(s, p, L10N)
write(p, s)

p = E + 'pages/elections_list_page.dart'
s = read(p)
s = sub(s, "label: Text(filter.label),", "label: Text(filter.label(context.l10n)),")
write(p, s)

# ---- receipt: uppercase label --------------------------------------------------
p = E + 'pages/vote_receipt_page.dart'
s = read(p)
s = sub(s, "'RECEIPT ISSUER',", "context.l10n.receiptIssuer.toUpperCase(),")
write(p, s)

# ---- verification review dialog ----------------------------------------------
p = 'features/verification/presentation/pages/review_extracted_info_page.dart'
s = read(p)
s = sub(s, "title: Text('Edit $fieldLabel'),", "title: Text(context.l10n.reviewEditTitle(fieldLabel)),")
write(p, s)

# ---- letter spacing: drop it for Urdu -------------------------------------------
for path in (
    E + 'pages/confirm_vote_page.dart',
    E + 'pages/vote_receipt_page.dart',
    E + 'widgets/candidate_card.dart',
    'features/face_registration/presentation/widgets/face_processing_widgets.dart',
    'features/verification/presentation/widgets/cnic_scan_visual.dart',
):
    s = read(path)
    s, n = re.subn(r'letterSpacing: ([0-9.]+),', r'letterSpacing: context.tracking(\1),', s)
    s = ensure_import(s, path, 'theme/app_typography.dart')
    write(path, s)
    print(path, n)

print('elections manual done')
