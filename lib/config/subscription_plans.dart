/// FALCI BABA abonelik planları (TRY).
///
/// Referans (yaklaşık rakip ortalaması / FalaBak bandı):
/// haftalık ~30₺, aylık ~50₺, 3 aylık ~150₺, yıllık ~300₺
/// Hedef: rakiplerin ~%50'si — giriş kolay, yıllık en avantajlı.
class SubscriptionPlan {
  const SubscriptionPlan({
    required this.id,
    required this.title,
    required this.periodLabel,
    required this.priceTry,
    required this.perMonthTry,
    required this.playProductId,
    this.badge,
    this.emphasized = false,
  });

  final String id;
  final String title;
  final String periodLabel;
  final double priceTry;
  final double perMonthTry;
  /// Google Play Console'da oluşturulacak ürün kimliği.
  final String playProductId;
  final String? badge;
  final bool emphasized;

  String get priceLabel {
    final whole = priceTry == priceTry.roundToDouble();
    final raw = whole ? priceTry.toStringAsFixed(0) : priceTry.toStringAsFixed(2);
    return '₺$raw';
  }

  String get perMonthLabel {
    final whole = perMonthTry == perMonthTry.roundToDouble();
    final raw =
        whole ? perMonthTry.toStringAsFixed(0) : perMonthTry.toStringAsFixed(2);
    return '₺$raw/ay';
  }
}

class SubscriptionCatalog {
  SubscriptionCatalog._();

  static const plans = <SubscriptionPlan>[
    SubscriptionPlan(
      id: 'weekly',
      title: 'Haftalık',
      periodLabel: 'her hafta',
      priceTry: 14.99,
      perMonthTry: 59.96,
      playProductId: 'falci_baba_premium_weekly',
    ),
    SubscriptionPlan(
      id: 'monthly',
      title: 'Aylık',
      periodLabel: 'her ay',
      priceTry: 24.99,
      perMonthTry: 24.99,
      playProductId: 'falci_baba_premium_monthly',
      badge: 'En popüler',
      emphasized: true,
    ),
    SubscriptionPlan(
      id: 'quarterly',
      title: '3 Aylık',
      periodLabel: '3 ayda bir',
      priceTry: 59.99,
      perMonthTry: 20.00,
      playProductId: 'falci_baba_premium_3month',
      badge: 'Tasarruflu',
    ),
    SubscriptionPlan(
      id: 'yearly',
      title: 'Yıllık',
      periodLabel: 'yılda bir',
      priceTry: 149.99,
      perMonthTry: 12.50,
      playProductId: 'falci_baba_premium_yearly',
      badge: 'En avantajlı',
    ),
  ];

  static const benefits = <String>[
    'Uzman falcı seçimi — Eslem Abla, Münire Teyze ve daha fazlası',
    'Kahve ve kart falında özel seans',
    'Telve sembol yorumları anında (reklamsız)',
    'Sınırsız kahve falı (günlük kota yok)',
    'Reklamsız, kesintisiz deneyim',
    'Daha kişisel, zengin fal metni',
  ];
}
