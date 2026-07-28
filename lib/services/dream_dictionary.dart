import 'package:uuid/uuid.dart';

/// Yerel rüya tabiri — zengin sözlük + Türkçe kök eşleştirme.
class DreamDictionary {
  static const symbols = <String, String>{
    'su':
        'Su duyguların aynasıdır. Temiz su ferah bir açıklığa, bulanık su birikmiş duygulara işaret eder.',
    'deniz':
        'Deniz bilinçaltının genişliğidir. Dalgalı deniz iç çalkantı, sakin deniz iç huzur demektir.',
    'yağmur':
        'Yağmur arınma ve duygusal boşalmayı anlatır; fırtına sonrası ferahlık gelebilir.',
    'yılan':
        'Yılan dönüşüm, gizlenen gerçek ve sezgidir. Korkudan çok dikkat zamanı.',
    'uçmak':
        'Uçmak özgürleşme ve yüklerden sıyrılma arzusudur; kanatlarını yavaş aç.',
    'düşmek':
        'Düşmek kontrol kaygısını yansıtır; ayakların yere basma ihtiyacını hatırlatır.',
    'diş':
        'Diş dökülmesi değişim kaygısı veya kendini ifade etme zorluğuyla bağdaştırılır.',
    'ev':
        'Ev iç dünyanı anlatır. Dağınık ev zihin kalabalığı, aydınlık ev huzur arayışıdır.',
    'oda':
        'Oda, hayatının bir bölümünü simgeler; kapalı oda açılmayı bekleyen bir konuyu gösterir.',
    'bebek':
        'Bebek yeni başlangıç, proje veya duygusal tazelenme müjdesi taşıyabilir.',
    'çocuk':
        'Çocuk içindeki masumiyeti ve bakıma muhtaç bir yönünü hatırlatır.',
    'ölü':
        'Ölüm rüyası genelde bir dönemin bitişidir; yeniye yer açılır, kehanet değildir.',
    'cenaze':
        'Cenaze bir vedayı veya eski bir alışkanlığın bırakılmasını simgeleyebilir.',
    'para':
        'Para değer, güvence ve özsaygı ihtiyacını yansıtır.',
    'altın':
        'Altın kıymetli bir fırsat veya kendi değerini fark etme zamanıdır.',
    'yol':
        'Yol seçimleri ve yön arayışını anlatır. Engebeli yol sabır ister.',
    'araba':
        'Araba hayatın gidişatındaki kontrolünü gösterir; direksiyon sende mi?',
    'kedi':
        'Kedi bağımsızlık ve sezgiyi temsil eder; iç sesine kulak ver.',
    'köpek':
        'Köpek sadakat, dostluk ve korunma ihtiyacını anlatır.',
    'kuş':
        'Kuş haber, umut ve özgür bir düşünceyi taşıyabilir.',
    'ateş':
        'Ateş tutku, öfke veya arınmadır; kontrollü ateş yaratıcı güçtür.',
    'kan':
        'Kan yaşam gücü ve aile bağlarıyla ilişkilidir; korkutmadan yenilenmeyi de anlatır.',
    'okul':
        'Okul öğrenme sürecini ve sınanma hissini gösterir.',
    'sınav':
        'Sınav kendini test etme kaygısıdır; hazır olduğun kadarını göster.',
    'düğün':
        'Düğün birleşme, kutlama veya yeni bir sözleşmeyi fısıldar.',
    'eski sevgili':
        'Eski sevgili bitmemiş duyguları veya kendini sevme ihtiyacını hatırlatır.',
    'anne':
        'Anne bakılma, koruma ve kök duygularını taşır.',
    'baba':
        'Baba otorite, güvenlik ve yön bulma temalarını açar.',
    'ayna':
        'Ayna kendini görme ve yüzleşme çağrısıdır.',
    'kapı':
        'Kapı fırsat veya eşiktir; açık kapı davet, kapalı kapı sabır demektir.',
    'anahtar':
        'Anahtar çözüme yaklaştığını ve doğru soruyu sorduğunu gösterir.',
    'telefon':
        'Telefon iletişim ve mesaj beklentisini anlatır.',
    'çıplak':
        'Çıplaklık kırılganlık ve sahicilik ihtiyacıdır; utanma, dürüst ol.',
    'saç':
        'Saç güç ve kimlikle bağdaştırılır; kesilen saç yenilenme olabilir.',
    'ay':
        'Ay duygusal döngüleri ve sezgisel bilinci aydınlatır.',
    'güneş':
        'Güneş netlik, canlılık ve görünür olma arzusunu taşır.',
    'karanlık':
        'Karanlık bilinmeyenle yüzleşmeyi ve içe dönüşü anlatır.',
    'ışık':
        'Işık umut, rehberlik ve farkındalık müjdesidir.',
    'köprü':
        'Köprü bir geçiş ve bağlantıdır; iki dünya arasında seçim anı.',
    'merdiven':
        'Merdiven yükseliş veya inişi; adım adım ilerlemeyi hatırlatır.',
    'uçurum':
        'Uçurum risk ve cesaret sınırını gösterir; acele etme.',
    'balık':
        'Balık bereket, sezgi ve duygusal akışla ilişkilidir.',
    'orman':
        'Orman bilinmeyene yolculuk ve iç keşiftir.',
    'çiçek':
        'Çiçek açılma, güzellik ve nazik bir başlangıçtır.',
    'ağaç':
        'Ağaç kökler, sabır ve büyüme sürecini anlatır.',
    'kanat':
        'Kanat özgürleşme ve yükselme arzusudur.',
    'yüzmek':
        'Yüzmek duyguların içinde ilerlemeyi; boğulma hissi ise baskıyı anlatır.',
    'koşmak':
        'Koşmak kaçış veya hedefe yönelmeyi gösterebilir; neden koştuğuna bak.',
    'kaybolmak':
        'Kaybolmak yön arayışını ve yeniden konumlanma ihtiyacını fısıldar.',
    'asansör':
        'Asansör hızlı yükselme/inme ve kontrol dışı değişimi anlatır.',
    'tren':
        'Tren kader hattı ve zamanlamadır; vagon seçimin önemlidir.',
    'uçak':
        'Uçak uzak hedefler ve bakış açısı değişimini taşır.',
    'hastane':
        'Hastane iyileşme ve bakım ihtiyacını simgeler; korkutmadan şifa çağrısıdır.',
    'doktor':
        'Doktor yardım alma ve uzman desteğine açıklığı gösterir.',
    'mezar':
        'Mezar bir konunun kapanışıdır; yas değil, yer açmadır.',
    'hayalet':
        'Hayalet bitmemiş işler veya hatıraların ziyaretidir.',
    'kanatlı':
        'Kanatlı varlıklar haber ve ruhani koruma fısıltısıdır.',
    'balık tutmak':
        'Balık tutmak fırsat avı ve sabırlı bekleyiştir.',
    'yağmur altında':
        'Yağmur altında kalmak duygusal arınma ve teslimiyeti anlatır.',
    'kar':
        'Kar dinginleşme, bekleyiş ve temiz bir sayfa hissidir.',
    'rüzgar':
        'Rüzgar değişim ve görünmez etkileri taşır.',
    'fırtına':
        'Fırtına yoğun bir duygusal boşalma sonrası netlik vaat eder.',
    'göl':
        'Göl iç huzur ve yansıma; durgun su derin duyguları gizler.',
    'nehir':
        'Nehir akış ve zamanın geçişidir; karşıya geçmek karar anıdır.',
    'dağ':
        'Dağ zorlu ama onurlu bir yükselişi simgeler.',
    'kaya':
        'Kaya sağlamlık veya önündeki engeli gösterir.',
    'kum':
        'Kum kaygan zemini ve zamanın akışını hatırlatır.',
    'çöl':
        'Çöl yalnızlık ve sabır sınavıdır; vaha yakındır.',
    'şehir':
        'Şehir sosyal dünya ve fırsat kalabalığıdır.',
    'köy':
        'Köy sadelik, kökler ve sakin ritme dönüş çağrısıdır.',
    'pazar':
        'Pazar seçenekler ve değer alışverişini anlatır.',
    'alışveriş':
        'Alışveriş seçim ve kendini ödüllendirme ihtiyacıdır.',
    'para bulmak':
        'Para bulmak beklenmedik fırsat veya özdeğer artışı fısıldar.',
    'para kaybetmek':
        'Para kaybetmek güvenlik kaygısı veya değer kaybı korkusudur.',
    'yüzük':
        'Yüzük bağlılık, söz ve döngüyü simgeler.',
    'nişan':
        'Nişan söz verme ve yeni bir birlikteliği anlatır.',
    'boşanmak':
        'Boşanma bir ayrılık veya içsel kopuş sürecidir; yenilenmeye açılır.',
    'hamile':
        'Hamilelik yaratıcı bir projenin büyümesini simgeler.',
    'doğum':
        'Doğum yeni bir fikrin veya döneminin dünyaya gelişidir.',
    'ağlamak':
        'Ağlamak duygusal boşalma ve şifa başlangıcıdır.',
    'gülmek':
        'Gülmek rahatlama ve yükün hafiflemesini anlatır.',
    'korku':
        'Korku bilinmeyene karşı uyarıdır; yüzleşince küçülür.',
    'kaçmak':
        'Kaçmak henüz hazır olmadığın bir yüzleşmeyi gösterir.',
    'kovalamak':
        'Kovalamak peşinden gittiğin hedefi veya kaçırdığın fırsatı anlatır.',
    'kovalanmak':
        'Kovalanmak bastırılan kaygı veya sorumluluğun peşinde olduğunu fısıldar.',
  };

