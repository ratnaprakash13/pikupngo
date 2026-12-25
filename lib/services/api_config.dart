class ApiConfig {
  static String get baseUrl {
    // Point to the hosted Web API directly as localhost is not in use
    return 'https://api.pikupngo.com';
  }

  /// S3 Cloud Storage base URL for loading item & vehicle images over the internet
  static String get s3AssetsUrl {
    return 'https://pickup-app-assets.s3.us-east-1.amazonaws.com';
  }

  /// Converts a local asset path to a remote S3 network URL
  static String getAssetUrl(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    final cleanPath = path.replaceFirst(RegExp(r'^assets/'), '').replaceFirst(RegExp(r'^/'), '');
    return '$s3AssetsUrl/$cleanPath';
  }
}
