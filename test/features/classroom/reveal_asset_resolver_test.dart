import 'package:flutter_test/flutter_test.dart';
import 'package:tapapp/features/classroom/providers/reveal_asset_resolver.dart';

/// On the web, hosting answers 200 with index.html for a file that is not there,
/// so "the file loads" proves nothing. The resolver must look in the asset list.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a unit with a picture gets its own', () async {
    expect(await RevealAssetResolver.resolve(0), 'assets/reveal/1.webp');
    expect(await RevealAssetResolver.resolve(3), 'assets/reveal/4.webp');
  });

  test('a unit with no picture (5 and 6) gets the first one', () async {
    expect(await RevealAssetResolver.resolve(4), 'assets/reveal/1.webp');
    expect(await RevealAssetResolver.resolve(5), 'assets/reveal/1.webp');
  });
}
