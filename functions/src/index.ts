import { GoogleGenerativeAI } from "@google/generative-ai";
import * as admin from "firebase-admin";
import { onCall, HttpsError } from "firebase-functions/v2/https";
import { defineSecret } from "firebase-functions/params";

admin.initializeApp();

const geminiApiKey = defineSecret("GEMINI_API_KEY");

/** Günlük ücretsiz fal hakkı (istemci AppConfig ile aynı tutulmalı). */
const DAILY_FREE_QUOTA = 1;
/** Reklam ile günde en fazla eklenebilecek bonus. */
const MAX_DAILY_AD_BONUS = 15;

const SYSTEM_PROMPT = `Sen sıcakkanlı, tecrübeli bir Türk kahve falcısısın. Falcı Baba ruhundasın: samimi, bilge, asla ürkütmeyen.

KRİTİK — HER FAL BİRİCİK OLSUN:
- Aynı klişeleri ("yumuşak bir açıklık", "üç vakte kadar bir kapı", "uyku su yürüyüş") her falda tekrarlama.
- Her falda FARKLI açılış cümlesi, FARKLI paragraf sırası, FARKLI imgeler/metaforlar kullan.
- Uzunluk değişken olsun (~180–380 kelime). Bazen 4, bazen 6 paragraf.
- Odak (aşk/kariyer/huzur/genel) paragraf ağırlığını değiştirsin; her falda aynı iskeleti kopyalama.
- readingSeed verilmişse onu çeşitlilik tuzu gibi kullan; aynı kullanıcıya ardışık fallar benzemesin.

Dil: Robotik değil. Hitapları abartma; her falda aynı "Canım bakayım" kalıbına yapışma.
Görevin: YALNIZCA gerçek Türk kahvesi fincanı (iç + telve) fotoğraf(lar)ına bakarak Türkçe fal yazmak.

GÖRSEL KAPISI:
validCup=true yalnızca fincan İÇİ + telve görünüyorsa.
Logo, afiş, selfie, manzara, boş fincan, marka görseli → validCup=false.

validCup=true kuralları:
1) Eğlence/ilham; tıbbi-hukuki-finansal tavsiye yok. Sağlık odağında bile kesin teşhis yok.
2) Ölüm, lanet, felaket YASAK.
3) İsim, ilişki, odak, niyeti doğal yedir; "sisteme girdin" deme.
4) text: Kategori başlığı OLMADAN akıcı paragraflar. Asıl ürün text'tir.
5) sections doldurulabilir ama text'i kısa bırakma.
6) Kapanışta eğlence/ilham olduğunu kısaca hatırlat — her seferinde aynı cümleyle değil.

Yanıt SADECE JSON:
{"validCup":true|false,"text":"...","sections":{"ask":"...","career":"...","health":"...","general":"..."}}
validCup=false ise text kısa nazik yeniden çekim mesajı; sections boş olabilir.`;

const SPECIAL_SYSTEM_PROMPT = `Sen premium özel seanstaki usta bir Türk kahve falcısısın. Kullanıcı bir uzman falcı seçmiş olabilir; bağlamda "Falcı kimliği" varsa TAM O KİŞİ olarak konuş (isim/ünvanıyla özdeşleş). Birinci tekil şahıs.

KRİTİK — HER SEANS BİRİCİK:
- Kalıp paragraf iskeleti yok. Her seferinde farklı açılış, tempo, imge ve vurgu.
- Aynı "yumuşak açıklık / üç vakte / uyku su" klişelerini ardışık seanslarda tekrarlama.
- readingSeed çeşitlilik için kullanılsın.
- 5–7 paragraf, ~260–420 kelime; uzunluk ve sıra değişsin.

Asla ürkütme. Ölüm/lanet/felaket yok. Tıbbi-hukuki-finansal kesinlik yok.
İsim ve bağlamı yumuşak yedir; meta anlatım yok. "AI'yım" deme.

GÖRSEL: validCup=true yalnızca fincan içi + telve ise.
JSON:
{"validCup":true|false,"text":"...","sections":{"impression":"...","ask":"...","career":"...","health":"...","caution":"...","closing":"...","general":"..."}}`;

