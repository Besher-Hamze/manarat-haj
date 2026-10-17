import 'package:flutter/foundation.dart';
import 'api.dart';

class Session extends ChangeNotifier {
  Map<String, dynamic>? user;
  Map<String, dynamic>? office;
  bool loading = true;

  Future<void> boot() async {
    await ApiClient.instance.init();
    if (ApiClient.instance.token != null) {
      try {
        final res = await ApiClient.instance.dio.get('/auth/me');
        user = Map<String, dynamic>.from(res.data);
        if (user?['role'] == 'OFFICE') {
          try {
            final o = await ApiClient.instance.dio.get('/offices/me');
            office = Map<String, dynamic>.from(o.data);
          } catch (_) {}
        }
      } catch (_) {
        await ApiClient.instance.setToken(null);
      }
    }
    loading = false;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final res = await ApiClient.instance.dio.post('/auth/login', data: {'email': email, 'password': password});
    if (res.data['user']['role'] != 'OFFICE') {
      throw Exception('هذا التطبيق خاص بالمكاتب المعتمدة');
    }
    await ApiClient.instance.setToken(res.data['accessToken']);
    user = Map<String, dynamic>.from(res.data['user']);
    try {
      final o = await ApiClient.instance.dio.get('/offices/me');
      office = Map<String, dynamic>.from(o.data);
    } catch (_) {}
    notifyListeners();
  }

  Future<void> registerOffice(Map<String, dynamic> data) async {
    final res = await ApiClient.instance.dio.post('/auth/register-office', data: data);
    await ApiClient.instance.setToken(res.data['accessToken']);
    user = Map<String, dynamic>.from(res.data['user']);
    office = Map<String, dynamic>.from(res.data['office']);
    notifyListeners();
  }

  Future<void> setServer(String host) async {
    await ApiClient.instance.setHost(host);
    notifyListeners();
  }

  String get serverHost => ApiClient.instance.host;

  Future<void> logout() async {
    await ApiClient.instance.setToken(null);
    user = null;
    office = null;
    notifyListeners();
  }
}
