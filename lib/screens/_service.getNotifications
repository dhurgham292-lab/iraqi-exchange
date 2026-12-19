
import 'package:flutter/material.dart';
import '../services/notification_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState
    extends State<NotificationsScreen> {
  final NotificationService _service = NotificationService();

  static const Color darkGreen = Color(0xFF123D30);
  static const Color green = Color(0xFF16865B);
  static const Color gold = Color(0xFFD6AD55);

  List<dynamic> _notifications = [];
  bool _loading = true;
  bool _markingAll = false;
  String? _error;
  String? _markingId;

  int get _unreadCount {
    return _notifications.where((entry) {
      final item = Map<String, dynamic>.from(entry as Map);
      return item['is_read'] != true &&
          item['read_at'] == null;
    }).length;
  }

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await _service.getNotifications(limit: 100);

      if (!mounted) return;

      setState(() {
        _notifications = result;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _markAsRead(dynamic entry) async {
    final item = Map<String, dynamic>.from(entry as Map);
    final id = item['id']?.toString();

    if (id == null || id.isEmpty) return;

    if (item['is_read'] == true || item['read_at'] != null) {
      return;
    }

    setState(() => _markingId = id);

    try {
      await _service.markAsRead(id);

      if (!mounted) return;

      setState(() {
        final index = _notifications.indexWhere((notification) {
          final current =
              Map<String, dynamic>.from(notification as Map);
          return current['id']?.toString() == id;
        });

        if (index != -1) {
          final current = Map<String, dynamic>.from(
            _notifications[index] as Map,
          );
          current['is_read'] = true;
          _notifications[index] = current;
        }

        _markingId = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _markingId = null);
      _message('تعذر تحديث الإشعار: $e');
    }
  }

  Future<void> _markAllAsRead() async {
    if (_unreadCount == 0 || _markingAll) return;

    setState(() => _markingAll = true);

    try {
      await _service.markAllAsRead();

      if (!mounted) return;

      setState(() {
        _notifications = _notifications.map((entry) {
          final item = Map<String, dynamic>.from(entry as Map);
          item['is_read'] = true;
          item['read_at'] ??= DateTime.now().toIso8601String();
          return item;
        }).toList();

        _markingAll = false;
      });

      _message('تم تحديد جميع الإشعارات كمقروءة');
    } catch (e) {
      if (!mounted) return;
      setState(() => _markingAll = false);
      _message('تعذر تحديث الإشعارات: $e');
    }
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  String _formatDate(dynamic value) {
    if (value == null) return '';

    try {
      final date = DateTime.parse(value.toString()).toLocal();
      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final hour = date.hour.toString().padLeft(2, '0');
      final minute = date.minute.toString().padLeft(2, '0');

      return '$day/$month/${date.year} - $hour:$minute';
    } catch (_) {
      return value.toString();
    }
  }

  IconData _notificationIcon(String type) {
    switch (type) {
      case 'price_change':
        return Icons.trending_up;
      case 'subscription':
        return Icons.card_membership;
      case 'review':
        return Icons.star;
      case 'business':
        return Icons.store;
      case 'security':
        return Icons.security;
      default:
        return Icons.notifications;
    }
  }

  Widget _notificationCard(dynamic entry) {
    final item = Map<String, dynamic>.from(entry as Map);

    final id = item['id']?.toString();
    final title =
        item['title']?.toString() ?? 'إشعار جديد';
    final message =
        item['message']?.toString() ?? '';
    final type = item['type']?.toString() ?? '';
    final date = _formatDate(
      item['created_at'] ?? item['createdAt'],
    );

    final isRead = item['is_read'] == true ||
        item['read_at'] != null;

    final isMarking = id != null && _markingId == id;

    return Card(
      color: isRead ? Colors.white : const Color(0xFFE8F4EC),
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: isRead || isMarking
            ? null
            : () => _markAsRead(entry),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFFDDEDE3),
                child: Icon(
                  _notificationIcon(type),
                  color: green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              color: darkGreen,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        if (!isRead)
                          const CircleAvatar(
                            radius: 4,
                            backgroundColor: green,
                          ),
                      ],
                    ),
                    if (message.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        message,
                        style: const TextStyle(
                          color: Colors.black87,
                          height: 1.5,
                        ),
                      ),
                    ],
                    if (date.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        date,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (isMarking)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              else if (!isRead)
                const Icon(
                  Icons.circle,
                  color: gold,
                  size: 10,
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F7F3),
        appBar: AppBar(
          title: const Text('الإشعارات'),
          centerTitle: true,
          backgroundColor: darkGreen,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              onPressed: _loadNotifications,
              icon: const Icon(Icons.refresh),
              tooltip: 'تحديث',
            ),
          ],
        ),
        body: _loading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 42,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'تعذر تحميل الإشعارات\n$_error',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton(
                            onPressed: _loadNotifications,
                            child: const Text('إعادة المحاولة'),
                          ),
                        ],
                      ),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadNotifications,
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: darkGreen,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.notifications_active,
                                color: gold,
                                size: 30,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'سجل الإشعارات',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      'غير المقروءة: $_unreadCount',
                                      style: const TextStyle(
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (_unreadCount > 0)
                                TextButton(
                                  onPressed: _markingAll
                                      ? null
                                      : _markAllAsRead,
                                  child: Text(
                                    _markingAll
                                        ? 'جارٍ التحديث'
                                        : 'قراءة الكل',
                                    style: const TextStyle(
                                      color: gold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        if (_notifications.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(35),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.notifications_none,
                                  size: 55,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'لا توجد إشعارات حالياً',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          )
                        else
                          ..._notifications.map(_notificationCard),
                      ],
                    ),
                  ),
      ),
    );
  }
}