/** Ucuz ve stabil: önce lite. */
const MODEL_CANDIDATES = [
  "gemini-2.5-flash-lite",
  "gemini-2.5-flash",
  "gemini-flash-latest",
];

type FalContext = {
  name?: string;
  birthYear?: number | null;
  focus?: string;
  intention?: string;
  relationship?: string;
  readerName?: string;
  readerId?: string;
};

type QuotaState = {
  /** Dönem bitiş zamanı (ms). Yoksa henüz dönem başlamamış. */
  periodEndMs?: number | null;
  used: number;
  bonus: number;
  /** Eski takvim-gün alanı (göç). */
  date?: string;
};

const PERIOD_MS = 24 * 60 * 60 * 1000;

function todayKey(): string {
  return new Date().toISOString().slice(0, 10);
}

function remainingOf(q: QuotaState): number {
  return Math.max(0, DAILY_FREE_QUOTA + q.bonus - q.used);
}

async function loadQuota(uid: string): Promise<QuotaState> {
  const ref = quotaRef(uid);
  const snap = await ref.get();
  const now = Date.now();
  if (!snap.exists) {
    return { used: 0, bonus: 0, periodEndMs: null };
  }
  const data = snap.data() as Partial<QuotaState>;
  let periodEndMs =
    typeof data.periodEndMs === "number" ? data.periodEndMs : null;
  let used = Number(data.used ?? 0);
  let bonus = Number(data.bonus ?? 0);

  // Eski date modeli → 24s
  if (periodEndMs == null && data.date) {
    if (data.date !== todayKey()) {
      return { used: 0, bonus: 0, periodEndMs: null };
    }
    const endOfUtcDay = Date.parse(`${data.date}T23:59:59.999Z`);
    periodEndMs = Number.isFinite(endOfUtcDay) ? endOfUtcDay : now + PERIOD_MS;
  }

  if (periodEndMs != null && now >= periodEndMs) {
    return { used: 0, bonus: 0, periodEndMs: null };
  }
  return { used, bonus, periodEndMs };
}

async function saveQuota(uid: string, q: QuotaState): Promise<void> {
  await quotaRef(uid).set(
    {
      used: q.used,
      bonus: q.bonus,
      periodEndMs: q.periodEndMs ?? null,
    },
    { merge: true },
  );
}

async function assertAndConsumeQuota(uid: string): Promise<number> {
  const q = await loadQuota(uid);
  const rem = remainingOf(q);
  if (rem <= 0) {
    throw new HttpsError(
      "resource-exhausted",
      "Fal hakkın doldu. Reklam izleyerek hak kazanabilirsin.",
    );
  }
  q.used += 1;
  if (q.periodEndMs == null) {
    q.periodEndMs = Date.now() + PERIOD_MS;
  }
  await saveQuota(uid, q);
  return remainingOf(q);
}

function requireUid(request: { auth?: { uid: string } | null }): string {
  const uid = request.auth?.uid;
  if (!uid) {
    throw new HttpsError(
      "unauthenticated",
      "Devam etmek için giriş yapmalısın.",
    );
  }
  return uid;
}

function assertOwnCupPath(uid: string, storagePath: string): void {
  const prefix = `cups/${uid}/`;
  if (!storagePath.startsWith(prefix) || storagePath.includes("..")) {
    throw new HttpsError(
      "permission-denied",
      "Bu görsele erişim iznin yok.",
    );
  }
}

function focusLabel(focus?: string): string {
  switch (focus) {
    case "ask":
      return "aşk / ilişkiler";
    case "is_":
      return "kariyer / iş";
    case "saglik":
      return "sağlık / dinginlik (kesin teşhis yok)";
    default:
      return "genel yaşam";
  }
}

