import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class RelativeTimeLabel extends StatelessWidget {
  final DateTime date;
  final TextStyle? style;
  final String? prefix;

  const RelativeTimeLabel({
    super.key,
    required this.date,
    this.style,
    this.prefix,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final difference = now.difference(date);
    final days = difference.inDays;

    String dateText;

    if (days == 0 && now.day == date.day) {
      dateText = localizations.today;
    } else if (days == 1 || (days == 0 && now.day != date.day)) {
       // difference.inDays is 0 if < 24 hours but across midnight, usually handled by calendar check.
       // Robust check:
       final yesterday = now.subtract(const Duration(days: 1));
       if (date.year == yesterday.year && date.month == yesterday.month && date.day == yesterday.day) {
         dateText = localizations.yesterday;
       } else if (now.day == date.day) {
         // Should be covered by first if, just fallback
         dateText = localizations.today;
       } else {
         // It's seemingly yesterday if < 24h but different day, or just small diff.
         // Let's simplify: if < 2 days
         dateText = localizations.yesterday;
       }
    } else if (days < 7) {
      dateText = localizations.daysAgo(days);
    } else {
      dateText = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    }
    
    // Better logic for today/yesterday using pure calendar dates
    final justDate = DateTime(date.year, date.month, date.day);
    final todayDate = DateTime(now.year, now.month, now.day);
    final diffDays = todayDate.difference(justDate).inDays;

    if (diffDays == 0) {
      dateText = localizations.today;
    } else if (diffDays == 1) {
      dateText = localizations.yesterday;
    } else if (diffDays < 7) {
      dateText = localizations.daysAgo(diffDays); 
    } else {
      dateText = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    }

    return Text(
      prefix != null ? "$prefix $dateText" : dateText,
      style: style,
    );
  }
}
