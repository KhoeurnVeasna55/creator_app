class SafeImage {
  static const String _fallback =
      "https://res.cloudinary.com/dplqpbjxg/image/upload/v1763202229/no-image_fxyafk.png";

  static String url(String? imageUrl) {
    // normalize input
    final raw = imageUrl?.trim();

    // 1) null / empty -> fallback
    if (raw == null || raw.isEmpty) {
      return _fallback;
    }

    // 2) ignore dummy values
    if (raw == "string" || raw.contains("example.com")) {
      return _fallback;
    }

    // 3) valid network URL?
    final lower = raw.toLowerCase();
    final looksHttp =
        lower.startsWith("http://") || lower.startsWith("https://");

    if (looksHttp) {
      return raw;
    }

    // 4) anything else (file://, data:, local path, etc) -> fallback
    return _fallback;
  }
}
