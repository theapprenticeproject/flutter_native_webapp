import 'package:flutter/services.dart' show AssetManifest, rootBundle;

class RevealAssetResolver {
  RevealAssetResolver._();

  static const String _basePath = 'assets/reveal';
  static const String _fallbackAsset = '$_basePath/1.webp';

  // The list of the app's files, not a try to load: on the web the hosting
  // answers 200 with index.html for a missing file, so a load "works" for it.
  static final Future<AssetManifest> _manifest =
      AssetManifest.loadFromAssetBundle(rootBundle);

  static Future<String> resolve(int unitIndex) async {
    final candidate = '$_basePath/${unitIndex + 1}.webp';
    final exists = (await _manifest).listAssets().contains(candidate);
    return exists ? candidate : _fallbackAsset;
  }
}
