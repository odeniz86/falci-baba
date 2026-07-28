import 'dart:math';

class ZodiacSign {
  const ZodiacSign({
    required this.id,
    required this.name,
    required this.emoji,
    required this.dates,
    required this.element,
    required this.ruler,
    required this.modality,
  });

  final String id;
  final String name;
  final String emoji;
  final String dates;
  final String element;
  final String ruler;
  final String modality;
}

class HoroscopeReading {
  const HoroscopeReading({
    required this.sign,
    required this.dateLabel,
    required this.text,
    required this.love,
    required this.career,
    required this.energy,
    required this.tip,
  });

  final ZodiacSign sign;
  final String dateLabel;
  final String text;
  final String love;
  final String career;
  final String energy;
  final String tip;
}

class HoroscopeService {
  static const signs = <ZodiacSign>[
    ZodiacSign(
      id: 'koc',
      name: 'Koç',
      emoji: '♈',
      dates: '21 Mar – 19 Nis',
      element: 'Ateş',
      ruler: 'Mars',
      modality: 'Öncü',
    ),
    ZodiacSign(
      id: 'boga',
      name: 'Boğa',
      emoji: '♉',
      dates: '20 Nis – 20 May',
      element: 'Toprak',
      ruler: 'Venüs',
      modality: 'Sabit',
    ),
    ZodiacSign(
      id: 'ikizler',
      name: 'İkizler',
      emoji: '♊',
      dates: '21 May – 20 Haz',
      element: 'Hava',
      ruler: 'Merkür',
      modality: 'Değişken',
    ),
    ZodiacSign(
      id: 'yengec',
      name: 'Yengeç',
      emoji: '♋',
      dates: '21 Haz – 22 Tem',
      element: 'Su',
      ruler: 'Ay',
      modality: 'Öncü',
    ),
    ZodiacSign(
      id: 'aslan',
      name: 'Aslan',
      emoji: '♌',
      dates: '23 Tem – 22 Ağu',
      element: 'Ateş',
      ruler: 'Güneş',
      modality: 'Sabit',
    ),
    ZodiacSign(
      id: 'basak',
      name: 'Başak',
      emoji: '♍',
      dates: '23 Ağu – 22 Eyl',
      element: 'Toprak',
      ruler: 'Merkür',
      modality: 'Değişken',
    ),
    ZodiacSign(
      id: 'terazi',
      name: 'Terazi',
      emoji: '♎',
      dates: '23 Eyl – 22 Eki',
      element: 'Hava',
      ruler: 'Venüs',
      modality: 'Öncü',
    ),
    ZodiacSign(
      id: 'akrep',
      name: 'Akrep',
      emoji: '♏',
      dates: '23 Eki – 21 Kas',
      element: 'Su',
      ruler: 'Plüton',
      modality: 'Sabit',
    ),
    ZodiacSign(
      id: 'yay',
      name: 'Yay',
      emoji: '♐',
      dates: '22 Kas – 21 Ara',
      element: 'Ateş',
      ruler: 'Jüpiter',
      modality: 'Değişken',
    ),
    ZodiacSign(
      id: 'oglak',
      name: 'Oğlak',
      emoji: '♑',
      dates: '22 Ara – 19 Oca',
      element: 'Toprak',
      ruler: 'Satürn',
      modality: 'Öncü',
    ),
    ZodiacSign(
      id: 'kova',
      name: 'Kova',
      emoji: '♒',
      dates: '20 Oca – 18 Şub',
      element: 'Hava',
      ruler: 'Uranüs',
      modality: 'Sabit',
    ),
    ZodiacSign(
      id: 'balik',
      name: 'Balık',
      emoji: '♓',
      dates: '19 Şub – 20 Mar',
      element: 'Su',
      ruler: 'Neptün',
      modality: 'Değişken',
    ),
  ];

