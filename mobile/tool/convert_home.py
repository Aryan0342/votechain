# -*- coding: utf-8 -*-
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
from convlib import L10N, ensure_import, read, sub, write  # noqa: E402

p = 'features/dashboard/presentation/pages/home_dashboard_page.dart'
s = read(p)

s = sub(s, """        title: const Text('Sign out?'),
        content: const Text('You will need to sign in again to vote.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sign out'),
          ),""", """        title: Text(dialogContext.l10n.homeSignOutTitle),
        content: Text(dialogContext.l10n.homeSignOutMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(dialogContext.l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(dialogContext.l10n.homeSignOut),
          ),""")
s = sub(s, "'${_greeting(now)}, ${_firstName(user)}',",
        "_greeting(context.l10n, now, _firstName(context.l10n, user)),")
s = sub(s, "tooltip: 'Sign out',", "tooltip: context.l10n.homeSignOut,")
s = sub(s, """                    ? 'Verified Voter'
                    : 'Voter',""", """                    ? context.l10n.homeVerifiedVoter
                    : context.l10n.homeVoterLabel,""")
s = sub(s, "                'Quick Actions',", "                context.l10n.homeQuickActions,")
s = sub(s, "label: 'Browse Elections',", "label: context.l10n.homeBrowseElections,")
s = sub(s, "label: 'Election Results',", "label: context.l10n.homeElectionResults,")
s = sub(s, """  static String _greeting(DateTime now) {
    if (now.hour < 12) return 'Good Morning';
    if (now.hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  static String _firstName(AuthUser? user) {
    final name = user?.fullName.trim() ?? '';
    if (name.isEmpty) return 'Voter';""", """  static String _greeting(AppLocalizations l10n, DateTime now, String name) {
    if (now.hour < 12) return l10n.homeGreetingMorning(name);
    if (now.hour < 17) return l10n.homeGreetingAfternoon(name);
    return l10n.homeGreetingEvening(name);
  }

  static String _firstName(AppLocalizations l10n, AuthUser? user) {
    final name = user?.fullName.trim() ?? '';
    if (name.isEmpty) return l10n.homeVoterFallback;""")
s = sub(s, "label: verified ? 'Identity Verified' : 'Verification pending',",
        "label: verified\n                ? context.l10n.homeBadgeVerified\n                : context.l10n.homeBadgePending,")
s = sub(s, """                ? 'Your Identity is Verified'
                : 'Your identity is under review',""", """                ? context.l10n.homeIdentityVerifiedTitle
                : context.l10n.homeIdentityReviewTitle,""")
s = sub(s, "_CheckRow(label: 'Identity verified', done: verified),",
        "_CheckRow(label: context.l10n.homeCheckIdentity, done: verified),")
s = sub(s, "label: 'Face registered',", "label: context.l10n.homeCheckFace,")
s = sub(s, "label: 'Eligible to vote',", "label: context.l10n.homeCheckEligible,")
s = sub(s, "label: 'Active',", "label: context.l10n.homeStatActive,")
s = sub(s, "label: 'Upcoming',", "label: context.l10n.homeStatUpcoming,")
s = sub(s, "label: 'Voted',", "label: context.l10n.homeStatVoted,")
s = ensure_import(s, p, L10N)
write(p, s)
print('home done')
