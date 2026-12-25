import '../../core/cache/cache_keys.dart';
import '../../core/cache/local_cache.dart';

/// The "Welcome back" screen shows once for each student on the phone (product
/// team, 8 Dec). A reset of the student's saved data shows it again.
bool welcomeSeen(LocalCache cache, String learnerId) =>
    cache.getForeverRaw(CacheKeys.welcomeSeen(learnerId)) != null;

Future<void> markWelcomeSeen(LocalCache cache, String learnerId) =>
    cache.setForeverRaw(CacheKeys.welcomeSeen(learnerId), {'seen': true});