  HoroscopeReading readingFor(ZodiacSign sign, {DateTime? now}) {
    final day = now ?? DateTime.now();
    // Her açılışta farklı metin (aynı gün aynı burç bile)
    final seed = Object.hash(
      sign.id,
      day.year,
      day.month,
      day.day,
      day.millisecond,
      day.microsecond,
      Random().nextInt(1 << 30),
    );
    final rng = Random(seed);
    final dateLabel =
        '${day.day.toString().padLeft(2, '0')}.${day.month.toString().padLeft(2, '0')}.${day.year}';

    final moon = _pick(rng, const [
      'Büyüyen Ay',
      'Dolunay eşiği',
      'Küçülen Ay',
      'Yeni Ay artığı',
      'Hilal Ay',
    ]);
    final house = _pick(rng, const [
      '2. ev',
      '5. ev',
      '7. ev',
      '10. ev',
      '11. ev',
      '12. ev',
    ]);
    final transit = _pick(rng, const [
      'Venüs uyumlu açı yapıyor',
      'Merkür zihnini hızlandırıyor',
      'Mars enerjini ateşliyor',
      'Jüpiter kapıları aralıyor',
      'Satürn disiplin fısıldıyor',
      'Ay düğümü yönünü netleştiriyor',
    ]);
    final aspect = _pick(rng, const [
      'üçgen (trine)',
      'sekstil',
      'kare gerilim',
      'kavuşum',
      'karşıtlık dengesi',
    ]);

    final openers = [
      'Gökyüzü bugün ${sign.name} burcuna özel bir harita çiziyor.',
      '${sign.emoji} ${sign.name}… yönetici gezegenin ${sign.ruler} seninle konuşuyor.',
      'Bugünün gök haritasında ${sign.element} elementi öne çıkıyor, canım.',
      '${sign.name} göğünde yeni bir frekans var; eski yorumlar bugüne yetmez.',
      'Yıldızlar ${sign.name} için bugün başka bir sayfa açtı.',
      'Haritanın ${sign.element} damarı titriyor — dinle, kopyalama.',
    ];
    final middles = [
      '$moon etkisi altında duyguların daha net; $transit ve bu, '
          '${sign.modality.toLowerCase()} doğanı destekliyor.',
      'Güneş–${sign.ruler} hattında bir $aspect beliriyor; '
          'özellikle $house temaları (para, bağ, görünürlük veya iç dünya) canlanıyor.',
      'Transitler, yükselenindeki gizemli bir kapıyı aralıyor: '
          'eski bir niyet yeniden ısınıyor, yeni bir fırsat ise ufukta parlıyor.',
      '$transit ile birlikte $house vurgusu seni “bekleme”den “seç”e çekiyor.',
      'Kozmik hava $aspect enerjisi taşıyor; ${sign.ruler} ritmine uyumlan.',
      '$moon + $house: bugün küçük bir ritüel (nefes, çay, not) büyük fark açar.',
    ];
    final closers = [
      'Bu yorum eğlence ve ilham içindir; yıldızlar yol gösterir, seçimi sen yaparsın.',
      'Unutma: burç gökyüzünün dili, sen ise o dilin şairisin.',
      'Kozmik rüzgar senin lehine esiyor — nazikçe ilerle, kalbin rehberin olsun.',
      'Gökyüzü fısıldadı; yorumu cebinde taşı, ama hayatını sen yönet.',
      'İlham için bakıldı — kesin kehanet değil, yumuşak bir pusula.',
    ];

    final body = StringBuffer()
      ..writeln(_pick(rng, openers))
      ..writeln()
      ..writeln(
        '${sign.name} burcu (${sign.dates}), ${sign.element} elementi ve '
        '${sign.ruler} yönetimi altında bugün daha canlı hissediyor. '
        '${_pick(rng, middles)}',
      )
      ..writeln()
      ..writeln(_signFlavor(sign, rng))
      ..writeln()
      ..writeln(
        'Astrolojik özet: $moon + $transit → $house vurgusu. '
        'Bugün sezgine, ritmine ve küçük bir ritüele (nefes, çay, kısa yürüyüş) alan aç. '
        '${_pick(rng, closers)}',
      );

    return HoroscopeReading(
      sign: sign,
      dateLabel: dateLabel,
      text: body.toString().trim(),
      love: _love(sign, rng),
      career: _career(sign, rng),
      energy: _energy(sign, rng, moon),
      tip: _tip(sign, rng, house),
    );
  }

