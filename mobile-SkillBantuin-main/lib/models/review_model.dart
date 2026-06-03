class ReviewModel {
  final int? projectId;
  final String? projectTitle;
  final int? rating;
  final String? comment;
  final DateTime? reviewedAt;
  final Map<String, dynamic>? client;
  final Map<String, dynamic>? freelancer;

  ReviewModel({
    this.projectId,
    this.projectTitle,
    this.rating,
    this.comment,
    this.reviewedAt,
    this.client,
    this.freelancer,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      projectId: json['project_id'] != null ? int.tryParse(json['project_id'].toString()) : null,
      projectTitle: json['project_title'] as String?,
      rating: json['rating'] != null ? int.tryParse(json['rating'].toString()) : null,
      comment: json['comment'] as String?,
      reviewedAt: json['reviewed_at'] != null ? DateTime.tryParse(json['reviewed_at'].toString()) : null,
      client: json['client'] is Map ? Map<String, dynamic>.from(json['client'] as Map) : null,
      freelancer: json['freelancer'] is Map ? Map<String, dynamic>.from(json['freelancer'] as Map) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'project_id': projectId,
      'project_title': projectTitle,
      'rating': rating,
      'comment': comment,
      'reviewed_at': reviewedAt?.toIso8601String(),
      'client': client,
      'freelancer': freelancer,
    };
  }
}
