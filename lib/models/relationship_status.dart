enum RelationshipStatus {
  alone('Yalnız'),
  crush('Platonik'),
  dating('Sevgilisi var'),
  married('Evli');

  const RelationshipStatus(this.label);
  final String label;

  static RelationshipStatus fromStorage(String value) {
    return RelationshipStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => RelationshipStatus.alone,
    );
  }
}
