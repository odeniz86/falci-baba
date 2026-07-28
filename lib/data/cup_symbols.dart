/// Kahve falına özel telve sembolleri ve yerel yorumlar.
class CupSymbol {
  const CupSymbol({
    required this.id,
    required this.emoji,
    required this.name,
    required this.reading,
  });

  final String id;
  final String emoji;
  final String name;

  /// Kullanıcıya gösterilen tatminkar yorum (yerel; reklam/Premium ile açılır).
  final String reading;

  String get label => '$emoji  $name';
}

class CupSymbolCatalog {
  CupSymbolCatalog._();

  static const symbols = <CupSymbol>[
    CupSymbol(
      id: 'kus',
      emoji: '🕊️',
      name: 'Kuş',
      reading:
          'Fincanında kuş belirmiş canım; bu sembol haber ve ferahlık taşır. '
          'Yakın zamanda beklediğin bir söz, mesaj veya davet kapını çalabilir — '
          'küçük gibi görünen haber, içini şaşırtacak kadar iyi gelebilir. '
          'Kuş aynı zamanda özgür nefesi hatırlatır: sıkıştığın yerde bir adım '
          'geri çekilip gökyüzüne bak; çözüm çoğu zaman zorlamadan gelir. '
          'Bugün birini aramak, bir teşekkür yazmak veya dışarı kısa bir yürüyüş '
          'yapmak bu sembolün enerjisini senin lehine çevirir.',
    ),
    CupSymbol(
      id: 'yol',
      emoji: '🛤️',
      name: 'Yol',
      reading:
          'Telve yol çizmiş; bu, hareket ve seçim zamanıdır. Durduğun yerde '
          'kalırsan da bir şey olmaz ama kalbin “bir adım at” diyor. Yol her '
          'zaman uzak yolculuk demek değil; bazen bir görüşme, bir başvuru, '
          'bazen de kendine dürüst bir karar demektir. Dikkat et: iki yola birden '
          'koşma — birini seç, o yolda net ilerle. Yol sembolü sabır ister; '
          'acele eden yorulur, nazik yürüyen varır. Bugün tek bir net niyet yaz '
          've onun için küçük bir hareket yap.',
    ),
    CupSymbol(
      id: 'yuzuk',
      emoji: '💍',
      name: 'Yüzük',
      reading:
          'Yüzük, bağ ve söz anlamına gelir. Aşkta veya yakın ilişkide bir '
          'netleşme, bir vaat ya da “biz” dilinin güçlenmesi görülebilir. Evli '
          'değilsen bile bu sembol kalıcı niyet ve güveni işaret eder; evliysen '
          'yeniden ısınma, ortak bir karar veya tatlı bir yakınlaşma olabilir. '
          'Yüzük aynı zamanda kendi sözünü tutmayı hatırlatır: kendine verdiğin '
          'söz de bir yüzüktür. Bugün sevdiğine veya güvendiğin birine samimi '
          'bir cümle söyle; bağlar cümlelerle örülür.',
    ),
    CupSymbol(
      id: 'agac',
      emoji: '🌳',
      name: 'Ağaç',
      reading:
          'Ağaç kök ve büyüme demektir. Acele sonuç bekleme; senin işin şu an '
          'kök salmak. Aile, sağlık alışkanlığı veya uzun vadeli bir hedef — '
          'hangisiyse ona sabırlı emek ver. Ağaç aynı zamanda barınak ve '
          'korunma hissi verir: yanında duran insanlar, evin huzuru, düzenli '
          'uyku… Bunlar seni ayakta tutuyor. Budanacak dalların varsa (yoran '
          'alışkanlıklar, yarım bırakılan işler) nazikçe kes. Bir tohum ekmek '
          'gibi düşün: bugün attığın küçük adım, üç vakte kadar gölge verir.',
    ),
    CupSymbol(
      id: 'anahtar',
      emoji: '🔑',
      name: 'Anahtar',
      reading:
          'Anahtar, açılacak bir kapı ve elindeki çözümdür. Sorunun cevabı '
          'dışarıda değil; çoğu zaman senin fark etmediğin bir ayrıntıda, bir '
          'kişide veya “neden denemiyorum ki?” dediğin yerde. Kısa süre içinde '
          'bir fırsat, bir izin, bir net cevap gelebilir — hazır ol, kaçırma. '
          'Anahtar aynı zamanda güveni hatırlatır: kapıyı doğru kişiye aç, '
          'herkese değil. Bugün bir e-posta, bir arama veya bir dosyayı '
          'tamamlamak anahtarı çevirmek kadar etkili olabilir.',
    ),
    CupSymbol(
      id: 'kalp',
      emoji: '❤️',
      name: 'Kalp',
      reading:
          'Kalp fincanda belirince mesele net: duygu önde. Sevgi, şefkat ya da '
          'kendine yumuşaklık… Hangisi eksikse o gelmek istiyor. Aşkta sıcak '
          'bir yaklaşım, barışma veya yeni bir kıvılcım olabilir; yalnızsan '
          'bile kalbin dolmaya hazır — önce kendini kucakla. Kalp sembolü '
          'aynı zamanda “kalpten konuş” der: dolambaçlı cümleler yerine dürüst '
          've nazik ol. Bugün bir teşekkür, bir özür veya “seni düşünüyorum” '
          'mesajı bu falın en güzel karşılığı olur.',
    ),
    CupSymbol(
      id: 'balik',
      emoji: '🐟',
      name: 'Balık',
      reading:
          'Balık, bereket ve akışkan şanstır. Para, iş veya ev işlerinde '
          'beklenmedik bir kolaylık, hediye ya da “tam zamanında” gelen bir '
          'destek görülebilir. Balık aynı zamanda derin hisleri işaret eder: '
          'suyun altında tuttuğun bir duygu yüzeye çıkmak ister — bastırma, '
          'nazikçe dinle. Bolluk bazen büyük para değil; stresten kurtulmak, '
          'birinin yükünü alması, sofranın bereketidir. Bugün cömert ol: küçük '
          'bir ikram veya yardım, balığın döngüsünü senin lehine döndürür.',
    ),
    CupSymbol(
      id: 'at',
      emoji: '🐴',
      name: 'At',
      reading:
          'At, güç, hız ve onurlu ilerleyiştir. Enerjin yükselmek üzere; '
          'ertelenen işe, spora veya cesaret istediğin bir konuşmaya alan aç. '
          'At kontrolü de ister: hızlanırken dizgini bırakma, dağınık koşma. '
          'Bir hedef seç, ona doğru düzgün koş. Çevrende seni yoran “fazla '
          'yük” varsa indir; at hafif koşunca uçar. Bugün bedenini hareket '
          'ettir — kısa bir yürüyüş bile bu sembolün ateşini yakar.',
    ),
    CupSymbol(
      id: 'ev',
      emoji: '🏠',
      name: 'Ev',
      reading:
          'Ev sembolü yuvalanma, aile ve iç huzur demektir. Ev işlerinde, '
          'taşınma planında veya aile içi bir konuda yumuşama / netleşme '
          'gelebilir. Ev aynı zamanda “iç dünyan”dır: odanı toplamak, bir '
          'köşe düzenlemek bile falın enerjisini düzeltir. Misafirlik, bir '
          'davet veya “eve dönme” hissi de bu sembolle gelir. Bugün evine '
          'veya kendine bir iyilik yap — sıcak bir çay, temiz bir masa, '
          'huzurlu bir akşam; bunlar küçük görünür ama kalbi doldurur.',
    ),
    CupSymbol(
      id: 'yildiz',
      emoji: '⭐',
      name: 'Yıldız',
      reading:
          'Yıldız umut, rehberlik ve görünür olmadır. Uzun süredir beklediğin '
          'bir konuda ışık yanıyor; sabrın boşa gitmemiş. Yıldız aynı zamanda '
          '“fark edilme”yi taşır: emeğin, yeteneğin veya iyi niyetin birinin '
          'gözüne ilişebilir. Dilek tutarken abartma; tek, net bir dilek daha '
          'güçlüdür. Karanlık hissettiğin gecede bile bu sembol diyor ki: '
          'yönün var. Bugün bir dileğini sessizce söyle ve onun için tek bir '
          'küçük adım at — yıldızlar hareketi sever.',
    ),
    CupSymbol(
      id: 'kopru',
      emoji: '🌉',
      name: 'Köprü',
      reading:
          'Köprü, iki yakayı birleştirir: barışma, anlaşma, yeni bir bağlantı. '
          'Eskiden kopuk olan bir ilişki veya iş konusu yeniden konuşulabilir. '
          'Köprü aynı zamanda geçiş ritüelidir; eski hali bırakıp yeni hale '
          'adım atıyorsun. Korkma — köprü sağlam görünüyor; yeter ki orta '
          'yolda dönüp durma. Bugün bir “merhaba”, bir ara bulucu cümle veya '
          'yarım kalan bir konuşmayı tamamlamak köprüyü geçmek kadar değerlidir.',
    ),
    CupSymbol(
      id: 'mektup',
      emoji: '✉️',
      name: 'Mektup',
      reading:
          'Mektup, yazılı haber ve net sözdür. Mesaj, e-posta, resmi bir '
          'bildirim veya uzun zamandır beklediğin bir cevap gelebilir. '
          'Mektup bazen senin yazman gereken şeydir: duygunu, talebini veya '
          'teşekkürünü erteleme. Sözler bu dönemde ağırlık taşır — acele '
          'yazma, ama susma da. Bugün bir not bırak, bir mesajı netleştir '
          'veya yarım kalan yazışmayı tamamla; fincandaki mektup hareket '
          'bekliyor.',
    ),
  ];

  static CupSymbol? byId(String? id) {
    if (id == null || id.isEmpty) return null;
    for (final s in symbols) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// Fal yorumunda programın atadığı sembol (kullanıcı seçmez).
  static CupSymbol pickForReading({
    String? focusName,
    String? personName,
    DateTime? at,
  }) {
    final now = at ?? DateTime.now();
    final seed = Object.hash(
      focusName ?? '',
      personName ?? '',
      now.microsecondsSinceEpoch,
      now.millisecond,
    );
    final i = seed.abs() % symbols.length;
    return symbols[i];
  }
}
