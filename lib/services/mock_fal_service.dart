import 'dart:math';

import 'package:uuid/uuid.dart';

import '../data/cup_symbols.dart';
import '../models/fal_context.dart';
import '../models/fal_focus.dart';
import '../models/fal_reading.dart';
import '../models/relationship_status.dart';

class MockFalService {
  final _uuid = const Uuid();

  Future<FalReading> generate({
    required FalContext context,
    required String imagePath,
    bool special = false,
    String? cupSymbolId,
  }) async {
    await Future<void>.delayed(
      Duration(milliseconds: special ? 2800 : 1200),
    );
    final name = context.name.trim().isEmpty ? 'Canım' : context.name.trim();
    final reader = context.readerName.trim().isEmpty
        ? 'Falcı Baba'
        : context.readerName.trim();
    final symbol = CupSymbolCatalog.byId(cupSymbolId) ??
        CupSymbolCatalog.pickForReading(
          focusName: context.focus.name,
          personName: name,
        );

    final rng = Random(Object.hash(
      _uuid.v4(),
      DateTime.now().microsecondsSinceEpoch,
      context.focus.name,
      name,
      special,
    ));

    final text = special
        ? _composeSpecial(
            rng: rng,
            name: name,
            reader: reader,
            context: context,
            symbol: symbol,
          )
        : _composeStandard(
            rng: rng,
            name: name,
            context: context,
            symbol: symbol,
          );

    return FalReading(
      id: _uuid.v4(),
      text: text,
      createdAt: DateTime.now(),
      context: context,
      imagePath: imagePath,
      isSpecial: special,
      cupSymbolId: symbol.id,
    );
  }

  String _composeStandard({
    required Random rng,
    required String name,
    required FalContext context,
    required CupSymbol symbol,
  }) {
    final openers = [
      '$name, fincanı çevirdim… Telve bu sefer başka bir dil konuşuyor.',
      '$name… Buhar henüz dağılmadan çizgilere bakıyorum; bugünkü hikâye tanıdık değil.',
      'Bakayım $name — fincanın dibinde alışılmadık bir kıpırtı var.',
      '$name, telve bugün kısa cümlelerle konuşuyor; dinliyorum.',
      'Selam $name. Fincanda yeni bir düzen belirmiş; eski kalıpları bir kenara bırakıyoruz.',
    ];
    final love = _focusLove(rng, context);
    final path = _focusPath(rng, context);
    final inner = _focusInner(rng, context);
    final symbolLine = _symbolLines(rng, symbol);
    final closers = [
      'Kapanış: Bu fal eğlence ve ilham içindir; rehberin yine senin iç sesin.',
      'Sözüm bitti burada. Kararı sen ver — fincan sadece fısıldadı.',
      'Bunlar telvenin bugünkü notları; yarın başka bir sayfa açılabilir. İlham için bak.',
      'Son satır: korkma, ama acele de etme. Dengeni koru.',
    ];
    final blocks = [love, path, inner, symbolLine]..shuffle(rng);
    return [
      _pick(rng, openers),
      '',
      ...blocks.expand((b) => [b, '']),
      _pick(rng, closers),
    ].join('\n').trim();
  }

  String _composeSpecial({
    required Random rng,
    required String name,
    required String reader,
    required FalContext context,
    required CupSymbol symbol,
  }) {
    final openers = [
      '$name… Ben $reader. Fincanını önüme aldım; bu sefer daha yakından bakıyorum.',
      '$name, ben $reader. Telve henüz sıcacken okuyorum — acele yok, ama netlik var.',
      'Ben $reader. $name, fincanında senin adınla örtüşen bir iz var; anlatayım.',
    ];
    final love = _focusLove(rng, context, deep: true);
    final path = _focusPath(rng, context, deep: true);
    final inner = _focusInner(rng, context, deep: true);
    final caution = _pick(rng, [
      'Dikkat: yarım bırakılmış sözler ve savrulan kararlar enerjini dağıtıyor. Birini seç, bitir ya da bilerek bırak.',
      'Uyarı gibi değil, hatırlatma: iki yöne birden koşma. Net bir “şimdi bu” de.',
      'Gölge taraf: başkasının temposuna uyup kendi ritmini unutmak. Bugün kendi saatine dön.',
    ]);
    final symbolLine = _symbolLines(rng, symbol);
    final note = _pick(rng, [
      'Sana özel notum: İçinden gelen sese güven. Ben fincana baktım; seçim senin.',
      'Özel not: Bu sefer “bekle” değil “hazır ol” enerjisi ağır basıyor.',
      'Notum: Küçük bir cesaret, büyük bir rahatlama getirebilir — zorlama, davet et.',
    ]);
    final order = [love, path, inner, caution, symbolLine]..shuffle(rng);
    return [
      _pick(rng, openers),
      '',
      ...order.expand((b) => [b, '']),
      note,
      '',
      'Bu satırlar eğlence ve ilham içindir.',
    ].join('\n').trim();
  }

