import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/core/router/link_entry.dart';

void main() {
  // The WhatsApp template button URL is https://<app-host>/{{1}}, so the code
  // arrives as the path. The hash form /#/l/<code> keeps working.
  test('a code in the path opens the link screen', () {
    expect(
      initialLocationFor(Uri.parse('https://app.example/AbC123xy')),
      '/l/AbC123xy',
    );
    expect(
      initialLocationFor(Uri.parse('https://app.example/AbC123xy/')),
      '/l/AbC123xy',
    );
  });

  test('WhatsApp adds ?fbclid=… to the link: the code is still found', () {
    expect(
      initialLocationFor(
        Uri.parse(
          'https://app.example/AIAG-W5LE-FDKD-4LYZ-ADAR-BAJJ-S'
          '?fbclid=IwdHNhZgAAAAJwZ_abc&utm=x',
        ),
      ),
      '/l/AIAG-W5LE-FDKD-4LYZ-ADAR-BAJJ-S',
    );
  });

  test('the hash form is left to the router', () {
    expect(
      initialLocationFor(Uri.parse('https://app.example/#/l/AbC123xy')),
      isNull,
    );
    expect(
      initialLocationFor(Uri.parse('http://localhost:8080/#/l/AbC123xy')),
      isNull,
    );
  });

  test('no code, files and other paths are ignored', () {
    for (final url in [
      'https://app.example/',
      'https://app.example',
      'https://app.example/index.html',
      'https://app.example/a/b',
      'https://app.example/#/gallery',
    ]) {
      expect(initialLocationFor(Uri.parse(url)), isNull, reason: url);
    }
  });

  // Feedback-ready message (product team, 11 Dec): the backend adds the child to
  // the link as ?st_id=<student id>. WhatsApp adds its own fbclid after it.
  test('the child in the link is kept: ?st_id=<id>', () {
    expect(
      initialLocationFor(Uri.parse('https://app.example/AbC123xy?st_id=ST001')),
      '/l/AbC123xy?st_id=ST001',
    );
    expect(
      initialLocationFor(
        Uri.parse('https://app.example/AbC123xy?st_id=ST001&fbclid=IwdHNh'),
      ),
      '/l/AbC123xy?st_id=ST001',
    );
  });

  test('an empty or odd st_id is dropped, the code still opens', () {
    for (final q in ['?st_id=', '?st_id=%20', '?fbclid=x']) {
      expect(
        initialLocationFor(Uri.parse('https://app.example/AbC123xy$q')),
        '/l/AbC123xy',
        reason: q,
      );
    }
  });
}
