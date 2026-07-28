enum FalFocus {
  ask('Aşk'),
  is_('Kariyer'),
  saglik('Sağlık'),
  genel('Genel');

  const FalFocus(this.label);
  final String label;

  static FalFocus fromStorage(String value) {
    return FalFocus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => FalFocus.genel,
    );
  }
}