  String _focusLove(Random rng, FalContext context, {bool deep = false}) {
    final alone = context.relationship == RelationshipStatus.alone;
    final focusAsk = context.focus == FalFocus.ask;
    if (focusAsk || alone) {
      return _pick(rng, [
        deep
            ? 'Aşk/yakınlık: Kalbinde bir kapı aralık ama menteşesi paslı değil — nazikçe it. Bir bakış, kısa bir mesaj veya dürüst bir cümle beklediğinden daha şifalı gelebilir. Zorlama; alan bırak.'
            : 'Yakınlık tarafında taze bir kıpırtı var. Davet et, çekiştirme. Kalbin “şimdi değilse de yakın” diyor olabilir.',
        deep
            ? 'Bağlar: Eski bir his yeniden ısınıyor ya da yeni biri ufukta. Senin işin netlik: ne istediğini bir cümlede söylemek.'
            : 'İlişki enerjisi yumuşak ama hareketli. Samimiyet, flörtten daha hızlı kapı aralıyor.',
        'Gönül işleri: Bugün dinlemek, konuşmaktan daha büyülü olabilir. Bir “merhaba” bile yeter.',
      ]);
    }
    return _pick(rng, [
      'Birlikte olduğun bağda ısı artabilir: küçük bir jest, ortak bir plan veya yarım kalan bir konuşmayı tamamlamak.',
      'Partnerlik hattında denge teması var. Haklı çıkmak değil, anlaşılmak istiyorsun — onu seç.',
      'Yakın ilişkide “biz” dili güçleniyor. Suçlama yerine ihtiyaç cümlesi kur.',
    ]);
  }

  String _focusPath(Random rng, FalContext context, {bool deep = false}) {
    final career = context.focus == FalFocus.is_;
    if (career) {
      return _pick(rng, [
        deep
            ? 'Yol/iş: Büyük sıçrama değil, görünür bir teslimat seni öne taşır. Tek öncelik seç, onu hareket ettir; dağınık enerji yorar.'
            : 'İş tarafında netlik kazanıyor. Bir dosyayı bitirmek, bir mesajı göndermek kapıyı aralar.',
        'Kariyer çizgisinde sabırlı tempo var. Acele ünvan değil, tutarlı adım konuşuyor.',
        deep
            ? 'Maddi/iş niyetin fincanda belirgin. Pazarlıkta acele imza atma; kalite ve zamanlama senin lehine.'
            : 'Para ve işte “az ama öz” stratejisi işe yarar. Savurma, seç.',
      ]);
    }
    return _pick(rng, [
      'Yolunda küçük, emin adımlar büyük yorgunluktan iyi. Bir niyeti yaz, bir hareket ekle.',
      'Hayat ritminde yön hissi güçleniyor. İki seçenek varsa birini sevgiyle seç; ikisine birden koşma.',
      deep
          ? 'Genel istikamet: Kapı aralık. Korkma ama da geri çekilme — nazikçe bak, sonra adım at.'
          : 'İstikamet netleşiyor. Bugün tek bir karar bile yeter.',
    ]);
  }

  String _focusInner(Random rng, FalContext context, {bool deep = false}) {
    return _pick(rng, [
      deep
          ? 'İç dünya: Bedenin dinlenmek istiyor. Su, uyku, kısa yürüyüş — bunlar “tembellik” değil, falın da yumuşamasına yardım eder.'
          : 'İç huzur için tempo düşür. Nefes al, omuz bırak; zihin teşekkür eder.',
      'Ruh hali: Dalga var ama batmıyorsun. Duyguyu yargılamadan kucakla, sonra bırak.',
      'Enerji: Sabah net, akşam yumuşak gelebilir — programını buna göre esnet.',
      if (context.intention.trim().isNotEmpty)
        'Niyetin (“${context.intention.trim()}”) fincanda yankı buldu: onu zorla değil, davetle büyüt.',
    ]);
  }

  String _symbolLines(Random rng, CupSymbol symbol) {
    return _pick(rng, [
      'Fincanda ${symbol.emoji} ${symbol.name} belirdi; telvenin ekstra fısıltısını istersen aşağıda açabilirsin — asıl söz yukarıda.',
      'Dikkatimi çeken şekil: ${symbol.emoji} ${symbol.name}. Ana falın bu satırlar; sembol notu ayrı bir kapı.',
      '${symbol.emoji} ${symbol.name} izi net. İstersen sembol yorumunu ayrıca aç — falın gövdesi burada.',
    ]);
  }

