import '../../../../core/network/dio_client.dart';
import '../../domain/models/notification_model.dart';

class NotificationsRepository {
  final DioClient _dioClient;

  NotificationsRepository(this._dioClient);

  Future<NotificationModel> createNotification(
    Map<String, dynamic> notificationData,
  ) async {
    try {
      final response = await _dioClient.post(
        '/notifications',
        data: notificationData,
      );
      return NotificationModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to create notification: $e');
    }
  }

  Future<List<NotificationModel>> getNotifications({
    String? userId,
    bool? isRead,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (userId != null) queryParams['userId'] = userId;
      if (isRead != null) queryParams['isRead'] = isRead;

      final response = await _dioClient.get(
        '/notifications',
        queryParameters: queryParams,
      );

      return (response.data as List)
          .map((notification) => NotificationModel.fromJson(notification))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch notifications: $e');
    }
  }

  Future<NotificationModel> getNotificationById(String id) async {
    try {
      final response = await _dioClient.get('/notifications/$id');
      return NotificationModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to fetch notification: $e');
    }
  }

  Future<NotificationModel> markAsRead(String id) async {
    try {
      final response = await _dioClient.patch('/notifications/$id/read');
      return NotificationModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to mark notification as read: $e');
    }
  }

  Future<NotificationModel> updateNotification(
    String id,
    Map<String, dynamic> notificationData,
  ) async {
    try {
      final response = await _dioClient.patch(
        '/notifications/$id',
        data: notificationData,
      );
      return NotificationModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to update notification: $e');
    }
  }

  Future<NotificationModel> deleteNotification(String id) async {
    try {
      final response = await _dioClient.delete('/notifications/$id');
      return NotificationModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to delete notification: $e');
    }
  }
}
