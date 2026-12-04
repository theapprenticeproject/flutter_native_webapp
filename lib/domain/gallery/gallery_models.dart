/// The student's initials, from a name: the first letter of the first and the
/// last word (for example "Durva Sibling" is "DS"). The Gallery shows initials
/// only, never the name (R-85).
///
/// shortcut: the first character of a word is its first code point. A Hindi
/// letter with a mark on it may lose the mark. Use grapheme clusters when
/// that matters.
String initialsOf(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  if (words.isEmpty) return '?';
  String first(String w) => String.fromCharCode(w.runes.first).toUpperCase();
  final list = words.toList();
  return list.length == 1
      ? first(list.first)
      : first(list.first) + first(list.last);
}

/// "Priya Sharma" becomes "Priya S." (Figma, product tracker 11 and 13).
String shortNameOf(String name) {
  final w = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((x) => x.isNotEmpty)
      .toList();
  if (w.isEmpty) return '';
  String head(String x) => String.fromCharCode(x.runes.first).toUpperCase();
  final first = head(w.first) + String.fromCharCodes(w.first.runes.skip(1));
  return w.length == 1 ? first : '$first ${head(w.last)}.';
}

/// One piece of other students' work in the Gallery. Only valid work comes here
/// (R-59). It shows the initials in the avatar and the short name ("Priya S.").
class GalleryItem {
  const GalleryItem({
    required this.submissionId,
    required this.initials,
    required this.isVideo,
    required this.url,
    this.name = '',
  });

  final String submissionId;
  final String initials;
  final String name;
  final bool isVideo;

  /// A short-lived signed link to the file in R2.
  final String url;

  factory GalleryItem.fromJson(Map<String, dynamic> json) => GalleryItem(
    submissionId:
        (json['submission_id'] ?? json['key'] ?? _idFromUrl(json['url']))
            as String,
    initials: initialsOf((json['display_name'] as String?) ?? ''),
    name: shortNameOf((json['display_name'] as String?) ?? ''),
    isVideo: json['media_type'] == 'video',
    url: (json['url'] as String?) ?? '',
  );
}

/// One page of the Gallery.
class GalleryPage {
  const GalleryPage({required this.items, required this.cursor});

  final List<GalleryItem> items;

  /// Ask for the next page with this. Null: there is no more.
  final String? cursor;

  bool get hasMore => cursor != null && cursor!.isNotEmpty;
}

// The Worker sends no id yet. The path (without the changing signature) is stable.
String _idFromUrl(Object? url) => Uri.tryParse('$url')?.path ?? '';
