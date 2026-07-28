import 'fal_focus.dart';
import 'relationship_status.dart';

class FalContext {
  const FalContext({
    required this.name,
    this.birthYear,
    required this.focus,
    this.intention = '',
    this.relationship = RelationshipStatus.alone,
    this.readerName = '',
    this.readerId = '',
  });

  final String name;
  final int? birthYear;
  final FalFocus focus;
  final String intention;
  final RelationshipStatus relationship;
  final String readerName;
  final String readerId;

  Map<String, dynamic> toJson() => {
        'name': name,
        'birthYear': birthYear,
        'focus': focus.name,
        'intention': intention,
        'relationship': relationship.name,
        if (readerName.isNotEmpty) 'readerName': readerName,
        if (readerId.isNotEmpty) 'readerId': readerId,
      };

  factory FalContext.fromJson(Map<String, dynamic> json) {
    return FalContext(
      name: json['name'] as String? ?? '',
      birthYear: json['birthYear'] as int?,
      focus: FalFocus.fromStorage(json['focus'] as String? ?? 'genel'),
      intention: json['intention'] as String? ?? '',
      relationship: RelationshipStatus.fromStorage(
        json['relationship'] as String? ?? 'alone',
      ),
      readerName: json['readerName'] as String? ?? '',
      readerId: json['readerId'] as String? ?? '',
    );
  }

  FalContext copyWith({
    String? name,
    int? birthYear,
    FalFocus? focus,
    String? intention,
    RelationshipStatus? relationship,
    String? readerName,
    String? readerId,
  }) {
    return FalContext(
      name: name ?? this.name,
      birthYear: birthYear ?? this.birthYear,
      focus: focus ?? this.focus,
      intention: intention ?? this.intention,
      relationship: relationship ?? this.relationship,
      readerName: readerName ?? this.readerName,
      readerId: readerId ?? this.readerId,
    );
  }
}
