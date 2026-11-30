// Yuz terisi testi savollari va matnlari (uz / ru / en).
//
// Gemini'ga foydalanuvchi matni emas, faqat shu yerdagi tayyor javob
// variantlari yuboriladi. Shu sabab model faqat teri tahlili uchun ishlaydi.

class SkinOption {
  final String id;
  final Map<String, String> text;

  const SkinOption(this.id, this.text);

  String label(String lang) => text[lang] ?? text["en"]!;
}

class SkinQuestion {
  final String id;
  final Map<String, String> text;
  final List<SkinOption> options;
  final bool multiSelect;

  /// Modelga yuboriladigan inglizcha qisqa mazmun.
  final String promptLabel;

  const SkinQuestion({
    required this.id,
    required this.text,
    required this.options,
    required this.promptLabel,
    this.multiSelect = false,
  });

  String label(String lang) => text[lang] ?? text["en"]!;
}

/// Til kodini (uz/ru/en) qaytaradi, boshqa tillar uchun uz.
String skinLang(String languageCode) =>
    const ["uz", "ru", "en"].contains(languageCode) ? languageCode : "uz";

const List<SkinQuestion> skinQuestions = [
  SkinQuestion(
    id: "age",
    promptLabel: "Age group",
    text: {
      "uz": "Yoshingiz nechada?",
      "ru": "Сколько вам лет?",
      "en": "How old are you?",
    },
    options: [
      SkinOption("under18", {"uz": "18 yoshgacha", "ru": "До 18", "en": "Under 18"}),
      SkinOption("18_24", {"uz": "18–24", "ru": "18–24", "en": "18–24"}),
      SkinOption("25_34", {"uz": "25–34", "ru": "25–34", "en": "25–34"}),
      SkinOption("35_44", {"uz": "35–44", "ru": "35–44", "en": "35–44"}),
      SkinOption("45plus", {"uz": "45 va undan katta", "ru": "45 и старше", "en": "45 or older"}),
    ],
  ),
  SkinQuestion(
    id: "after_wash",
    promptLabel: "How the skin feels about 1 hour after washing",
    text: {
      "uz": "Yuzingizni yuvganingizdan 1 soat o'tib teringiz qanday his qilinadi?",
      "ru": "Как ощущается кожа через час после умывания?",
      "en": "How does your skin feel about an hour after washing?",
    },
    options: [
      SkinOption("tight", {"uz": "Tortishadi, quruq", "ru": "Стянутая, сухая", "en": "Tight and dry"}),
      SkinOption("comfortable", {"uz": "Qulay, normal", "ru": "Комфортно, нормально", "en": "Comfortable, normal"}),
      SkinOption("tzone_shiny", {"uz": "Faqat peshona, burun, iyak yaltiraydi", "ru": "Блестит только Т-зона", "en": "Only the T-zone is shiny"}),
      SkinOption("all_shiny", {"uz": "Butun yuz yaltiraydi", "ru": "Блестит всё лицо", "en": "Shiny all over"}),
    ],
  ),
  SkinQuestion(
    id: "shine",
    promptLabel: "Oiliness during the day",
    text: {
      "uz": "Kun davomida yuzingiz qanchalik yog'lanadi?",
      "ru": "Насколько кожа жирнится в течение дня?",
      "en": "How oily does your face get during the day?",
    },
    options: [
      SkinOption("never_flaky", {"uz": "Yog'lanmaydi, ba'zan po'st tashlaydi", "ru": "Не жирнится, иногда шелушится", "en": "Never oily, sometimes flaky"}),
      SkinOption("rarely", {"uz": "Kam yog'lanadi", "ru": "Редко", "en": "Rarely"}),
      SkinOption("tzone_midday", {"uz": "Tushga kelib T-zona yog'lanadi", "ru": "К обеду жирнится Т-зона", "en": "T-zone gets oily by midday"}),
      SkinOption("all_day", {"uz": "Butun kun kuchli yog'lanadi", "ru": "Сильно жирнится весь день", "en": "Very oily all day"}),
    ],
  ),
  SkinQuestion(
    id: "pores",
    promptLabel: "Pore size",
    text: {
      "uz": "Teri teshiklari (poralar) qanday?",
      "ru": "Как выглядят поры?",
      "en": "How visible are your pores?",
    },
    options: [
      SkinOption("invisible", {"uz": "Deyarli ko'rinmaydi", "ru": "Почти не видны", "en": "Barely visible"}),
      SkinOption("nose", {"uz": "Faqat burunda ko'rinadi", "ru": "Видны только на носу", "en": "Visible on the nose"}),
      SkinOption("enlarged", {"uz": "Burun va yuzda kattalashgan", "ru": "Расширены на носу и щеках", "en": "Enlarged on nose and cheeks"}),
    ],
  ),
  SkinQuestion(
    id: "breakouts",
    promptLabel: "Acne / breakout frequency",
    text: {
      "uz": "Husnbuzar (prish) qanchalik tez-tez chiqadi?",
      "ru": "Как часто появляются высыпания?",
      "en": "How often do you get breakouts?",
    },
    options: [
      SkinOption("never", {"uz": "Deyarli chiqmaydi", "ru": "Почти никогда", "en": "Almost never"}),
      SkinOption("sometimes", {"uz": "Ba'zan, bir-ikkita", "ru": "Иногда, единичные", "en": "Sometimes, a few"}),
      SkinOption("often", {"uz": "Tez-tez chiqadi", "ru": "Часто", "en": "Often"}),
      SkinOption("severe", {"uz": "Doim, og'riqli va chuqur", "ru": "Постоянно, болезненные и глубокие", "en": "Constantly, painful and deep"}),
    ],
  ),
  SkinQuestion(
    id: "sensitivity",
    promptLabel: "Sensitivity (redness, stinging with new products)",
    text: {
      "uz": "Yangi vositadan keyin qizarish, achishish bo'ladimi?",
      "ru": "Бывает ли покраснение или жжение от новых средств?",
      "en": "Do new products cause redness or stinging?",
    },
    options: [
      SkinOption("never", {"uz": "Yo'q", "ru": "Нет", "en": "No"}),
      SkinOption("sometimes", {"uz": "Ba'zan", "ru": "Иногда", "en": "Sometimes"}),
      SkinOption("often", {"uz": "Tez-tez", "ru": "Часто", "en": "Often"}),
    ],
  ),
  SkinQuestion(
    id: "concerns",
    promptLabel: "Main skin concerns",
    multiSelect: true,
    text: {
      "uz": "Sizni nima ko'proq bezovta qiladi? (bir nechtasini tanlang)",
      "ru": "Что беспокоит больше всего? (можно несколько)",
      "en": "What concerns you most? (choose any)",
    },
    options: [
      SkinOption("acne", {"uz": "Husnbuzar", "ru": "Акне", "en": "Acne"}),
      SkinOption("pigmentation", {"uz": "Dog'lar, pigmentatsiya", "ru": "Пятна, пигментация", "en": "Dark spots"}),
      SkinOption("wrinkles", {"uz": "Ajinlar", "ru": "Морщины", "en": "Wrinkles"}),
      SkinOption("dryness", {"uz": "Quruqlik, po'st tashlash", "ru": "Сухость, шелушение", "en": "Dryness, flaking"}),
      SkinOption("redness", {"uz": "Qizarish", "ru": "Покраснения", "en": "Redness"}),
      SkinOption("pores", {"uz": "Kattalashgan poralar", "ru": "Расширенные поры", "en": "Enlarged pores"}),
      SkinOption("dullness", {"uz": "Xira, charchagan teri", "ru": "Тусклая кожа", "en": "Dull skin"}),
      SkinOption("dark_circles", {"uz": "Ko'z osti qorayishi", "ru": "Тёмные круги", "en": "Dark circles"}),
    ],
  ),
  SkinQuestion(
    id: "sun",
    promptLabel: "Daily sun exposure",
    text: {
      "uz": "Kuniga quyoshda qancha vaqt bo'lasiz?",
      "ru": "Сколько времени в день вы на солнце?",
      "en": "How much time do you spend in the sun daily?",
    },
    options: [
      SkinOption("low", {"uz": "30 daqiqagacha", "ru": "До 30 минут", "en": "Under 30 minutes"}),
      SkinOption("medium", {"uz": "1–2 soat", "ru": "1–2 часа", "en": "1–2 hours"}),
      SkinOption("high", {"uz": "2 soatdan ko'p", "ru": "Больше 2 часов", "en": "More than 2 hours"}),
    ],
  ),
  SkinQuestion(
    id: "spf",
    promptLabel: "Sunscreen use",
    text: {
      "uz": "Quyoshdan himoya kremi (SPF) ishlatasizmi?",
      "ru": "Пользуетесь ли солнцезащитным кремом (SPF)?",
      "en": "Do you use sunscreen (SPF)?",
    },
    options: [
      SkinOption("daily", {"uz": "Har kuni", "ru": "Каждый день", "en": "Every day"}),
      SkinOption("sometimes", {"uz": "Ba'zan", "ru": "Иногда", "en": "Sometimes"}),
      SkinOption("never", {"uz": "Ishlatmayman", "ru": "Не пользуюсь", "en": "Never"}),
    ],
  ),
  SkinQuestion(
    id: "routine",
    promptLabel: "Products currently used",
    multiSelect: true,
    text: {
      "uz": "Hozir qaysi vositalarni ishlatasiz?",
      "ru": "Какие средства вы сейчас используете?",
      "en": "Which products do you use now?",
    },
    options: [
      SkinOption("cleanser", {"uz": "Yuvish vositasi", "ru": "Очищающее средство", "en": "Cleanser"}),
      SkinOption("toner", {"uz": "Tonik", "ru": "Тоник", "en": "Toner"}),
      SkinOption("serum", {"uz": "Zardob (serum)", "ru": "Сыворотка", "en": "Serum"}),
      SkinOption("moisturizer", {"uz": "Namlovchi krem", "ru": "Увлажняющий крем", "en": "Moisturizer"}),
      SkinOption("sunscreen", {"uz": "SPF krem", "ru": "SPF крем", "en": "Sunscreen"}),
      SkinOption("none", {"uz": "Hech narsa", "ru": "Ничего", "en": "Nothing"}),
    ],
  ),
  SkinQuestion(
    id: "reactions",
    promptLabel: "Known reactions or ingredients to avoid",
    multiSelect: true,
    text: {
      "uz": "Qaysi moddalardan reaksiya bo'lgan?",
      "ru": "На какие компоненты была реакция?",
      "en": "Have any ingredients caused a reaction?",
    },
    options: [
      SkinOption("fragrance", {"uz": "Atir, xushbo'y moddalar", "ru": "Отдушки", "en": "Fragrance"}),
      SkinOption("alcohol", {"uz": "Spirt", "ru": "Спирт", "en": "Alcohol"}),
      SkinOption("acids_retinol", {"uz": "Kislotalar yoki retinol", "ru": "Кислоты или ретинол", "en": "Acids or retinol"}),
      SkinOption("none", {"uz": "Bo'lmagan", "ru": "Не было", "en": "None"}),
      SkinOption("unknown", {"uz": "Bilmayman", "ru": "Не знаю", "en": "Not sure"}),
    ],
  ),
  SkinQuestion(
    id: "sleep",
    promptLabel: "Average sleep per night",
    text: {
      "uz": "Odatda necha soat uxlaysiz?",
      "ru": "Сколько часов вы обычно спите?",
      "en": "How many hours do you usually sleep?",
    },
    options: [
      SkinOption("under6", {"uz": "6 soatdan kam", "ru": "Меньше 6 часов", "en": "Less than 6 hours"}),
      SkinOption("6_8", {"uz": "6–8 soat", "ru": "6–8 часов", "en": "6–8 hours"}),
      SkinOption("over8", {"uz": "8 soatdan ko'p", "ru": "Больше 8 часов", "en": "More than 8 hours"}),
    ],
  ),
  SkinQuestion(
    id: "pregnancy",
    promptLabel: "Pregnant or breastfeeding",
    text: {
      "uz": "Homiladormisiz yoki emizasizmi?",
      "ru": "Вы беременны или кормите грудью?",
      "en": "Are you pregnant or breastfeeding?",
    },
    options: [
      SkinOption("yes", {"uz": "Ha", "ru": "Да", "en": "Yes"}),
      SkinOption("no", {"uz": "Yo'q", "ru": "Нет", "en": "No"}),
      SkinOption("skip", {"uz": "Aytmaslikni afzal ko'raman", "ru": "Предпочитаю не отвечать", "en": "Prefer not to say"}),
    ],
  ),
];

