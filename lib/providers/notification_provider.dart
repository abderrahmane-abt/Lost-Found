import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/notification_model.dart';
import 'user_provider.dart';

class NotificationProvider with ChangeNotifier {
  final List<NotificationModel> _notifications = [];
  static const _uuid = Uuid();
  bool _userIsLoggedIn = false;

  List<NotificationModel> get notifications => List.unmodifiable(_notifications..sort((a,b) => b.timestamp.compareTo(a.timestamp)));
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  // Mock method to add notifications for demo purposes
  void addMockNotifications() {
    if (_notifications.isNotEmpty) return;

    _notifications.addAll([
      NotificationModel(
        id: _uuid.v4(),
        type: NotificationType.postApproved,
        title: 'Post Approved!',
        body: 'Your post "Clés de voiture" has been approved and is now live.',
        timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
        relatedId: 'p1',
      ),
      NotificationModel(
        id: _uuid.v4(),
        type: NotificationType.newChatMessage,
        title: 'New Message',
        body: 'Fatima Zahra sent you a message about "Calculatrice scientifique".',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        isRead: true,
        relatedId: 'some_thread_id',
      ),
    ]);
    notifyListeners();
  }

  /// Called by a ProxyProvider to update based on user login status.
  void updateUser(UserProvider userProvider) {
    if (userProvider.isLoggedIn != _userIsLoggedIn) {
      _userIsLoggedIn = userProvider.isLoggedIn;
      if (_userIsLoggedIn) {
        addMockNotifications();
      } else {
        _notifications.clear();
        notifyListeners();
      }
    }
  }

  void markAsRead(String notificationId) {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1 && !_notifications[index].isRead) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      notifyListeners();
    }
  }

  void markAllAsRead() {
    bool changed = false;
    for (var i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
        changed = true;
      }
    }
    if (changed) {
      notifyListeners();
    }
  }
}