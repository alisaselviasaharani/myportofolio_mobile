import 'package:flutter/foundation.dart';
import 'package:myportofolio_mobile/models/notification.dart';
import 'package:myportofolio_mobile/services/app_settings.dart';

class NotificationState extends ChangeNotifier {
  NotificationState(this._settings);

  final AppSettings _settings;

  final List<AppNotification> _items = [];

  int _nextId = 1;

  // terbaru di urutan pertama
  List<AppNotification> get items => List.unmodifiable(_items);

  int get unreadCount => _items.where((item) => !item.read).length;

  bool get isEmpty => _items.isEmpty;

  // false kalau notifikasi dimatikan
  bool add(String title, String body) {
    if (!_settings.notificationsEnabled) {
      return false;
    }

    final notification = AppNotification(
      id: _nextId++,
      title: title,
      body: body,
      createdAt: DateTime.now(),
    );

    _items.insert(0, notification);

    notifyListeners();

    return true;
  }

  void markRead(int id) {
    final index = _items.indexWhere((item) => item.id == id);

    if (index == -1) return;
    if (_items[index].read) return;

    _items[index] = _items[index].copyWith(read: true);

    notifyListeners();
  }

  void markAllRead() {
    if (unreadCount == 0) return;

    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(read: true);
    }

    notifyListeners();
  }

  void remove(int id) {
    final previousLength = _items.length;
    _items.removeWhere((item) => item.id == id);
    if (_items.length != previousLength) {
      notifyListeners();
    }
  }

  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }
}
