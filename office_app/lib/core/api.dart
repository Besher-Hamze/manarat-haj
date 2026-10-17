import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  ApiClient._();
  static final instance = ApiClient._();

  static const _prefsKey = 'server_host';
  static const defaultHost = 'localhost:3000';

  Dio? _dio;
  String? token;
  String host = defaultHost;

  Dio get dio {
    _dio ??= _buildDio();
    return _dio!;
  }

  String get baseUrl => toBaseUrl(host);
  String get origin => baseUrl.replaceAll(RegExp(r'/api/?$'), '');

  String media(dynamic path) {
    final s = '$path'.trim();
    if (s.isEmpty || s == 'null') return '';
    if (s.startsWith('http://') || s.startsWith('https://')) return s;
    return '$origin${s.startsWith('/') ? s : '/$s'}';
  }

  Future<String> uploadImage(String filePath) async {
    final name = filePath.split(RegExp(r'[/\\]')).last;
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath, filename: name),
    });
    final res = await dio.post('/uploads', data: form);
    return res.data['url'] as String;
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    token = prefs.getString('token');
    host = prefs.getString(_prefsKey) ?? defaultHost;
    _dio ??= _buildDio();
    _dio!.options.baseUrl = baseUrl;
  }

  Dio _buildDio() {
    final client = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 20),
      ),
    );
    client.interceptors.add(InterceptorsWrapper(onRequest: (o, h) {
      if (token != null) o.headers['Authorization'] = 'Bearer $token';
      h.next(o);
    }));
    return client;
  }

  Future<void> setHost(String raw) async {
    host = normalizeHost(raw);
    _dio ??= _buildDio();
    _dio!.options.baseUrl = baseUrl;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, host);
  }

  Future<void> setToken(String? value) async {
    token = value;
    final prefs = await SharedPreferences.getInstance();
    if (value == null) {
      await prefs.remove('token');
    } else {
      await prefs.setString('token', value);
    }
  }

  static String normalizeHost(String raw) {
    var s = raw.trim();
    if (s.isEmpty) return defaultHost;
    s = s.replaceFirst(RegExp(r'^https?://'), '');
    s = s.replaceAll(RegExp(r'/api/?$'), '');
    s = s.replaceAll(RegExp(r'/$'), '');
    if (!s.contains(':')) s = '$s:3000';
    return s;
  }

  static String toBaseUrl(String host) => 'http://${normalizeHost(host)}/api';
}
