import 'package:flutter/material.dart';

import '../../models/review_model.dart';
import '../../services/marketplace_service.dart';
import '../../widgets/auth_flow_widgets.dart';

class ReviewHistoryScreen extends StatefulWidget {
  final String title;
  final Future<List<ReviewModel>> Function() fetcher;

  const ReviewHistoryScreen({required this.title, required this.fetcher, super.key});

  @override
  State<ReviewHistoryScreen> createState() => _ReviewHistoryScreenState();
}

class _ReviewHistoryScreenState extends State<ReviewHistoryScreen> {
  late Future<List<ReviewModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.fetcher();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      backgroundColor: const Color(0xFFF8FAFC),
      body: FutureBuilder<List<ReviewModel>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            final isUnauthenticated = snapshot.error is Exception;
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Gagal memuat riwayat: ${snapshot.error}'),
              ),
            );
          }

          final reviews = snapshot.data ?? <ReviewModel>[];

          if (reviews.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text('Belum ada riwayat ulasan', style: Theme.of(context).textTheme.bodyLarge),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            itemCount: reviews.length,
            itemBuilder: (context, index) {
              final r = reviews[index];
              final author = r.client ?? r.freelancer;
              final authorName = author?['name']?.toString() ?? 'Pengguna';
              final dateText = r.reviewedAt != null ? r.reviewedAt!.toLocal().toString().split(' ').first : '-';

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(authorName, style: const TextStyle(fontWeight: FontWeight.w800)),
                          ),
                          Text(dateText, style: const TextStyle(color: AuthFlowPalette.textSecondary, fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: List.generate(
                          5,
                          (i) => Icon(
                            i < (r.rating ?? 0) ? Icons.star_rounded : Icons.star_border_rounded,
                            color: const Color(0xFFFFB020),
                            size: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(r.comment ?? '-', style: const TextStyle(color: AuthFlowPalette.textSecondary)),
                      const SizedBox(height: 8),
                      if (r.projectTitle != null)
                        Text('Proyek: ${r.projectTitle}', style: const TextStyle(fontSize: 12, color: AuthFlowPalette.textSecondary)),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
