
import 'package:flutter/material.dart';
import '../l10n/app_locale.dart';
import '../services/favorites_service.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  static const Color darkGreen = Color(0xFF123D30);
  static const Color green = Color(0xFF16865B);
  static const Color gold = Color(0xFFD6AD55);

  List<dynamic> _favorites = [];
  bool _loading = true;
  String? _error;
  String? _removingId;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await FavoritesService.getFavorites();

      if (!mounted) return;

      setState(() {
        _favorites = result;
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

  String _businessId(Map<String, dynamic> item) {
    return (item['business_id'] ?? item['id'] ?? '').toString();
  }

  Future<void> _removeFavorite(Map<String, dynamic> item) async {
    final id = _businessId(item);
    if (id.isEmpty) return;

    setState(() => _removingId = id);

    try {
      await FavoritesService.removeFavorite(id);

      if (!mounted) return;

      setState(() {
        _favorites.removeWhere(
          (entry) => _businessId(
            Map<String, dynamic>.from(entry as Map),
          ) == id,
        );
        _removingId = null;
      });

      _message('تمت إزالة المنشأة من المفضلة');
    } catch (e) {
      if (!mounted) return;
      setState(() => _removingId = null);
      _message('تعذرت إزالة المنشأة: $e');
    }
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  Widget _favoriteCard(dynamic entry) {
    final item = Map<String, dynamic>.from(entry as Map);

    final id = _businessId(item);
    final name = item['business_name']?.toString() ??
        item['name']?.toString() ??
        item['shop_name']?.toString() ??
        'منشأة';

    final type = item['business_type']?.toString() ??
        item['type']?.toString() ??
        '';

    final governorate = item['governorate']?.toString() ?? '';
    final address = item['address']?.toString() ?? '';
    final phone = item['phone']?.toString() ?? '';
    final whatsapp = item['whatsapp']?.toString() ?? '';

    final rating = item['rating']?.toString() ??
        item['average_rating']?.toString();

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFE3F1E8),
                  child: Icon(
                    type == 'gold'
                        ? Icons.diamond_outlined
                        : Icons.currency_exchange,
                    color: green,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(
                      color: darkGreen,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'إزالة من المفضلة',
                  onPressed: _removingId == id
                      ? null
                      : () => _removeFavorite(item),
                  icon: _removingId == id
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(
                          Icons.favorite,
                          color: Colors.red,
                        ),
                ),
              ],
            ),
            if (governorate.isNotEmpty || address.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 17,
                    color: green,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      [governorate, address]
                          .where((value) => value.isNotEmpty)
                          .join(' - '),
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ],
            if (rating != null) ...[
              const SizedBox(height: 7),
              Row(
                children: [
                  const Icon(Icons.star, color: gold, size: 18),
                  const SizedBox(width: 4),
                  Text(rating),
                ],
              ),
            ],
            if (phone.isNotEmpty) ...[
              const SizedBox(height: 7),
              Row(
                children: [
                  const Icon(
                    Icons.phone_outlined,
                    color: green,
                    size: 17,
                  ),
                  const SizedBox(width: 7),
                  Text(phone),
                ],
              ),
            ],
            if (whatsapp.isNotEmpty) ...[
              const SizedBox(height: 7),
              Row(
                children: [
                  const Icon(
                    Icons.chat_outlined,
                    color: green,
                    size: 17,
                  ),
                  const SizedBox(width: 7),
                  Text(whatsapp),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: ['ar', 'ku', 'fa'].contains(Localizations.localeOf(context).languageCode) ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F7F3),
        appBar: AppBar(
          title: Text(tx(context, 'المفضلة')),
          centerTitle: true,
          backgroundColor: darkGreen,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              onPressed: _loadFavorites,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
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
                            'تعذر تحميل المفضلة\n$_error',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton(
                            onPressed: _loadFavorites,
                            child: const Text('إعادة المحاولة'),
                          ),
                        ],
                      ),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadFavorites,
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
                                Icons.favorite,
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
                                      'منشآتك المفضلة',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 17,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      '${_favorites.length} من 3 منشآت',
                                      style: const TextStyle(
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '${_favorites.length}/3',
                                style: const TextStyle(
                                  color: gold,
                                  fontSize: 21,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        if (_favorites.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(35),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.favorite_border,
                                  size: 55,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'لم تضف أي منشأة إلى المفضلة بعد',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          )
                        else
                          ..._favorites.map(_favoriteCard),
                      ],
                    ),
                  ),
      ),
    );
  }
}
