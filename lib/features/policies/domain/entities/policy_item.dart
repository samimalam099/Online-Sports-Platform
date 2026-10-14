class PolicyItem {
  final String id;
  final String type;
  final String title;
  final String description;
  final String versionId;
  final String version;
  final String summary;
  final String content;
  final String? contentHindi;
  final DateTime effectiveDate;
  final bool isMandatory;
  final bool hasAccepted;

  const PolicyItem({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.versionId,
    required this.version,
    required this.summary,
    required this.content,
    this.contentHindi,
    required this.effectiveDate,
    this.isMandatory = true,
    this.hasAccepted = false,
  });

  factory PolicyItem.fromJson(Map<String, dynamic> rawJson) {
    final json = (rawJson['data'] is Map)
        ? Map<String, dynamic>.from(rawJson['data'] as Map)
        : rawJson;
    final latestVer = json['latestVersion'] as Map<String, dynamic>?;
    final dateStr = latestVer?['effectiveDate'] ?? json['effectiveDate'];
    DateTime effective = DateTime.now();
    if (dateStr != null) {
      effective = DateTime.tryParse(dateStr.toString()) ?? DateTime.now();
    }

    return PolicyItem(
      id: (json['id'] ?? json['documentId'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      versionId: (json['versionId'] ?? latestVer?['id'] ?? '').toString(),
      version: (json['version'] ?? latestVer?['version'] ?? '1.0').toString(),
      summary: (json['summary'] ?? latestVer?['summary'] ?? '').toString(),
      content: (json['content'] ?? '').toString(),
      contentHindi: json['contentHindi']?.toString(),
      effectiveDate: effective,
      isMandatory: json['isMandatory'] != false,
      hasAccepted: json['hasAccepted'] == true,
    );
  }

  PolicyItem copyWith({
    String? id,
    String? type,
    String? title,
    String? description,
    String? versionId,
    String? version,
    String? summary,
    String? content,
    String? contentHindi,
    DateTime? effectiveDate,
    bool? isMandatory,
    bool? hasAccepted,
  }) {
    return PolicyItem(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      versionId: versionId ?? this.versionId,
      version: version ?? this.version,
      summary: summary ?? this.summary,
      content: content ?? this.content,
      contentHindi: contentHindi ?? this.contentHindi,
      effectiveDate: effectiveDate ?? this.effectiveDate,
      isMandatory: isMandatory ?? this.isMandatory,
      hasAccepted: hasAccepted ?? this.hasAccepted,
    );
  }
}

class CancellationQuote {
  final String bookingId;
  final String bookingNumber;
  final String venueName;
  final String scheduledStartTime;
  final double hoursRemaining;
  final String applicableRule;
  final String ruleDescription;
  final String? policyVersionId;
  final String policyVersion;
  final String currency;
  final int originalAmountPaise;
  final String originalAmountRupees;
  final int eligibleAmountPaise;
  final String eligibleAmountRupees;
  final double refundPercentage;
  final int refundAmountPaise;
  final String refundAmountRupees;
  final int retainedAmountPaise;
  final String retainedAmountRupees;
  final int nonRefundableFeePaise;
  final bool allowExceptionalReview;

  const CancellationQuote({
    required this.bookingId,
    required this.bookingNumber,
    required this.venueName,
    required this.scheduledStartTime,
    required this.hoursRemaining,
    required this.applicableRule,
    required this.ruleDescription,
    this.policyVersionId,
    required this.policyVersion,
    required this.currency,
    required this.originalAmountPaise,
    required this.originalAmountRupees,
    required this.eligibleAmountPaise,
    required this.eligibleAmountRupees,
    required this.refundPercentage,
    required this.refundAmountPaise,
    required this.refundAmountRupees,
    required this.retainedAmountPaise,
    required this.retainedAmountRupees,
    this.nonRefundableFeePaise = 0,
    this.allowExceptionalReview = false,
  });

  factory CancellationQuote.fromJson(Map<String, dynamic> rawJson) {
    final json = (rawJson['data'] is Map)
        ? Map<String, dynamic>.from(rawJson['data'] as Map)
        : rawJson;
    return CancellationQuote(
      bookingId: (json['bookingId'] ?? '').toString(),
      bookingNumber: (json['bookingNumber'] ?? '').toString(),
      venueName: (json['venueName'] ?? 'Sports Venue').toString(),
      scheduledStartTime: (json['scheduledStartTime'] ?? '').toString(),
      hoursRemaining: (json['hoursRemaining'] as num?)?.toDouble() ?? 0.0,
      applicableRule: (json['applicableRule'] ?? 'RULE_C_LESS_THAN_12_HOURS').toString(),
      ruleDescription: (json['ruleDescription'] ?? '').toString(),
      policyVersionId: json['policyVersionId']?.toString(),
      policyVersion: (json['policyVersion'] ?? '1.0').toString(),
      currency: (json['currency'] ?? 'INR').toString(),
      originalAmountPaise: (json['originalAmountPaise'] as num?)?.toInt() ?? 0,
      originalAmountRupees: (json['originalAmountRupees'] ?? '0.00').toString(),
      eligibleAmountPaise: (json['eligibleAmountPaise'] as num?)?.toInt() ?? 0,
      eligibleAmountRupees: (json['eligibleAmountRupees'] ?? '0.00').toString(),
      refundPercentage: (json['refundPercentage'] as num?)?.toDouble() ?? 0.0,
      refundAmountPaise: (json['refundAmountPaise'] as num?)?.toInt() ?? 0,
      refundAmountRupees: (json['refundAmountRupees'] ?? '0.00').toString(),
      retainedAmountPaise: (json['retainedAmountPaise'] as num?)?.toInt() ?? 0,
      retainedAmountRupees: (json['retainedAmountRupees'] ?? '0.00').toString(),
      nonRefundableFeePaise: (json['nonRefundableFeePaise'] as num?)?.toInt() ?? 0,
      allowExceptionalReview: json['allowExceptionalReview'] == true,
    );
  }
}