  String _signFlavor(ZodiacSign sign, Random rng) {
    switch (sign.id) {
      case 'koc':
        return _pick(rng, const [
          'Mars ateşi damarlarında; cesaretin yüksek ama acelecilik gölge yapabilir. '
              'İlk adımı at, ikinciyi ise biraz beklet — zafer orada büyür.',
          'Öncü Ateş burcu olarak sahneye çıkma isteğin güçlü. '
              'Rekabeti oyuna çevir; zafer kibrinden değil netliğinden gelecek.',
        ]);
      case 'boga':
        return _pick(rng, const [
          'Venüs seni konfora ve güzelliğe çekiyor. Sabit Toprak enerjin '
              'bugün “az ama öz” der: bir keyfi bilerek seç, savurma.',
          'Maddi güvenlik ve duyusal haz temaları ısınıyor. '
              'Pazarlıkta sabırlı ol; acele imza atma, burç dilin “kalite” diyor.',
        ]);
      case 'ikizler':
        return _pick(rng, const [
          'Merkür zihnini kıvılcımlıyor; sohbetler, mesajlar ve merak '
              'bugünün büyüsü. Bilgiyi dağıtma, bir konuda derinleş.',
          'İkiz ışığın iki kapı aralıyor: biri eğlence, biri öğrenme. '
              'İkisini de alabilirsin — yeter ki dağılma, bir niyet seç.',
        ]);
      case 'yengec':
        return _pick(rng, const [
          'Ay’ın çocuğu olarak duygusal gelgitlerin farkındasın. '
              'Yuvarlak sınırlar koy; şefkat hem kendine hem başkasına.',
          'Su elementi kalbini yumuşatıyor. Eski bir anı yüzebilir — '
              'onu yargılamadan kucakla, sonra nazikçe bırak.',
        ]);
      case 'aslan':
        return _pick(rng, const [
          'Güneş senin tahtında. Görünmek, paylaşmak, yaratmak istiyorsun. '
              'Alkışı bekleme; kendi ışığını cömertçe saç, geri dönüşü gelecek.',
          'Sabit Ateş gururunla dans ediyor. Ego değil kalp konuşsun; '
              'o zaman sahne gerçekten senin olur.',
        ]);
      case 'basak':
        return _pick(rng, const [
          'Merkür detaylarda geziyor; düzen ve hizmet enerjin yüksek. '
              'Mükemmeliyetçiliği yumuşat — “yeterince iyi” de kutsal bir cümledir.',
          'Toprak burcu disiplinin meyve veriyor. Küçük bir sistem kur '
              '(liste, rutin, temizlik); zihin berraklaşacak.',
        ]);
      case 'terazi':
        return _pick(rng, const [
          'Venüs dengeni arıyor. İlişkilerde adil söz, estetik bir dokunuş '
              've nazik bir “hayır” bugünün tılsımı olabilir.',
          'Hava elementi zihnini yumuşatıyor. Kararsızlık bir tuzak değil; '
              'iki seçeneği tart, sonra birini sevgiyle seç.',
        ]);
      case 'akrep':
        return _pick(rng, const [
          'Plüton derinliğin çağırıyor. Sırlar, dönüşüm ve dürüst bakış '
              'gündemde. Manipüle etme; dönüştür — güç orada.',
          'Sabit Su burcu olarak sezgin keskin. Bir bağ ya yenilenir ya '
              'netleşir; yarım bırakılmış duyguları tamamla.',
        ]);
      case 'yay':
        return _pick(rng, const [
          'Jüpiter ufkunu genişletiyor. Öğrenme, yol, inanç ve “neden?” '
              'soruları bugün şans kapısı. Küçük bir keşif büyük umut getirir.',
          'Ateşinin neşesi bulaşıcı. Abartıyı dizginle ama iyimserliğini '
              'söndürme — şans, hareket eden Yay’ı sever.',
        ]);
      case 'oglak':
        return _pick(rng, const [
          'Satürn omzuna el koyuyor: disiplin, itibar, uzun vadeli hedef. '
              'Bugün sıkıcı görünen iş, yarının tacını örüyor.',
          'Öncü Toprak kararlılığın yükseliyor. Unvan değil tutarlılık '
              'konuşsun; bir taahhüdü tamamlamak burcuna yakışır.',
        ]);
      case 'kova':
        return _pick(rng, const [
          'Uranüs kıvılcımı orijinal fikirlerini uyandırıyor. Sürüden '
              'ayrılmak suç değil; özgürlüğünü nazikçe sahiplen.',
          'Sabit Hava zihninde gelecek vizyonları dolaşıyor. Topluluk, '
              'teknoloji veya dostluk bir kapı aralayabilir — açık ol.',
        ]);
      case 'balik':
      default:
        return _pick(rng, const [
          'Neptün sisi şiir gibi: rüya, müzik, şefkat ve sınır. '
              'Hayal gücünü besle ama ayaklarını da ıslak kuma bas.',
          'Değişken Su burcu olarak empatin yüksek. Başkasının duygusunu '
              'taşıma; kendi enerjini korumak da manevi bir iştir.',
        ]);
    }
  }

