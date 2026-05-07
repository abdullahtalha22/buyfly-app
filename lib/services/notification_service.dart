// lib/services/notification_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static String? get _uid => _auth.currentUser?.uid;

  /// Check if a specific notification type is enabled in settings
  static Future<bool> _isNotificationEnabled(String type) async {
    final uid = _uid;
    if (uid == null) return false;

    try {
      final settingsDoc = await _firestore
          .collection('users')
          .doc(uid)
          .collection('settings')
          .doc('notifications')
          .get();

      if (!settingsDoc.exists) {
        return true; // Default to enabled if settings don't exist
      }

      final data = settingsDoc.data()!;

      // Map notification types to settings keys
      switch (type) {
        case 'cart':
          return data['cart'] ?? true;
        case 'favorite':
          return data['favorite'] ?? true;
        case 'order':
          return data['order'] ?? true;
        default:
          return true; // General notifications always enabled
      }
    } catch (e) {
      if (kDebugMode) debugPrint("Error checking notification settings: $e");
      return true; // Default to enabled on error
    }
  }

  /// Primary API - checks settings before sending notification
  static Future<void> addNotification({
    required String type,
    required String message,
    String? productId,
    String? productName,
    String? imageUrl,
    String? targetScreen,
  }) async {
    final uid = _uid;
    if (uid == null) return;

    // Check if this notification type is enabled
    final isEnabled = await _isNotificationEnabled(type);
    if (!isEnabled) {
      if (kDebugMode) debugPrint("Notification blocked: $type notifications are disabled");
      return;
    }

    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('notifications')
          .add({
        'type': type,
        'message': message,
        'productId': productId,
        'productName': productName,
        'imageUrl': imageUrl,
        'targetScreen': targetScreen ?? _getDefaultTargetScreen(type),
        'timestamp': FieldValue.serverTimestamp(),
        'read': false,
      });

      if (kDebugMode) debugPrint("✅ Notification sent: $type - $message");
    } catch (e) {
      if (kDebugMode) debugPrint("❌ Failed to send notification: $e");
    }
  }

  /// Get default target screen based on notification type
  static String _getDefaultTargetScreen(String type) {
    switch (type) {
      case 'cart':
        return 'cart';
      case 'favorite':
        return 'favorites';
      case 'order':
        return 'orders';
      default:
        return 'home';
    }
  }

  /// Backwards-compatible API for general notifications
  static Future<void> sendNotification({
    required String title,
    required String body,
  }) async {
    await addNotification(
      type: 'general',
      message: body,
      productName: title,
    );
  }

  /// Stream of all notifications ordered by time
  static Stream<QuerySnapshot<Map<String, dynamic>>> getNotificationsStream() {
    final uid = _uid;
    if (uid == null) return const Stream.empty();
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('notifications')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  /// Backwards-compatible alias
  static Stream<QuerySnapshot> getUserNotifications() =>
      getNotificationsStream();

  /// Stream of unread count (for badge)
  static Stream<int> getUnreadCountStream() {
    final uid = _uid;
    if (uid == null) return const Stream.empty();
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('notifications')
        .where('read', isEqualTo: false)
        .snapshots()
        .map((snap) => snap.docs.length);
  }

  /// Mark a single notification as read
  static Future<void> markAsRead(String notificationId) async {
    final uid = _uid;
    if (uid == null) return;
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('notifications')
        .doc(notificationId)
        .update({'read': true});
  }

  /// Mark all unread notifications as read
  static Future<void> markAllAsRead() async {
    final uid = _uid;
    if (uid == null) return;
    final q = await _firestore
        .collection('users')
        .doc(uid)
        .collection('notifications')
        .where('read', isEqualTo: false)
        .get();
    for (final d in q.docs) {
      await d.reference.update({'read': true});
    }
  }

  /// Delete a notification
  static Future<void> deleteNotification(String notificationId) async {
    final uid = _uid;
    if (uid == null) return;
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('notifications')
        .doc(notificationId)
        .delete();
  }
}