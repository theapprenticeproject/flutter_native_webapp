import '../../l10n/gen/app_localizations.dart';

/// The category of a course (`vrt`, see `normalizeVertical`) as a word a child
/// reads. Null when there is none or it is not known: the code is never shown.
String? subjectLabel(AppLocalizations l, String? vertical) =>
    switch (vertical) {
      'science-lab' => l.subjectScience,
      'arts' => l.subjectArts,
      'coding' => l.subjectCoding,
      'financial-literacy' => l.subjectFinLit,
      _ => null,
    };