  String _love(ZodiacSign sign, Random rng) {
    return _pick(rng, [
      'Venüs ${sign.name} haritasında yumuşak bir ışık yakıyor. '
          'Samimi bir bakış, kısa bir mesaj veya eski bir “özür” kalpleri ısıtabilir. '
          'Aşkta acele yok; ritim ${sign.ruler} ile uyumlu aksın.',
      '7. ev temaları canlanıyor: partnerlik, denge, aynalanma. '
          'Bugün dinlemek konuşmaktan daha büyülü olabilir. Kalbin açık, sınırların net olsun.',
      'Duygusal manyetizma yüksek. Flört ateşlenebilir; bağlıysan '
          'birlikte küçük bir ritüel (yemek, yürüyüş, yıldız seyri) bağı güçlendirir.',
    ]);
  }

  String _career(ZodiacSign sign, Random rng) {
    return _pick(rng, [
      '10. ev / kariyer hattında ${sign.ruler} etkisi var. '
          'Görünür bir işi tamamlamak itibarını yükseltir. Büyük vaatten çok net teslimat.',
      'Merkür–Mars tipi bir odak: fikirleri harekete çevir. '
          'Toplantıda veya mesajda net ol; muğlaklık enerjini çalar.',
      'Jüpiter fırsat fısıltısı: öğrenme, networking veya yan proje. '
          'Kapıyı zorlama, nazikçe çal — ${sign.element} elementin seni taşır.',
    ]);
  }

  String _energy(ZodiacSign sign, Random rng, String moon) {
    return _pick(rng, [
      '$moon + ${sign.element} elementi: beden ve ruh aynı tempoda olsun. '
          'Aşırı kafein yerine nefes; aşırı baskı yerine kısa mola.',
      'Enerjin dalgalı ama bereketli. Sabah netlik, öğleden sonra yumuşama gelebilir — '
          'programını buna göre esnet.',
      'Kozmik hava “yenilen” diyor. Su iç, omuzlarını indir, '
          'akşam erken bir dijital detoks burcuna iyi gelir.',
    ]);
  }

  String _tip(ZodiacSign sign, Random rng, String house) {
    return _pick(rng, [
      'Bugünün tılsımı: $house niyetini bir cümleyle yaz ve cebinde taşı.',
      'Renk önerisi: ${sign.element == 'Ateş' ? 'kızıl / altın' : sign.element == 'Toprak' ? 'yeşil / toprak' : sign.element == 'Hava' ? 'mavi / gümüş' : 'deniz mavisi / inci'}. '
          'Küçük bir detay bile frekansını yükseltir.',
      'Akşam göğe bakıp ${sign.ruler}’a teşekkür et — minnet, en eski astrolojik büyü.',
    ]);
  }

  T _pick<T>(Random rng, List<T> items) => items[rng.nextInt(items.length)];
}
