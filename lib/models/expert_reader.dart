/// Premium Özel Seans — uzman falcı kataloğu.
class ExpertReader {
  const ExpertReader({
    required this.id,
    required this.name,
    required this.title,
    required this.blurb,
    required this.emoji,
    this.doesCoffee = true,
    this.doesTarot = true,
  });

  final String id;
  final String name;
  final String title;
  final String blurb;
  final String emoji;
  final bool doesCoffee;
  final bool doesTarot;

  String get displayName => name;
}

class ExpertCatalog {
  ExpertCatalog._();

  static const readers = <ExpertReader>[
    ExpertReader(
      id: 'eslem_abla',
      name: 'Falcı Eslem Abla',
      title: 'Yumuşak söz · aşk ve gönül',
      blurb: 'Kalpten konuşur; fincanda ve kartlarda umut bırakır.',
      emoji: '🌸',
    ),
    ExpertReader(
      id: 'munire_teyze',
      name: 'Falcı Münire Teyze',
      title: 'Tecrübeli bakış · aile ve yol',
      blurb: 'Yılların bilgeliğiyle net, sıcak yorumlar.',
      emoji: '🫖',
    ),
    ExpertReader(
      id: 'arzular_selale',
      name: 'Arzular Şelale',
      title: 'Sezgi · dilek ve niyet',
      blurb: 'Dileklerini dinler; akışkan, şiirsel bir dil kullanır.',
      emoji: '💧',
    ),
    ExpertReader(
      id: 'hikmet_dede',
      name: 'Hikmet Dede',
      title: 'Sakin bilgelik · hayat dersi',
      blurb: 'Az sözle derin anlam; sabır ve denge öğretir.',
      emoji: '📿',
    ),
    ExpertReader(
      id: 'ethem_dede',
      name: 'Ethem Dede',
      title: 'Kökler · karar ve yön',
      blurb: 'Net yön gösterir; korkutmadan yol açar.',
      emoji: '🕊️',
    ),
  ];

  static ExpertReader? byId(String? id) {
    if (id == null) return null;
    for (final r in readers) {
      if (r.id == id) return r;
    }
    return null;
  }
}