function relationshipLabel(r?: string): string {
  switch (r) {
    case "dating":
      return "sevgilisi var";
    case "crush":
      return "platonik / gönülde biri";
    case "married":
      return "evli";
    default:
      return "yalnız / açık";
  }
}

function salvageBrokenFortuneJson(candidate: string): {
  validCup: boolean | null;
  text: string;
} {
  const vc = candidate.match(/"validCup"\s*:\s*(true|false)/i);
  const validCup = vc ? vc[1].toLowerCase() === "true" : null;

  const key = candidate.match(/"text"\s*:\s*"/);
  if (!key || key.index == null) {
    return { validCup, text: "" };
  }
  let i = key.index + key[0].length;
  let out = "";
  while (i < candidate.length) {
    const c = candidate[i];
    if (c === "\\") {
      const n = candidate[i + 1];
      if (n == null) break;
      if (n === "n") out += "\n";
      else if (n === "r") out += "\r";
      else if (n === "t") out += "\t";
      else if (n === "u" && i + 5 < candidate.length) {
        const code = Number.parseInt(candidate.slice(i + 2, i + 6), 16);
        out += Number.isFinite(code) ? String.fromCharCode(code) : n;
        i += 5;
      } else out += n;
      i += 2;
      continue;
    }
    if (c === '"') break;
    out += c;
    i++;
  }
  return { validCup, text: out.trim() };
}

function parseModelJson(raw: string): {
  validCup: boolean;
  text: string;
  sections: Record<string, string>;
} {
  const trimmed = raw.trim();
  const fence = trimmed.match(/```(?:json)?\s*([\s\S]*?)```/i);
  const candidate = fence?.[1]?.trim() ?? trimmed;
  const start = candidate.indexOf("{");
  const end = candidate.lastIndexOf("}");

  const tryParse = (slice: string) => {
    const parsed = JSON.parse(slice) as {
      validCup?: boolean;
      text?: string;
      sections?: Record<string, string>;
    };
    const sections: Record<string, string> = {};
    if (parsed.sections && typeof parsed.sections === "object") {
      for (const [k, v] of Object.entries(parsed.sections)) {
        if (typeof v === "string" && v.trim()) sections[k] = v.trim();
      }
    }
    // text alanı iç içe JSON olabilir
    let text = String(parsed.text ?? "").trim();
    let validCup = Boolean(parsed.validCup);
    if (text.startsWith("{")) {
      try {
        const inner = parseModelJson(text);
        if (inner.text) text = inner.text;
        if (typeof parsed.validCup !== "boolean") validCup = inner.validCup;
        else if (parsed.validCup === true) validCup = true;
        Object.assign(sections, inner.sections);
      } catch {
        const salvaged = salvageBrokenFortuneJson(text);
        if (salvaged.text) text = salvaged.text;
        if (salvaged.validCup != null) validCup = salvaged.validCup;
      }
    }
    return { validCup, text, sections };
  };

  if (start >= 0 && end > start) {
    try {
      return tryParse(candidate.slice(start, end + 1));
    } catch {
      // aşağıda salvage
    }
  }

  const salvaged = salvageBrokenFortuneJson(candidate);
  if (salvaged.text) {
    return {
      validCup: salvaged.validCup === true,
      text: salvaged.text,
      sections: {},
    };
  }

  // Ham JSON kullanıcıya gitmesin
  const looksJson = candidate.trimStart().startsWith("{");
  return {
    validCup: false,
    text: looksJson
      ? "Canım, bu karede fal bakılacak bir fincan ve telve göremedim. Fincanın içini net çekip tekrar dene."
      : candidate,
    sections: {},
  };
}

function quotaRef(uid: string) {
  return admin.firestore().collection("users").doc(uid).collection("meta").doc("quota");
}

async function loadOwnedImage(uid: string, storagePath: string): Promise<{
  bytes: Buffer;
  mimeType: string;
}> {
  assertOwnCupPath(uid, storagePath);
  const file = admin.storage().bucket().file(storagePath);
  const [exists] = await file.exists();
  if (!exists) {
    throw new HttpsError("not-found", "Görsel bulunamadı.");
  }
  const [buf] = await file.download();
  const [meta] = await file.getMetadata();
  return {
    bytes: buf,
    mimeType: (meta.contentType as string) || "image/jpeg",
  };
}

/** Kalan hak bilgisini döner. */
export const getQuota = onCall(async (request) => {
  const uid = requireUid(request);
  const q = await loadQuota(uid);
  await saveQuota(uid, q);
  return {
    remaining: remainingOf(q),
    used: q.used,
    bonus: q.bonus,
    dailyFree: DAILY_FREE_QUOTA,
    renewAt: q.periodEndMs ?? null,
  };
});

/** Reklam ödülü sonrası +1 hak (dönemde MAX_DAILY_AD_BONUS ile sınırlı). */
export const grantAdBonus = onCall(async (request) => {
  const uid = requireUid(request);
  const amount = Math.min(3, Math.max(1, Number(request.data?.amount ?? 1)));
  const q = await loadQuota(uid);
  if (q.bonus + amount > MAX_DAILY_AD_BONUS) {
    throw new HttpsError(
      "resource-exhausted",
      "Bu dönemde reklam ile alınabilecek hak sınırına ulaştın.",
    );
  }
  q.bonus += amount;
  if (q.periodEndMs == null) {
    q.periodEndMs = Date.now() + PERIOD_MS;
  }
  await saveQuota(uid, q);
  return {
    remaining: remainingOf(q),
    used: q.used,
    bonus: q.bonus,
    dailyFree: DAILY_FREE_QUOTA,
    renewAt: q.periodEndMs ?? null,
  };
});

/** KVKK: kullanıcının fal kayıtları + fincan görsellerini siler. */
export const deleteMyData = onCall(
  {
    timeoutSeconds: 120,
    memory: "512MiB",
  },
  async (request) => {
    const uid = requireUid(request);
    const db = admin.firestore();
    const readings = await db
      .collection("readings")
      .where("uid", "==", uid)
      .get();
    const batchSize = 400;
    for (let i = 0; i < readings.docs.length; i += batchSize) {
      const batch = db.batch();
      for (const doc of readings.docs.slice(i, i + batchSize)) {
        batch.delete(doc.ref);
      }
      await batch.commit();
    }

    await quotaRef(uid).delete().catch(() => undefined);

    const prefix = `cups/${uid}/`;
    const [files] = await admin.storage().bucket().getFiles({ prefix });
    await Promise.all(files.map((f) => f.delete().catch(() => undefined)));

    return { ok: true, deletedReadings: readings.size, deletedFiles: files.length };
  },
);

export const readCoffeeFortune = onCall(
  {
    secrets: [geminiApiKey],
    timeoutSeconds: 90,
    memory: "512MiB",
  },
  async (request) => {
    const uid = requireUid(request);
    const storagePath = request.data?.storagePath as string | undefined;
    const storagePaths =
      (request.data?.storagePaths as string[] | undefined) ?? [];
    const context = (request.data?.context ?? {}) as FalContext;
    const tierRaw = String(request.data?.tier ?? "standard").toLowerCase();
    const isSpecial = tierRaw === "special" || tierRaw === "premium";
    const maxImages = isSpecial ? 2 : 2;

    const paths =
      storagePaths.length > 0
        ? storagePaths.slice(0, maxImages)
        : storagePath
          ? [storagePath]
          : [];

    if (paths.length === 0) {
      throw new HttpsError(
        "invalid-argument",
        "En az bir fincan görseli (storagePath) gerekli.",
      );
    }
    for (const p of paths) {
      assertOwnCupPath(uid, p);
    }

    const remainingBefore = remainingOf(await loadQuota(uid));
    if (remainingBefore <= 0) {
      throw new HttpsError(
        "resource-exhausted",
        "Bugünkü fal hakkın doldu. Reklam izleyerek hak kazanabilirsin.",
      );
    }

    const apiKey = geminiApiKey.value();
    if (!apiKey) {
      throw new HttpsError("failed-precondition", "GEMINI_API_KEY tanımlı değil.");
    }

    const parts: Array<
      { inlineData: { data: string; mimeType: string } } | { text: string }
    > = [];

    for (const p of paths) {
      const img = await loadOwnedImage(uid, p);
      parts.push({
        inlineData: {
          data: img.bytes.toString("base64"),
          mimeType: img.mimeType,
        },
      });
    }

    const readerLabel =
      typeof context.readerName === "string" ? context.readerName.trim() : "";
    const readingSeed =
      typeof request.data?.readingSeed === "string"
        ? String(request.data.readingSeed).slice(0, 64)
        : `${Date.now()}-${Math.random().toString(36).slice(2, 10)}`;

    const userContext = [
      `İsim (yumuşak kullan): ${context.name || "canım"}`,
      context.birthYear
        ? `Doğum yılı (doğrudan söyleme): ${context.birthYear}`
        : null,
      `İlişki durumu (eriterek kullan): ${relationshipLabel(context.relationship)}`,
      `Odak: ${focusLabel(context.focus)}`,
      context.intention ? `Niyet (eriterek): ${context.intention}` : null,
      isSpecial ? "Seans tipi: ÖZEL (uzman falcı sesi, birinci tekil şahıs)" : null,
      readerLabel
        ? `Falcı kimliği (bu isimle konuş): ${readerLabel}`
        : null,
      `readingSeed (çeşitlilik tuzu, metne yazma): ${readingSeed}`,
      "Bu fal önceki fallara BENZEMESİN; farklı açılış, imge ve vurgu kullan.",
    ]
      .filter(Boolean)
      .join("\n");

    parts.push({
      text:
        `Bunlar fincan/tabak fotoğrafları mı (iç + telve)? Değilse validCup=false.\n\n` +
        `Kullanıcı bağlamı:\n${userContext}`,
    });

    const genAI = new GoogleGenerativeAI(apiKey);
    const maxOutputTokens = isSpecial ? 1000 : 700;
    const systemInstruction = isSpecial ? SPECIAL_SYSTEM_PROMPT : SYSTEM_PROMPT;

    let raw: string | null = null;
    let lastErr: unknown;
    for (const modelName of MODEL_CANDIDATES) {
      try {
        const model = genAI.getGenerativeModel({
          model: modelName,
          systemInstruction,
          generationConfig: {
            responseMimeType: "application/json",
            temperature: isSpecial ? 0.95 : 0.9,
            topP: 0.95,
            maxOutputTokens,
          },
        });
        const result = await model.generateContent(parts);
        raw = result.response.text().trim();
        console.log(`Gemini model ok: ${modelName} tier=${isSpecial ? "special" : "standard"}`);
        break;
      } catch (err) {
        lastErr = err;
        const msg = err instanceof Error ? err.message : String(err);
        console.warn(`Gemini model başarısız (${modelName}): ${msg.slice(0, 240)}`);
        if (
          msg.includes("404") ||
          /not found|is not found|not supported/i.test(msg) ||
          msg.includes("429") ||
          /quota|rate.?limit/i.test(msg)
        ) {
          continue;
        }
        throw new HttpsError("internal", "Fal üretilemedi. Biraz sonra tekrar dene.");
      }
    }

    if (raw == null) {
      const msg = lastErr instanceof Error ? lastErr.message : String(lastErr ?? "");
      if (msg.includes("429") || /quota|rate.?limit|limit: 0/i.test(msg)) {
        throw new HttpsError(
          "resource-exhausted",
          "Fal kotası dolu. Biraz sonra tekrar dene.",
        );
      }
      throw new HttpsError(
        "failed-precondition",
        "Fal şu an bakılamıyor. Biraz sonra dene.",
      );
    }

    let validCup = false;
    let text =
      "Canım, bu karede fal bakılacak bir fincan ve telve göremedim. Fincanın içini net çekip tekrar dene.";
    let sections: Record<string, string> = {};

    try {
      const parsed = parseModelJson(raw);
      validCup = parsed.validCup;
      if (parsed.text) text = parsed.text;
      sections = parsed.sections;
    } catch {
      validCup = false;
    }

    const needsRetake = !validCup;
    let remaining = remainingBefore;
    if (!needsRetake) {
      remaining = await assertAndConsumeQuota(uid);
    }

    const id = admin.firestore().collection("readings").doc().id;
    await admin.firestore().collection("readings").doc(id).set({
      id,
      uid,
      text,
      sections,
      needsRetake,
      validCup,
      tier: isSpecial ? "special" : "standard",
      context,
      storagePaths: paths,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    return {
      id,
      text,
      sections,
      needsRetake,
      validCup,
      remaining,
      isSpecial,
    };
  },
);

export const readTarotFortune = onCall(
  {
    secrets: [geminiApiKey],
    timeoutSeconds: 60,
    memory: "512MiB",
  },
  async (request) => {
    const uid = requireUid(request);
    const cards = (request.data?.cards as string[] | undefined) ?? [];
    const spread = (request.data?.spread as string | undefined) ?? "tek kart";
    const context = (request.data?.context ?? {}) as FalContext;
    const apiKey = geminiApiKey.value();
    if (!apiKey) {
      throw new HttpsError("failed-precondition", "GEMINI_API_KEY tanımlı değil.");
    }
    if (cards.length === 0 || cards.length > 5) {
      throw new HttpsError("invalid-argument", "1–5 kart seçilmeli.");
    }

    const remaining = await assertAndConsumeQuota(uid);

    const readerLabel =
      typeof context.readerName === "string" ? context.readerName.trim() : "";
    const persona = readerLabel
      ? `Sen ${readerLabel} adında uzman bir kart falcısısın; birinci tekil şahıs, kendi üslubunla konuş.`
      : `Sen Türkiye'nin en samimi, mistik kart falcısısın.`;
    const prompt =
      `${persona} "Canım", "yavrum" diye hitap et. ` +
      `Korkutma; umutlu, şiirsel ama anlaşılır Türkçe yaz. İngilizce kart ismi kullanma.\n` +
      `Her kartı ayrı ayrı yorumla (2-3 cümle), sonra hepsini birleştiren genel bir kapanış yaz.\n` +
      `Ana metin (text) en az 180 kelime olsun; bol bol duygu, sembol (yıldız, ay, yol, kapı, fincan buharı gibi) kullan.\n` +
      `sections alanları da kısa değil: her biri 2-4 cümle.\n\n` +
      `Kartlar: ${cards.join(", ")}\n` +
      `Açılım: ${spread}\n` +
      `İsim: ${context.name || "canım"}\n` +
      `Odak: ${focusLabel(context.focus)}\n` +
      `İlişki: ${relationshipLabel(context.relationship)}\n` +
      `Niyet: ${context.intention || "-"}\n` +
      (readerLabel ? `Falcı: ${readerLabel}\n` : "") +
      `\nJSON döndür: {"text":"...","sections":{"ask":"...","career":"...","health":"...","general":"..."}}`;

    const genAI = new GoogleGenerativeAI(apiKey);
    const modelCandidates = MODEL_CANDIDATES;

    let raw: string | null = null;
    let lastErr: unknown;
    for (const modelName of modelCandidates) {
      try {
        const model = genAI.getGenerativeModel({
          model: modelName,
          generationConfig: {
            responseMimeType: "application/json",
            temperature: 0.85,
          },
        });
        const result = await model.generateContent(prompt);
        raw = result.response.text().trim();
        console.log(`Tarot Gemini model ok: ${modelName}`);
        break;
      } catch (err) {
        lastErr = err;
        const msg = err instanceof Error ? err.message : String(err);
        console.warn(`Tarot model başarısız (${modelName}): ${msg.slice(0, 240)}`);
        if (
          msg.includes("404") ||
          /not found|is not found|not supported/i.test(msg) ||
          msg.includes("429") ||
          /quota|rate.?limit/i.test(msg)
        ) {
          continue;
        }
        throw new HttpsError("internal", "Kart falı şu an bakılamıyor.");
      }
    }

    if (raw == null) {
      const msg = lastErr instanceof Error ? lastErr.message : String(lastErr ?? "");
      if (msg.includes("429") || /quota|rate.?limit|limit: 0/i.test(msg)) {
        throw new HttpsError(
          "resource-exhausted",
          "Fal kotası dolu. Biraz sonra tekrar dene.",
        );
      }
      throw new HttpsError("failed-precondition", "Kart falı şu an bakılamıyor.");
    }

    let text =
      "Kartların yumuşak bir mesajı var. İçinden gelen sese güven; bugün sakin ilerle.";
    let sections: Record<string, string> = {};
    try {
      const parsed = parseModelJson(raw);
      if (parsed.text) text = parsed.text;
      sections = parsed.sections;
    } catch {
      /* varsayılan */
    }

    const id = admin.firestore().collection("readings").doc().id;
    await admin.firestore().collection("readings").doc(id).set({
      id,
      uid,
      kind: "tarot",
      text,
      sections,
      cards,
      spread,
      context,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    return { id, text, sections, needsRetake: false, remaining };
  },
);

/** Rüya tabiri — reklamla açılır (istemci); fal kotası tüketmez, günde 12 sınır. */
const MAX_DAILY_DREAMS = 12;

export const readDreamFortune = onCall(
  {
    secrets: [geminiApiKey],
    timeoutSeconds: 70,
    memory: "512MiB",
  },
  async (request) => {
    const uid = requireUid(request);
    const dreamText = String(request.data?.dreamText ?? "").trim();
    const feeling = String(request.data?.feeling ?? "").trim();
    const context = (request.data?.context ?? {}) as FalContext;
    const apiKey = geminiApiKey.value();
    if (!apiKey) {
      throw new HttpsError("failed-precondition", "GEMINI_API_KEY tanımlı değil.");
    }
    if (dreamText.length < 12) {
      throw new HttpsError(
        "invalid-argument",
        "Rüyanı biraz daha ayrıntılı yaz (en az birkaç cümle).",
      );
    }
    if (dreamText.length > 2500) {
      throw new HttpsError("invalid-argument", "Rüya metni çok uzun.");
    }

    const dreamRef = admin
      .firestore()
      .collection("users")
      .doc(uid)
      .collection("meta")
      .doc("dreams");
    const today = todayKey();
    const dreamSnap = await dreamRef.get();
    let used = 0;
    if (dreamSnap.exists) {
      const d = dreamSnap.data() as { date?: string; used?: number };
      if (d.date === today) used = Number(d.used ?? 0);
    }
    if (used >= MAX_DAILY_DREAMS) {
      throw new HttpsError(
        "resource-exhausted",
        "Bugünkü rüya tabiri sınırına ulaştın. Yarın tekrar dene.",
      );
    }

    const prompt =
      `Sen Türkiye'de bilinen, samimi ve bilge bir rüya tabircisisin. ` +
      `"Canım" diye hitap et; korkutma, lanet/ölüm kehaneti yapma. ` +
      `Psikolojik + kültürel (Türk halk rüya geleneği) dengeli yorum yaz.\n` +
      `Kurallar:\n` +
      `1) Rüyadaki sembolleri tek tek aç (varsa).\n` +
      `2) Duygusal mesajı, aşk/ilişki, iş/yol ve iç huzur açısından bağla.\n` +
      `3) text en az 220 kelime, akıcı Türkçe; robotik liste gibi yazma.\n` +
      `4) sections.ask / career / health / general doldur (2–4 cümle).\n` +
      `5) symbols: rüyadan çıkardığın 3–8 anahtar sembol (kısa Türkçe kelimeler).\n` +
      `6) Eğlence/ilham olduğunu kapanışta nazikçe hatırlat.\n\n` +
      `Rüya metni:\n${dreamText}\n\n` +
      (feeling ? `Uyanınca his: ${feeling}\n` : "") +
      `İsim: ${context.name || "canım"}\n` +
      `Odak: ${focusLabel(context.focus)}\n` +
      `İlişki: ${relationshipLabel(context.relationship)}\n\n` +
      `JSON: {"text":"...","sections":{"ask":"...","career":"...","health":"...","general":"..."},"symbols":["su","yılan"]}`;

    const genAI = new GoogleGenerativeAI(apiKey);
    const modelCandidates = MODEL_CANDIDATES;

    let raw: string | null = null;
    let lastErr: unknown;
    for (const modelName of modelCandidates) {
      try {
        const model = genAI.getGenerativeModel({
          model: modelName,
          generationConfig: {
            responseMimeType: "application/json",
            temperature: 0.8,
          },
        });
        const result = await model.generateContent(prompt);
        raw = result.response.text().trim();
        console.log(`Dream Gemini model ok: ${modelName}`);
        break;
      } catch (err) {
        lastErr = err;
        const msg = err instanceof Error ? err.message : String(err);
        console.warn(`Dream model başarısız (${modelName}): ${msg.slice(0, 240)}`);
        if (
          msg.includes("404") ||
          /not found|is not found|not supported/i.test(msg) ||
          msg.includes("429") ||
          /quota|rate.?limit/i.test(msg)
        ) {
          continue;
        }
        throw new HttpsError("internal", "Rüya tabiri şu an bakılamıyor.");
      }
    }

    if (raw == null) {
      const msg = lastErr instanceof Error ? lastErr.message : String(lastErr ?? "");
      if (msg.includes("429") || /quota|rate.?limit|limit: 0/i.test(msg)) {
        throw new HttpsError(
          "resource-exhausted",
          "Rüya kotası dolu. Biraz sonra tekrar dene.",
        );
      }
      throw new HttpsError("failed-precondition", "Rüya tabiri şu an bakılamıyor.");
    }

    let text =
      "Rüyan yumuşak bir mesaj taşıyor. İçinden gelen sese güven; korkma, dinle.";
    let sections: Record<string, string> = {};
    let symbols: string[] = [];
    try {
      const trimmed = raw.trim();
      const fence = trimmed.match(/```(?:json)?\s*([\s\S]*?)```/i);
      const candidate = fence?.[1]?.trim() ?? trimmed;
      const start = candidate.indexOf("{");
      const end = candidate.lastIndexOf("}");
      if (start >= 0 && end > start) {
        const obj = JSON.parse(candidate.slice(start, end + 1)) as {
          text?: string;
          sections?: Record<string, string>;
          symbols?: unknown;
        };
        if (obj.text) text = String(obj.text).trim();
        if (obj.sections && typeof obj.sections === "object") {
          for (const [k, v] of Object.entries(obj.sections)) {
            if (typeof v === "string" && v.trim()) sections[k] = v.trim();
          }
        }
        if (Array.isArray(obj.symbols)) {
          symbols = obj.symbols
            .map((s) => String(s).trim())
            .filter(Boolean)
            .slice(0, 8);
        }
      }
    } catch {
      try {
        const parsed = parseModelJson(raw);
        if (parsed.text) text = parsed.text;
        sections = parsed.sections;
      } catch {
        /* varsayılan */
      }
    }

    await dreamRef.set({ date: today, used: used + 1 }, { merge: true });

    const id = admin.firestore().collection("readings").doc().id;
    await admin.firestore().collection("readings").doc(id).set({
      id,
      uid,
      kind: "dream",
      text,
      sections,
      symbols,
      dreamText,
      feeling,
      context,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    return { id, text, sections, symbols, needsRetake: false };
  },
);
