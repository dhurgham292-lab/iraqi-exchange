
import 'package:flutter/material.dart';
import '../services/business_review_service.dart';

class BusinessReviewsScreen extends StatefulWidget {
  final String businessId;

  const BusinessReviewsScreen({
    super.key,
    required this.businessId,
  });

  @override
  State<BusinessReviewsScreen> createState() =>
      _BusinessReviewsScreenState();
}

class _BusinessReviewsScreenState
    extends State<BusinessReviewsScreen> {
  final BusinessReviewService _service = BusinessReviewService();
  final TextEditingController _commentController =
      TextEditingController();

  static const Color darkGreen = Color(0xFF123D30);
  static const Color green = Color(0xFF16865B);
  static const Color gold = Color(0xFFD6AD55);

  List<dynamic> _reviews = [];
  int _selectedRating = 5;
  bool _loading = true;
  bool _submitting = false;
  double _averageRating = 0;

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _loadReviews() async {
    try {
      final result = await _service.getReviews(widget.businessId);

      if (!mounted) return;

      final ratings = result
          .map((item) => double.tryParse(
                (item['rating'] ?? 0).toString(),
              ) ?? 0)
          .where((rating) => rating > 0)
          .toList();

      setState(() {
        _reviews = result;
        _averageRating = ratings.isEmpty
            ? 0
            : ratings.reduce((a, b) => a + b) / ratings.length;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _message('تعذر تحميل التقييمات: $e');
    }
  }

  Future<void> _submitReview() async {
    if (_commentController.text.trim().isEmpty) {
      _message('يرجى كتابة تعليقك');
      return;
    }

    setState(() => _submitting = true);

    try {
      await _service.addReview(
        businessId: widget.businessId,
        rating: _selectedRating,
        comment: _commentController.text.trim(),
      );

      if (!mounted) return;

      _commentController.clear();
      _selectedRating = 5;

      _message('تم إرسال تقييمك للمراجعة');
      await _loadReviews();
    } catch (e) {
      _message('تعذر إرسال التقييم: $e');
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _stars(
    int rating, {
    double size = 25,
    bool interactive = false,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final selected = index < rating;

        return GestureDetector(
          onTap: interactive
              ? () => setState(() => _selectedRating = index + 1)
              : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Icon(
              selected ? Icons.star : Icons.star_border,
              color: gold,
              size: size,
            ),
          ),
        );
      }),
    );
  }

  String _date(dynamic value) {
    if (value == null) return '';
    try {
      final date = DateTime.parse(value.toString()).toLocal();
      return '${date.year}/${date.month}/${date.day}';
    } catch (_) {
      return '';
    }
  }

  Widget _reviewCard(dynamic review) {
    final item = Map<String, dynamic>.from(review as Map);

    final name = item['user_name']?.toString() ??
        item['name']?.toString() ??
        'مستخدم';

    final rating =
        int.tryParse((item['rating'] ?? 0).toString()) ?? 0;

    final comment = item['comment']?.toString() ?? '';

    final date = _date(
      item['created_at'] ?? item['createdAt'],
    );

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFE3F1E8),
                  child: Icon(Icons.person, color: green),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(
                      color: darkGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (date.isNotEmpty)
                  Text(
                    date,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 9),
            _stars(rating, size: 19),
            if (comment.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                comment,
                style: const TextStyle(height: 1.6),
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
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F7F3),
        appBar: AppBar(
          title: const Text('تقييمات المنشأة'),
          centerTitle: true,
          backgroundColor: darkGreen,
          foregroundColor: Colors.white,
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _loadReviews,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: darkGreen,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'متوسط تقييم العملاء',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _averageRating.toStringAsFixed(1),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 35,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          _stars(_averageRating.round(), size: 26),
                          const SizedBox(height: 6),
                          Text(
                            '${_reviews.length} تقييم',
                            style: const TextStyle(
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    const Text(
                      'أضف تقييمك',
                      style: TextStyle(
                        color: darkGreen,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Card(
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('اختر عدد النجوم'),
                            const SizedBox(height: 8),
                            _stars(
                              _selectedRating,
                              size: 34,
                              interactive: true,
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: _commentController,
                              maxLines: 4,
                              maxLength: 500,
                              textDirection: TextDirection.rtl,
                              decoration: InputDecoration(
                                hintText: 'اكتب تجربتك مع المنشأة...',
                                filled: true,
                                fillColor: const Color(0xFFF1F7F3),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                onPressed: _submitting
                                    ? null
                                    : _submitReview,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: green,
                                  foregroundColor: Colors.white,
                                ),
                                child: Text(
                                  _submitting
                                      ? 'جارٍ الإرسال...'
                                      : 'إرسال التقييم',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    const Text(
                      'آراء العملاء',
                      style: TextStyle(
                        color: darkGreen,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),

                    const SizedBox(height: 12),

                    if (_reviews.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(
                          child: Text('لا توجد تقييمات حتى الآن'),
                        ),
                      )
                    else
                      ..._reviews.map(_reviewCard),
                  ],
                ),
              ),
      ),
    );
  }
}