  Future<FalReading> generateTarot({
    required FalContext context,
    required List<String> cards,
    required String spread,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    final name = context.name.trim().isEmpty ? 'Canım' : context.name.trim();
    final reader = context.readerName.trim().isEmpty
        ? null
        : context.readerName.trim();
    final joined = cards.join(' · ');
    final rng = Random(Object.hash(
      _uuid.v4(),
      cards.join(),
      DateTime.now().microsecondsSinceEpoch,
      context.focus.name,
    ));

    final cardParts = <String>[];
    for (var i = 0; i < cards.length; i++) {
      cardParts.add(
        _tarotCardParagraph(
          label: cards[i],
          index: i,
          total: cards.length,
          rng: rng,
        ),
      );
    }

    final openers = [
      reader == null
          ? '$name… Kartlar bu kez farklı bir ritimle düştü.'
          : '$name… Ben $reader. Kartlar bu kez farklı bir ritimle düştü.',
      reader == null
          ? '$name, masa aydınlandı; $spread açılımı konuşkan.'
          : '$name, ben $reader. $spread açılımı konuşkan bugün.',
      '$name… $joined — bu üçlü/dizi tesadüf gibi değil.',
    ];
    final closers = [
      'Hepsi bir arada: İç sesini bastırma. Acele etme, geri de çekilme. Bu fal ilham içindir.',
      'Özet: Bir kapı aralık; nazikçe bak. Yıldızlar tarafında — karar yine senin.',
      'Kapanış: Kartlar umut fısıldıyor, korku değil. Kalbinin sıcaklığını unutma.',
    ];

    final text = [
      _pick(rng, openers),
      '$spread açılımında $joined göründü.',
      '',
      cardParts.join('\n\n'),
      '',
      _pick(rng, closers),
    ].join('\n');

    final sections = {
      'ask': _pick(rng, [
        'Aşkta yumuşak rüzgar var; samimi bakış veya kısa mesaj kapı aralayabilir.',
        'Kalp tarafında netlik isteği yüksek. Duyguyu saklama, nazikçe göster.',
        'Bağlarda dinlemek, konuşmaktan daha büyülü olabilir bugün.',
      ]),
      'career': _pick(rng, [
        'İş/yol: küçük emin adımlar. Bir fikri yaz, hareket ettir.',
        'Kariyerde görünür teslimat itibar getirir; muğlaklığı bırak.',
        'Şans çarkı yavaş ama lehine — networking veya öğrenme kapısı aralık.',
      ]),
      'health': _pick(rng, [
        'Beden dinlenmek istiyor: su, uyku, kısa yürüyüş.',
        'Zihni yorma; nefes ve omuz bırakmak güç toplar.',
        'Tempo düşür — iç huzur dışarıdaki gücü de getirir.',
      ]),
      'general':
          '$joined dengeli bir dönem fısıldıyor. Yol açık; nazikçe ilerle. İlham içindir.',
    };

    return FalReading(
      id: _uuid.v4(),
      text: text,
      createdAt: DateTime.now(),
      context: context,
      sections: sections,
    );
  }

  String _tarotCardParagraph({
    required String label,
    required int index,
    required int total,
    required Random rng,
  }) {
    final slot = total == 1
        ? 'Bugünün mesajı'
        : (index == 0
            ? 'Dün / geçmiş'
            : index == 1
                ? 'Bugün / şimdi'
                : 'Yarın / gelecek');

    final lower = label.toLowerCase();
    final vibes = <String>[];
    if (lower.contains('aşk') || lower.contains('ana')) {
      vibes.addAll([
        'Kalbin sıcak ışıkla titriyor. Sevgi veya özlem yanında; nazikçe göster.',
        'Duygusal manyetizma yüksek. Saklama — bir cümle yeter.',
      ]);
    } else if (lower.contains('güneş') || lower.contains('zafer')) {
      vibes.addAll([
        'Parlak bir kapı açılıyor. Gölgede kalma; ışığa bir adım at.',
        'Cesaretin ödüllenecek. Görünmek, saklanmaktan daha şifalı.',
      ]);
    } else if (lower.contains('ay') || lower.contains('gizli')) {
      vibes.addAll([
        'Perde arkasında bir sır var ama korkutucu değil — sezgine güven.',
        'Rüya ve iç ses bugün harita gibi. Acele yorumlama, dinle.',
      ]);
    } else if (lower.contains('şans') || lower.contains('yıldız')) {
      vibes.addAll([
        'Şans rüzgarı esiyor. Küçük dilek bile büyüyebilir; umut et, hareket et.',
        'Umut kartı konuşuyor: kapıyı zorlama, nazikçe çal.',
      ]);
    } else if (lower.contains('sihirbaz') || lower.contains('yeni yol')) {
      vibes.addAll([
        'Ellerinde anahtar var. İlk adım için yıldızlar seninle.',
        'Yeni başlangıç fısıltısı: kaynakların sende — kullan.',
      ]);
    } else {
      vibes.addAll([
        'Bu kart sessiz ama güçlü. Dur, dinle; kalbin cevabı biliyor.',
        'Mesajı sade: netlik. Dağınıklığı bir kenara bırak.',
        'Kartın dili yumuşak uyarı: temposunu sen seç.',
      ]);
    }

    return '✦ $slot — $label\n${_pick(rng, vibes)}';
  }

  T _pick<T>(Random rng, List<T> items) => items[rng.nextInt(items.length)];
}
