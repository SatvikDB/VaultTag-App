class ApiConfig {
  static const String baseUrl = 'http://10.39.233.126:3000/api';
  static const String rootUrl = 'http://10.39.233.126:3000';

  static String getImageUrl(String? path) {
    if (path == null || path.isEmpty) return 'https://via.placeholder.com/300';
    if (path.startsWith('http')) return path;
    
    // Handle cases where the path might be an absolute system path from the backend
    String cleanPath = path;
    if (path.contains('/uploads/')) {
      cleanPath = '/uploads/' + path.split('/uploads/').last;
    } else if (!path.startsWith('/')) {
      cleanPath = '/' + path;
    }
    
    return '$rootUrl$cleanPath';
  }
}
