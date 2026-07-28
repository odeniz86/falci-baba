import 'fal_context.dart';

class FalReading {
  const FalReading({
    required this.id,
    required this.text,
    required this.createdAt,
    required this.context,
    this.imagePath,
    this.needsRetake = false,
    this.sections = const {},
    this.remainingQuota,
    this.isSpecial = false,
    this.cupSymbolId,
  });

  final String id;
  final String text;
  final DateTime createdAt;
  final FalContext context;
  final String? imagePath;
  final bool needsRetake;

  /// Anahtarlar: ask | career | health | general | impression | caution | closing
  final Map<String, String> sections;

  /// Sunucu kotası (persist edilmez).
  final int? remainingQuota;

  /// Özel / ritüel fal.
  final bool isSpecial;

  /// Kahve falında seçilen telve sembolü (yerel yorum; reklam/Premium).
  final String? cupSymbolId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
        'context': context.toJson(),
        'imagePath': imagePath,
        'needsRetake': needsRetake,
        'sections': sections,
        'isSpecial': isSpecial,
        if (cupSymbolId != null && cupSymbolId!.isNotEmpty)
          'cupSymbolId': cupSymbolId,
      };

  factory FalReading.fromJson(Map<String, dynamic> json) {
    final rawSections = json['sections'];
    final sections = <String, String>{};
    if (rawSections is Map) {
      rawSections.forEach((k, v) {
        if (v != null) sections[k.toString()] = v.toString();
      });
    }
    return FalReading(
      id: json['id'] as String,
      text: json['text'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      context: FalContext.fromJson(
        Map<String, dynamic>.from(json['context'] as Map? ?? {}),
      ),
      imagePath: json['imagePath'] as String?,
      needsRetake: json['needsRetake'] as bool? ?? false,
      sections: sections,
      isSpecial: json['isSpecial'] as bool? ?? false,
      cupSymbolId: json['cupSymbolId'] as String?,
    );
  }

  FalReading copyWith({
    String? id,
    String? text,
    DateTime? createdAt,
    FalContext? context,
    String? imagePath,
    bool? needsRetake,
    Map<String, String>? sections,
    int? remainingQuota,
    bool? isSpecial,
    String? cupSymbolId,
  }) {
    return FalReading(
      id: id ?? this.id,
      text: text ?? this.text,
      createdAt: createdAt ?? this.createdAt,
      context: context ?? this.context,
      imagePath: imagePath ?? this.imagePath,
      needsRetake: needsRetake ?? this.needsRetake,
      sections: sections ?? this.sections,
      remainingQuota: remainingQuota ?? this.remainingQuota,
      isSpecial: isSpecial ?? this.isSpecial,
      cupSymbolId: cupSymbolId ?? this.cupSymbolId,
    );
  }

  String get focusLabel => context.focus.label;
}
