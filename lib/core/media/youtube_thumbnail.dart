/// The picture YouTube has for a video. It is 4:3 with black bars above and
/// below the 16:9 picture, so show it with `BoxFit.cover` in a 16:9 box.
String youtubeThumbnailUrl(String youtubeId) =>
    'https://img.youtube.com/vi/$youtubeId/hqdefault.jpg';