  /// Türkçe ekleri kırparak kaba kök üretir.
  static String normalizeToken(String raw) {
    var t = raw
        .toLowerCase()
        .replaceAll('İ', 'i')
        .replaceAll('I', 'ı')
        .replaceAll(RegExp(r'[^a-zçğıöşüâîû\s]'), ' ')
        .trim();
    if (t.isEmpty) return t;
    const suffixes = [
      'lardan',
      'lerden',
      'larda',
      'lerde',
      'ndan',
      'nden',
      'dan',
      'den',
      'tan',
      'ten',
      'larla',
      'lerle',
      'yla',
      'yle',
      'la',
      'le',
      'nın',
      'nin',
      'nun',
      'nün',
      'ın',
      'in',
      'un',
      'ün',
      'yorum',
      'yor',
      'makta',
      'mekte',
      'mış',
      'miş',
      'muş',
      'müş',
      'dı',
      'di',
      'du',
      'dü',
      'tı',
      'ti',
      'tu',
      'tü',
      'acak',
      'ecek',
      'ken',
      'arak',
      'erek',
    ];
    for (final s in suffixes) {
      if (t.length > s.length + 2 && t.endsWith(s)) {
        t = t.substring(0, t.length - s.length);
        break;
      }
    }
    return t;
  }