/// Sahifa matnlari.
const Map<String, Map<String, String>> skinTexts = {
  "home_title": {
    "uz": "Yuz terisi testi",
    "ru": "Тест кожи лица",
    "en": "Face skin test",
  },
  "home_subtitle": {
    "uz": "13 ta savol, AI teringizga mos parvarishni tavsiya qiladi",
    "ru": "13 вопросов, ИИ подберёт уход для вашей кожи",
    "en": "13 questions, AI suggests care for your skin",
  },
  "start": {"uz": "Testni boshlash", "ru": "Начать тест", "en": "Start the test"},
  "retake": {"uz": "Testni qayta topshirish", "ru": "Пройти заново", "en": "Retake the test"},
  "last_result": {"uz": "Oxirgi natijam", "ru": "Мой последний результат", "en": "My last result"},
  "next": {"uz": "Keyingi", "ru": "Далее", "en": "Next"},
  "back": {"uz": "Orqaga", "ru": "Назад", "en": "Back"},
  "finish": {"uz": "Natijani olish", "ru": "Получить результат", "en": "Get my result"},
  "question_of": {"uz": "Savol {0} / {1}", "ru": "Вопрос {0} из {1}", "en": "Question {0} of {1}"},
  "analyzing": {
    "uz": "AI teringizni tahlil qilmoqda...",
    "ru": "ИИ анализирует вашу кожу...",
    "en": "AI is analyzing your skin...",
  },
  "result_title": {"uz": "Sizning natijangiz", "ru": "Ваш результат", "en": "Your result"},
  "skin_type": {"uz": "Teri turi", "ru": "Тип кожи", "en": "Skin type"},
  "routine": {"uz": "Kundalik parvarish", "ru": "Ежедневный уход", "en": "Daily routine"},
  "recommended": {"uz": "Tavsiya etiladi", "ru": "Рекомендуется", "en": "Recommended"},
  "avoid": {"uz": "Ehtiyot bo'ling", "ru": "Лучше избегать", "en": "Better to avoid"},
  "shop_categories": {
    "uz": "Do'kondagi mos mahsulotlar",
    "ru": "Подходящие товары в магазине",
    "en": "Matching products in our shop",
  },
  "see_specialist": {
    "uz": "Javoblaringizga ko'ra teringizni dermatolog ko'rishi tavsiya etiladi.",
    "ru": "По вашим ответам рекомендуется показать кожу дерматологу.",
    "en": "Based on your answers, we recommend seeing a dermatologist.",
  },
  "disclaimer_title": {"uz": "Muhim ogohlantirish", "ru": "Важное предупреждение", "en": "Important notice"},
  "disclaimer": {
    "uz": "Bu natija sun'iy intellekt (AI) tomonidan sizning javoblaringiz asosida berilgan va tibbiy tashxis emas. Teringiz haqidagi haqiqiy va aniq natijani faqat kosmetolog yoki dermatolog (teri shifokori) ko'rikdan keyin bera oladi. Yangi vositani ishlatishdan oldin uni terining kichik qismida sinab ko'ring.",
    "ru": "Этот результат сформирован искусственным интеллектом (ИИ) на основе ваших ответов и не является медицинским диагнозом. Настоящий и точный результат о вашей коже может дать только косметолог или дерматолог после осмотра. Перед использованием нового средства проверьте его на небольшом участке кожи.",
    "en": "This result is generated by artificial intelligence (AI) from your answers and is not a medical diagnosis. Only a cosmetologist or dermatologist can give a real, accurate assessment of your skin after an examination. Patch-test any new product on a small area of skin first.",
  },
  "intro_body": {
    "uz": "13 ta qisqa savolga javob bering. AI teringiz turini aniqlab, qanday parvarish va mahsulotlar mos kelishini tavsiya qiladi.",
    "ru": "Ответьте на 13 коротких вопросов. ИИ определит тип кожи и подскажет, какой уход и средства вам подойдут.",
    "en": "Answer 13 short questions. AI will estimate your skin type and suggest the care and products that suit you.",
  },
  "error": {
    "uz": "Tahlil qilib bo'lmadi. Internetni tekshirib, qayta urinib ko'ring.",
    "ru": "Не удалось выполнить анализ. Проверьте интернет и попробуйте снова.",
    "en": "Analysis failed. Check your connection and try again.",
  },
  "limit": {
    "uz": "Bugungi test limiti tugadi. Ertaga qayta urinib ko'ring.",
    "ru": "Лимит тестов на сегодня исчерпан. Попробуйте завтра.",
    "en": "You have reached today's test limit. Please try again tomorrow.",
  },
  "retry": {"uz": "Qayta urinish", "ru": "Повторить", "en": "Try again"},
  "type_dry": {"uz": "Quruq", "ru": "Сухая", "en": "Dry"},
  "type_oily": {"uz": "Yog'li", "ru": "Жирная", "en": "Oily"},
  "type_combination": {"uz": "Aralash", "ru": "Комбинированная", "en": "Combination"},
  "type_normal": {"uz": "Normal", "ru": "Нормальная", "en": "Normal"},
  "type_sensitive": {"uz": "Sezgir", "ru": "Чувствительная", "en": "Sensitive"},
};

String skinText(String key, String lang) =>
    skinTexts[key]?[lang] ?? skinTexts[key]?["en"] ?? key;