  static String _fold(String s) => s
      .toLowerCase()
      .replaceAll('İ', 'i')
      .replaceAll('I', 'ı');

  static List<String> matchSymbols(String dream, {List<String> extra = const []}) {
    final lower = _fold(dream);
    final hits = <String>[];
    final seen = <String>{};

    void add(String key) {
      if (seen.add(key)) hits.add(key);
    }

    for (final e in extra) {
      final k = e.trim().toLowerCase();
      if (symbols.containsKey(k)) add(k);
    }

    // Çok kelimeli anahtarlar önce
    final keys = symbols.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));

    for (final key in keys) {
      if (lower.contains(key)) {
        add(key);
        continue;
      }
      // Token kök eşleştirme
      for (final raw in lower.split(RegExp(r'\s+'))) {
        final norm = normalizeToken(raw);
        if (norm.isEmpty) continue;
        if (norm == key ||
            (key.length >= 3 && norm.startsWith(key)) ||
            (norm.length >= 3 && key.startsWith(norm))) {
          add(key);
          break;
        }
      }
    }
    return hits.take(8).toList();
  }

  static List<String> searchKeys(String query, {int limit = 12}) {
    final q = _fold(query.trim());
    if (q.isEmpty) {
      return symbols.keys.take(limit).toList();
    }
    final scored = <MapEntry<String, int>>[];
    for (final key in symbols.keys) {
      if (key.contains(q) || q.contains(key)) {
        scored.add(MapEntry(key, key.startsWith(q) ? 0 : 1));
      } else if (normalizeToken(key).startsWith(normalizeToken(q))) {
        scored.add(MapEntry(key, 2));
      }
    }
    scored.sort((a, b) => a.value.compareTo(b.value));
    return scored.map((e) => e.key).take(limit).toList();
  }

  static String interpretLocal({
    required String dream,
    required String name,
    String feeling = '',
    List<String> extraSymbols = const [],
  }) {
    final hits = matchSymbols(dream, extra: extraSymbols);
    final buf = StringBuffer();
    buf.writeln(
      '$name, rüyanı dinledim. Bu gece bilinçaltın sana bir mektup bırakmış; '
      'korkutmadan, nazikçe okuyalım.',
    );
    buf.writeln();

    if (feeling.trim().isNotEmpty) {
      buf.writeln(
        'Rüyadan uyanınca hissettiğin “${feeling.trim()}” duygusu önemli: '
        'tabirin kalbi çoğu zaman bu histe saklıdır.',
      );
      buf.writeln();
    }

    if (hits.isEmpty) {
      buf.writeln(
        'Rüyanın genel dokusu bir iç yolculuğa işaret ediyor. Zihninin bir '
        'konuyu tamamlamak, bir duyguyu boşaltmak veya yeni bir adıma hazırlanmak '
        'istediğini fısıldıyor.',
      );
      buf.writeln();
      buf.writeln(
        'Detaylar net görünmese de mesaj şu: Kendine karşı dürüst ol, acele etme, '
        'iç sesini bastırma. Küçük bir not almak bile rüyanın verdiği rahatlamayı '
        'gündüze taşıyabilir. Bir kapı yavaşça aralanıyor; korkma, nazikçe bak.',
      );
      buf.writeln();
      buf.writeln(
        'Bu rüya sana şunu hatırlatıyor olabilir: Bugün birisini dinlemek, bir '
        'işi sadeleştirmek veya kendine kısa bir mola vermek — beklediğinden daha '
        'büyük bir ferahlık getirebilir.',
      );
    } else {
      buf.writeln('Rüyanda öne çıkan semboller:');
      for (final h in hits) {
        final meaning = symbols[h];
        if (meaning == null) continue;
        buf.writeln('• ${h[0].toUpperCase()}${h.substring(1)}: $meaning');
      }
      buf.writeln();
      buf.writeln(
        'Bunlar bir arada şöyle konuşuyor: Hayatında bir eşikten geçiyorsun. '
        'Bir yanın bırakmak, bir yanın tutmak istiyor. Dengeli ilerlemek seni '
        'rahatlatacak. Küçük bir adım — bir konuşma, bir karar veya bir dinlenme — '
        'rüyanın verdiği rahatlamayı gündüze taşıyabilir.',
      );
    }

    buf.writeln();
    buf.writeln(
      'Aşk / ilişkiler: Kalpte yumuşak bir açıklık veya netleşme ihtiyacı var; '
      'samimiyet acele etmekten daha şifalı.',
    );
    buf.writeln(
      'İş / yol: Sabırlı ilerleme seni öne taşır; dağınık enerjiyi tek bir '
      'önceliğe topla.',
    );
    buf.writeln(
      'İç huzur: Uyku, su ve kısa bir nefes molası rüyanın mesajını bedene '
      'yerleştirir.',
    );
    buf.writeln();
    buf.writeln(
      'Unutma: Rüya tabiri eğlence ve ilham içindir; kesin kehanet değildir. '
      'En doğru rehber yine senin iç sesindir, canım.',
    );
    return buf.toString().trim();
  }

  static Map<String, String> sectionsLocal(
    String dream, {
    List<String> extraSymbols = const [],
  }) {
    final hits = matchSymbols(dream, extra: extraSymbols);
    final tip = hits.isEmpty
        ? 'Genel bir yenilenme ve iç hesaplaşma havası var.'
        : 'Öne çıkan: ${hits.take(3).join(", ")}.';
    return {
      'ask':
          'İlişkilerde dürüstlük ve yumuşaklık öne çıkıyor. $tip '
          'Bir mesaj veya yüzleşme, beklediğinden daha şifalı olabilir.',
      'career':
          'İş ve yön konusunda net bir öncelik seç. Dağınık çabalar yerine '
          'tek bir adım at; rüya odaklanmanı istiyor olabilir.',
      'health':
          'Beden ve ruh dinlenmek istiyor. Uyku düzeni ve sakin nefes, '
          'rüyanın bıraktığı izi yumuşatır.',
      'general':
          'Bu rüya bir eşik ve farkındalık fısıltısı. Korkma; dinle, not al, '
          'nazikçe ilerle. Eğlence ve ilham amaçlıdır.',
    };
  }
}

class DreamReading {
  DreamReading({
    required this.id,
    required this.text,
    required this.sections,
    required this.symbols,
    required this.dreamText,
  });

  final String id;
  final String text;
  final Map<String, String> sections;
  final List<String> symbols;
  final String dreamText;

  factory DreamReading.local({
    required String dream,
    required String name,
    String feeling = '',
    List<String> extraSymbols = const [],
  }) {
    return DreamReading(
      id: const Uuid().v4(),
      text: DreamDictionary.interpretLocal(
        dream: dream,
        name: name,
        feeling: feeling,
        extraSymbols: extraSymbols,
      ),
      sections: DreamDictionary.sectionsLocal(dream, extraSymbols: extraSymbols),
      symbols: DreamDictionary.matchSymbols(dream, extra: extraSymbols),
      dreamText: dream,
    );
  }
}
