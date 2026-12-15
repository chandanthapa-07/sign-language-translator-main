enum Language { en, hi, ne, ar }

/// Everything the app says, in English, Hindi, Nepali or Arabic, including the
/// gesture names from labels_translation.json, which app.py sends when the app
/// connects. `_pick` order everywhere is Arabic, English, Hindi, Nepali.
class AppText {
  const AppText(this.language, this.translations);

  final Language language;

  /// Gesture label -> {"en": ..., "ar": ..., "hi": ..., "ne": ...}; null for "nothing".
  final Map<String, Map<String, String>?> translations;

  bool get isArabic => language == Language.ar;

  String _pick(String arabic, String english, String hindi, String nepali) =>
      switch (language) {
        Language.ar => arabic,
        Language.en => english,
        Language.hi => hindi,
        Language.ne => nepali,
      };

  /// The text shown for a gesture label (falls back to English, then the label).
  String word(String label) {
    if (label == 'nothing') return _pick('لا إشارة', 'No sign', 'कोई संकेत नहीं', 'कुनै सङ्केत छैन');
    return translations[label]?[language.name] ??
        translations[label]?['en'] ??
        label.replaceAll('_', ' ');
  }

  String get title => _pick('مترجم لغة الإشارة', 'Sign Language Translator', 'सांकेतिक भाषा अनुवादक', 'साङ्केतिक भाषा अनुवादक');
  String get clear => _pick('مسح المحادثة', 'Clear chat', 'बातचीत साफ़ करें', 'कुराकानी खाली गर्नुहोस्');
  String get undo => _pick('تراجع', 'Undo', 'पूर्ववत करें', 'उल्टो गर्नुहोस्');
  String get startTest => _pick('اختبار الدقة', 'Accuracy test', 'सटीकता परीक्षण', 'शुद्धता परीक्षण');
  String get stopTest => _pick('إيقاف الاختبار', 'Stop test', 'परीक्षण रोकें', 'परीक्षण रोक्नुहोस्');
  String get close => _pick('إغلاق', 'Close', 'बंद करें', 'बन्द गर्नुहोस्');
  String get cameraOff => _pick('إيقاف الكاميرا', 'Turn the camera off', 'कैमरा बंद करें', 'क्यामेरा बन्द गर्नुहोस्');
  String get cameraOn => _pick('تشغيل الكاميرا', 'Turn the camera on', 'कैमरा चालू करें', 'क्यामेरा खोल्नुहोस्');
  String get soundOn => _pick('الصوت مفعّل', 'Sound on', 'ध्वनि चालू', 'ध्वनि खोलिएको छ');
  String get soundMuted => _pick('الصوت مكتوم', 'Sound muted', 'ध्वनि बंद', 'ध्वनि म्यूट गरिएको छ');

  /// Shown instead of [soundOn] when the words are on screen in a language this
  /// device has no voice for, so they are spoken with the English voice.
  String get soundFallbackVoice => _pick('الصوت: إنجليزي', 'Sound on', 'ध्वनि: अंग्रेज़ी', 'ध्वनि: अङ्ग्रेजी');

  /// Kept for compatibility with older call sites.
  String get soundEnglishVoice => soundFallbackVoice;
  String get darkMode => _pick('الوضع الداكن', 'Dark mode', 'डार्क मोड', 'डार्क मोड');
  String get lightMode => _pick('الوضع الفاتح', 'Light mode', 'लाइट मोड', 'लाइट मोड');
  String get more => _pick('المزيد', 'More', 'और', 'थप');
  String get showGuesses => _pick('إظهار نسب التوقع', 'Show the guesses', 'अनुमान दिखाएं', 'अनुमान देखाउनुहोस्');
  String get hideGuesses => _pick('إخفاء نسب التوقع', 'Hide the guesses', 'अनुमान छिपाएं', 'अनुमान लुकाउनुहोस्');
  String get history => _pick('السجل', 'History', 'इतिहास', 'इतिहास');
  String get emptyChat =>
      _pick('الكلمات المترجمة تظهر هنا.', 'Translated words appear here.', 'अनुवादित शब्द यहाँ दिखेंगे।', 'अनुवादित शब्दहरू यहाँ देखिनेछन्।');
  String get waitingForCamera =>
      _pick('بانتظار صورة الكاميرا…', 'Waiting for the camera…', 'कैमरे की प्रतीक्षा है…', 'क्यामेराको प्रतीक्षा…');
  String get noPredictions => _pick('أعلى التوقعات تظهر هنا عند ظهور اليد.', 'The top guesses appear here when a hand is in view.', 'जब हाथ दिखेगा तो शीर्ष अनुमान यहाँ दिखेंगे।', 'हात देखिएपछि शीर्ष अनुमान यहाँ देखिनेछन्।');

  // The sentence line.
  String get emptySentence => _pick('الكلمات تتجمع هنا لتكوين جملة.', 'Words gather here into a sentence.', 'शब्द यहाँ मिलकर वाक्य बनते हैं।', 'शब्दहरू यहाँ मिलेर वाक्य बन्छन्।');
  String get speakSentence => _pick('انطق الجملة', 'Speak the sentence', 'वाक्य बोलें', 'वाक्य भन्नुहोस्');
  String get newSentence => _pick('جملة جديدة', 'New sentence', 'नया वाक्य', 'नयाँ वाक्य');

  String status(String status, String? error) => switch (status) {
    'starting' => _pick('جارٍ التشغيل…', 'Starting…', 'शुरू हो रहा है…', 'सुरु हुँदैछ…'),
    'watching' => _pick('اليد ظاهرة', 'Hand in view', 'हाथ दिख रहा है', 'हात देखिएको छ'),
    'no_hands' => _pick('لا توجد يد', 'No hands', 'कोई हाथ नहीं', 'हात छैन'),
    'no_body' => _pick('الرأس والكتفان غير ظاهرين', 'Head and shoulders not in view', 'सिर और कंधे नहीं दिख रहे', 'टाउको र काँध देखिएको छैन'),
    'camera_off' => _pick('الكاميرا متوقفة', 'The camera is off', 'कैमरा बंद है', 'क्यामेरा बन्द छ'),
    'error' => '${_pick('خطأ', 'Error', 'त्रुटि', 'त्रुटि')}: $error',
    'offline' => _pick('غير متصل بالمترجم', 'Not connected to the translator', 'अनुवादक से कनेक्ट नहीं है', 'अनुवादकसँग जडान छैन'),
    _ => status,
  };

  /// What to change about where the signer sits, or null when nothing needs changing.
  String? hint(String? hint) => switch (hint) {
    'move_closer' => _pick('الاقتراب من الكاميرا', 'Move closer to the camera', 'कैमरे के पास आएं', 'क्यामेराको नजिक आउनुहोस्'),
    'move_back' => _pick('الابتعاد قليلاً', 'Move back a little', 'थोड़ा पीछे हटें', 'थोरै पछाडि सर्नुहोस्'),
    'center_yourself' => _pick('الجلوس في نص الصورة', 'Sit in the middle of the picture', 'तस्वीर के बीच में बैठें', 'तस्बिरको बीचमा बस्नुहोस्'),
    _ => null,
  };

  // The help page.
  String get help => _pick('المساعدة', 'Help', 'सहायता', 'सहयोग');
  String get howToUse => _pick('طريقة الاستخدام', 'How to use', 'उपयोग कैसे करें', 'कसरी प्रयोग गर्ने');
  String get signs => _pick('الإشارات', 'Signs', 'संकेत', 'सङ्केतहरू');
  String get faq => _pick('الأسئلة الشائعة', 'FAQ', 'सामान्य प्रश्न', 'प्रश्नोत्तर');
  String get signsSource => _pick('الشرح والفيديوهات من قاموس لغة الإشارة السعودية، الجمعية السعودية للإعاقة السمعية.', 'The steps and videos come from the Saudi Sign Language dictionary, by the Saudi Association for Hearing Impairment.', 'चरण और वीडियो सऊदी सांकेतिक भाषा शब्दकोश, सऊदी एसोसिएशन फॉर हियरिंग इम्पेयरमेंट से हैं।', 'चरणहरू र भिडियोहरू साउदी साङ्केतिक भाषा शब्दकोश, साउदी एसोसिएसन फर हियरिङ इम्पेयरमेन्टबाट हुन्।');
  String get oneHand => _pick('باليد اليمنى', 'Right hand', 'दायां हाथ', 'दायाँ हात');
  String get bothHands => _pick('باليدين', 'Both hands', 'दोनों हाथ', 'दुवै हात');
  String get watchVideo => _pick('مشاهدة الفيديو', 'Watch the video', 'वीडियो देखें', 'भिडियो हेर्नुहोस्');
  String get videoFailed => _pick('تعذّر فتح الفيديو. يجب التأكد من الاتصال بالإنترنت.', "Couldn't open the video. Check the internet connection.", 'वीडियो नहीं खुल सका। इंटरनेट कनेक्शन जांचें।', 'भिडियो खोल्न सकिएन। इन्टरनेट जडान जाँच गर्नुहोस्।');

  /// Every word the model knows, in the shown language.
  List<String> get knownWords => [
    for (final MapEntry(:key, :value) in translations.entries)
      if (value != null) word(key),
  ];

  /// The steps on the help page, as (title, details).
  List<(String, String)> get steps => [
    (
      _pick('الجلوس أمام الكاميرا', 'Sit in front of the camera', 'कैमरे के सामने बैठें', 'क्यामेराको अगाडि बस्नुहोस्'),
      _pick('يجب أن يظهر الرأس والكتفان والبطن في الصورة. وإذا ظهرت رسالة برتقالية على الصورة، مثل «الاقتراب من الكاميرا»، فهي توضح ما يلزم تغييره.', 'Your head, shoulders and stomach need to be in the picture. An orange message on the picture, such as “Move closer to the camera”, says what to change.', 'आपका सिर, कंधे और पेट तस्वीर में होना चाहिए। तस्वीर पर नारंगी संदेश, जैसे “कैमरे के पास आएं”, बताता है कि क्या बदलना है।', 'तपाईंको टाउको, काँध र पेट तस्बिरमा हुनुपर्छ। तस्बिरमा आउने सुन्तला सन्देश, जस्तै “क्यामेराको नजिक आउनुहोस्”, के परिवर्तन गर्ने भनेर बताउँछ।'),
    ),
    (
      _pick('أداء الإشارة', 'Make the sign', 'संकेत बनाएं', 'सङ्केत गर्नुहोस्'),
      _pick('تُؤدى الإشارة مرة واحدة بسرعة طبيعية، وتظهر الكلمة بعد لحظات. وشرح كل إشارة في تبويب «الإشارات».', 'Make the sign once at a natural speed. The word appears a moment later. The Signs tab shows how to make each one.', 'संकेत स्वाभाविक गति से एक बार बनाएं। शब्द थोड़ी देर में दिखेगा। संकेत टैब में हर संकेत बनाने का तरीका है।', 'सङ्केत स्वाभाविक गतिमा एकपटक गर्नुहोस्। शब्द केही क्षणपछि देखिनेछ। सङ्केत ट्याबमा प्रत्येक सङ्केत गर्ने तरिका छ।'),
    ),
    (
      _pick('خفض اليدين', 'Lower your hands', 'अपने हाथ नीचे रखें', 'आफ्ना हात तल राख्नुहोस्'),
      _pick('بعد كل كلمة تنزل اليدان نحو ثانية، ثم تبدأ الإشارة التالية.', 'After each word, lower your hands for about a second, then start the next sign.', 'प्रत्येक शब्द के बाद, लगभग एक सेकंड हाथ नीचे रखें, फिर अगला संकेत शुरू करें।', 'प्रत्येक शब्दपछि, लगभग एक सेकेन्ड हात तल राख्नुहोस्, अनि अर्को सङ्केत सुरु गर्नुहोस्।'),
    ),
    (
      _pick('تكوين الجملة', 'Build the sentence', 'वाक्य बनाएं', 'वाक्य बनाउनुहोस्'),
      _pick('تتجمع الكلمات في السطر تحت الصورة. وبجانبه أزرار نطق الجملة، والتراجع عن آخر كلمة، وبدء جملة جديدة.', 'Words gather in the line under the picture. The buttons next to it speak the sentence, undo the last word, and start a new sentence.', 'शब्द तस्वीर के नीचे की पंक्ति में इकट्ठे होते हैं। उसके पास के बटन वाक्य बोलते हैं, अंतिम शब्द हटाते हैं, और नया वाक्य शुरू करते हैं।', 'शब्दहरू तस्बिरमुनिको लाइनमा सङ्कलन हुन्छन्। त्यसका छेउका बटनहरूले वाक्य बोल्छन्, अन्तिम शब्द हटाउँछन्, र नयाँ वाक्य सुरु गर्छन्।'),
    ),
    (
      _pick('الأزرار في الأعلى', 'The buttons at the top', 'ऊपर के बटन', 'माथिका बटनहरू'),
      _pick('تتحكم في الكاميرا والصوت والوضع الداكن واللغة. وفي قائمة المزيد (⋮) اختبار الدقة، وإظهار نسب التوقع، ومسح المحادثة.', 'They control the camera, the sound, dark mode and the language. The More menu (⋮) has the accuracy test, the guesses, and clearing the chat.', 'ये कैमरा, ध्वनि, डार्क मोड और भाषा को नियंत्रित करते हैं। अधिक मेनू (⋮) में सटीकता परीक्षण, अनुमान और बातचीत साफ़ करना है।', 'यीले क्यामेरा, ध्वनि, डार्क मोड र भाषा नियन्त्रण गर्छन्। थप मेनु (⋮) मा शुद्धता परीक्षण, अनुमानहरू र कुराकानी खाली गर्ने विकल्प छ।'),
    ),
  ];

  /// The frequently asked questions, as (question, answer).
  List<(String, String)> get questions {
    final words = knownWords;
    return [
      (
        _pick('ما الكلمات التي يفهمها التطبيق؟', 'Which words does the app know?', 'ऐप कौन से शब्द जानता है?', 'एपले कुन शब्दहरू बुझ्छ?'),
        words.isEmpty
            ? _pick('تظهر القائمة هنا بعد الاتصال بالمترجم.', 'The list appears here once the translator is connected.', 'अनुवादक कनेक्ट होते ही सूची यहाँ दिखेगी।', 'अनुवादक जडान भएपछि सूची यहाँ देखिनेछ।')
            : _pick(
                'يفهم ${words.length} كلمة من قاموس لغة الإشارة السعودية: ${words.join('، ')}.',
                '${words.length} words from the Saudi Sign Language dictionary: ${words.join(', ')}.',
                '${words.length} शब्द सऊदी सांकेतिक भाषा शब्दकोश से: ${words.join(', ')}।',
                '${words.length} शब्दहरू साउदी साङ्केतिक भाषा शब्दकोशबाट: ${words.join(', ')}।',
              ),
      ),
      (
        _pick('لماذا لا تظهر الكلمة؟', "Why doesn't the word appear?", 'शब्द क्यों नहीं दिखता?', 'शब्द किन देखिँदैन?'),
        _pick('يجب أن تكون الإشارة مثل شرحها في تبويب «الإشارات»، وأن يظهر الرأس والكتفان في الصورة مع إضاءة جيدة. والدقة تختلف من كلمة إلى أخرى. ولمعرفة ما يراه المترجم، يمكن إظهار نسب التوقع من قائمة المزيد (⋮).', 'The sign needs to match the Signs tab, with your head and shoulders in the picture and good light. Accuracy differs from word to word. To see what the translator is seeing, show the guesses from the More menu (⋮).', 'संकेत संकेत टैब से मेल खाना चाहिए, सिर और कंधे तस्वीर में हों और अच्छी रोशनी हो। सटीकता हर शब्द में अलग है। अनुवादक क्या देख रहा है, जानने के लिए अधिक मेनू (⋮) से अनुमान दिखाएं।', 'सङ्केत सङ्केत ट्याबसँग मिल्नुपर्छ, टाउको र काँध तस्बिरमा हुनुपर्छ र राम्रो उज्यालो हुनुपर्छ। शुद्धता शब्दैपिच्छे फरक हुन्छ। अनुवादकले के देखिरहेको छ भनेर हेर्न थप मेनु (⋮) बाट अनुमान देखाउनुहोस्।'),
      ),
      (
        _pick('لماذا ظهرت كلمة خاطئة؟', 'Why did a wrong word appear?', 'गलत शब्द क्यों दिखा?', 'गलत शब्द किन देखियो?'),
        _pick('قد يفسر المترجم حركة عادية على أنها إشارة، أو يخلط بين إشارتين متشابهتين. وزر التراجع يحذف آخر كلمة.', 'The translator can mistake an ordinary movement for a sign, or mix up two similar signs. The undo button removes the last word.', 'अनुवादक सामान्य हरकत को संकेत समझ सकता है, या दो मिलते-जुलते संकेतों को मिला सकता है। पूर्ववत बटन अंतिम शब्द हटाता है।', 'अनुवादकले साधारण चाललाई सङ्केत ठान्न सक्छ, वा उस्तै दुई सङ्केतलाई मिसाउन सक्छ। उल्टो गर्ने बटनले अन्तिम शब्द हटाउँछ।'),
      ),
      (
        _pick('لماذا لا تتكرر الكلمة نفسها؟', "Why doesn't the same word repeat?", 'एक ही शब्द दोहराता क्यों नहीं?', 'उही शब्द किन दोहोरिँदैन?'),
        _pick('لمنع التكرار بالخطأ، لا تظهر الكلمة نفسها مرتين خلال 4 ثوانٍ. ولتكرارها تنزل اليدان، ثم تُعاد الإشارة بعد هذه المدة.', 'To avoid repeating by mistake, the same word never appears twice within 4 seconds. To repeat it, lower your hands and sign again after that.', 'गलती से दोहराने से बचने के लिए, एक ही शब्द 4 सेकंड के भीतर दो बार नहीं दिखता। दोहराने के लिए हाथ नीचे रखें और उसके बाद फिर से संकेत बनाएं।', 'गल्तीले दोहोरिनबाट जोगिन, एउटै शब्द ४ सेकेन्डभित्र दुईपटक देखिँदैन। दोहोर्‍याउन हात तल राखेर त्यसपछि फेरि सङ्केत गर्नुहोस्।'),
      ),
      (
        _pick('بأي يد تُؤدى الإشارة؟', 'Which hand should I sign with?', 'मैं किस हाथ से संकेत बनाऊं?', 'कुन हातले सङ्केत गर्नुपर्छ?'),
        _pick('باليد اليمنى كما في القاموس، وباليدين في الإشارات التي تحتاجهما، مثل «مساعدة». والإشارة باليد اليسرى قد لا تُقرأ. أما اليد غير المستخدمة فتبقى في أي وضع مريح.', 'With the right hand, as in the dictionary, and with both hands in signs that need them, such as “Help”. Signs made with the left hand may not be read. The free hand can stay in any comfortable position.', 'शब्दकोश के अनुसार दाएं हाथ से, और जहाँ ज़रूरी हो वहाँ दोनों हाथों से, जैसे “मदद”। बाएं हाथ से बने संकेत नहीं पढ़े जा सकते। खाली हाथ किसी आरामदायक स्थिति में रह सकता है।', 'शब्दकोशमा भएझैं दायाँ हातले, र चाहिने सङ्केतहरूमा दुवै हातले, जस्तै “मदत”। बायाँ हातले गरिएका सङ्केत पढ्न सकिँदैन। खाली हात कुनै आरामदायी अवस्थामा रहन सक्छ।'),
      ),
      (
        _pick('لماذا تُنطق الكلمات بالإنجليزية؟', 'Why are the words spoken in English?', 'शब्द अंग्रेज़ी में क्यों बोले जाते हैं?', 'शब्दहरू अंग्रेजीमा किन बोलिन्छन्?'),
        _pick('النطق يستخدم الأصوات المثبتة على الجهاز. وإذا لم يوجد صوت عربي تُنطق الكلمة بالإنجليزية، ويمكن إضافة صوت عربي من إعدادات الجهاز.', 'Speech uses the voices installed on the device. Without an Arabic voice, words are spoken in English. An Arabic voice can be added in the device settings.', 'ध्वनि डिवाइस पर इंस्टॉल आवाज़ों का उपयोग करती है। चुनी हुई भाषा की आवाज़ न होने पर शब्द अंग्रेज़ी में बोले जाते हैं। अपने डिवाइस की सेटिंग में अपनी भाषा की आवाज़ जोड़ सकते हैं।', 'बोली डिभाइसमा जडान भएका आवाजहरू प्रयोग गर्छ। छानिएको भाषाको आवाज नभएमा शब्दहरू अंग्रेजीमा बोलिन्छन्। तपाईं आफ्नो डिभाइसको सेटिङमा आफ्नो भाषाको आवाज थप्न सक्नुहुन्छ।'),
      ),
      (
        _pick('هل يترجم جملاً كاملة؟', 'Does it translate whole sentences?', 'क्या यह पूरे वाक्य अनुवाद करता है?', 'के यसले पूरा वाक्य अनुवाद गर्छ?'),
        _pick('يترجم كلمة كلمة، وتتكوّن الجملة من الكلمات بترتيبها، ولا يعدّل قواعدها.', 'It translates one word at a time. The sentence keeps the words in order, and the app doesn’t change their grammar.', 'यह एक समय में एक शब्द अनुवाद करता है। वाक्य शब्दों को उसी क्रम में रखता है, और ऐप उनके व्याकरण को नहीं बदलता।', 'यसले एकैपटकमा एउटा शब्द अनुवाद गर्छ। वाक्य शब्दहरूलाई त्यही क्रममा राख्छ, र एपले तिनको व्याकरण परिवर्तन गर्दैन।'),
      ),
      (
        _pick('هل يُغني عن المترجم البشري؟', 'Can it replace a human interpreter?', 'क्या यह मानव दुभाषिए की जगह ले सकता है?', 'के यसले मानव दोभाषेको स्थान लिन सक्छ?'),
        _pick('لا. هذا مشروع تجريبي وقد يخطئ، فلا يُعتمد عليه في المواقف الطبية أو الطارئة.', "No. It's an experimental project and it can make mistakes, so don't rely on it in medical situations or emergencies.", 'नहीं। यह एक प्रयोगात्मक परियोजना है और गलती कर सकती है, इसलिए चिकित्सा स्थितियों या आपातकाल में इस पर भरोसा न करें।', 'होइन। यो एउटा प्रयोगात्मक परियोजना हो र गल्ती गर्न सक्छ, त्यसैले चिकित्सा अवस्था वा आपतकालमा यसमा भर पर्नुहोस्।'),
      ),
      (
        _pick('هل تُحفظ صورتي؟', 'Is my picture saved?', 'क्या मेरी तस्वीर सेव होती है?', 'के मेरो तस्बिर बचत हुन्छ?'),
        _pick('لا تُحفظ الصورة ولا تُرسل إلى الإنترنت، فالكاميرا والترجمة تعملان على هذا الكمبيوتر. ويُحفظ فيه سجل بالكلمات ونسب التوقع، بدون صور. وزر الكاميرا يوقفها تماماً.', "Your picture isn't saved or sent to the internet: the camera and the translation run on this computer. A log of the words and guesses is saved there, with no pictures. The camera button turns the camera off completely.", 'आपकी तस्वीर सेव नहीं होती और न इंटरनेट पर भेजी जाती है: कैमरा और अनुवाद इसी कंप्यूटर पर चलते हैं। वहाँ शब्दों और अनुमानों का लॉग सेव होता है, बिना तस्वीरों के। कैमरा बटन कैमरे को पूरी तरह बंद कर देता है।', 'तपाईंको तस्बिर बचत हुँदैन र इन्टरनेटमा पठाइँदैन: क्यामेरा र अनुवाद यही कम्प्युटरमा चल्छ। त्यहाँ शब्दहरू र अनुमानहरूको लग बचत हुन्छ, तस्बिर बिना। क्यामेरा बटनले क्यामेरा पूर्ण रूपमा बन्द गर्छ।'),
      ),
      (
        _pick('هل تُحفظ المحادثة؟', 'Is the chat saved?', 'क्या बातचीत सेव होती है?', 'के कुराकानी बचत हुन्छ?'),
        _pick('لا. تختفي الكلمات عند إغلاق التطبيق أو إعادة تحميله.', 'No. The words are gone when the app is closed or reloaded.', 'नहीं। ऐप बंद करने या रीलोड करने पर शब्द गायब हो जाते हैं।', 'होइन। एप बन्द वा रिलोड गर्दा शब्दहरू हराउँछन्।'),
      ),
      (
        _pick('ما اختبار الدقة؟', 'What is the accuracy test?', 'सटीकता परीक्षण क्या है?', 'शुद्धता परीक्षण के हो?'),
        _pick('يطلب التطبيق كل إشارة مرتين، مع 10 ثوانٍ لكل إشارة، ثم يعرض النتيجة. وهو يقيس دقة المترجم، لا مهارة المستخدم.', 'The app asks for each sign twice, with 10 seconds for each, then shows the score. It measures the translator, not you.', 'ऐप हर संकेत दो बार पूछता है, प्रत्येक के लिए 10 सेकंड, फिर स्कोर दिखाता है। यह अनुवादक को मापता है, आपको नहीं।', 'एपले प्रत्येक सङ्केत दुईपटक सोध्छ, प्रत्येकका लागि १० सेकेन्ड, अनि स्कोर देखाउँछ। यसले तपाईंलाई होइन, अनुवादकलाई नाप्छ।'),
      ),
      (
        _pick('ما معنى «غير متصل بالمترجم»؟', 'What does “Not connected to the translator” mean?', '“अनुवादक से कनेक्ट नहीं है” का क्या मतलब है?', '“अनुवादकसँग जडान छैन” को अर्थ के हो?'),
        _pick('التطبيق لا يصل إلى برنامج المترجم على الكمبيوتر. يجب التأكد من تشغيله، وبعدها يعود الاتصال تلقائياً.', "The app can't reach the translator program on the computer. Make sure it's running, and the app will reconnect by itself.", 'ऐप कंप्यूटर पर अनुवादक प्रोग्राम तक नहीं पहुँच पा रहा है। सुनिश्चित करें कि वह चल रहा है, और ऐप खुद फिर से कनेक्ट होगा।', 'एपले कम्प्युटरमा रहेको अनुवादक प्रोग्रामसम्म पुग्न सकेको छैन। यो चलिरहेको छ भन्ने सुनिश्चित गर्नुहोस्, र एप आफै फेरि जडान हुनेछ।'),
      ),
    ];
  }

  // The accuracy test.
  String progress(int current, int total) =>
      _pick('الاختبار: $current من $total', 'Test: $current of $total', 'परीक्षण: $total में से $current', 'परीक्षण: $total मध्ये $current');
  String get prompt => _pick('الإشارة المطلوبة', 'Sign this', 'यह संकेत बनाएं', 'यो सङ्केत गर्नुहोस्');
  String waiting(int seconds) =>
      _pick('بانتظار الإشارة… $seconds ث', 'Waiting for the sign… ${seconds}s', 'संकेत की प्रतीक्षा… ${seconds} सेकंड', 'सङ्केतको प्रतीक्षा… ${seconds} सेकेन्ड');
  String get correct => _pick('صحيح ✓', 'Correct ✓', 'सही ✓', 'सही ✓');
  String wrong(String shown) =>
      _pick('خطأ: ظهرت «$shown»', 'Wrong: showed “$shown”', 'गलत: “$shown” दिखा', 'गलत: “$shown” देखियो');
  String get missed => _pick('لم تظهر أي كلمة', 'No word appeared', 'कोई शब्द नहीं दिखा', 'कुनै शब्द देखिएन');
  String get rest => _pick('استراحة، اليدان للأسفل…', 'Rest, hands down…', 'आराम करें, हाथ नीचे…', 'आराम गर्नुहोस्, हात तल…');
  String result(int correct, int total) {
    final percent = total == 0 ? 0 : (100 * correct / total).round();
    return _pick('النتيجة: $correct من $total ($percent%)', 'Score: $correct of $total ($percent%)', 'स्कोर: $total में से $correct ($percent%)', 'स्कोर: $total मध्ये $correct ($percent%)');
  }

  String get saving => _pick('جارٍ حفظ النتيجة…', 'Saving the result…', 'परिणाम सेव हो रहा है…', 'नतिजा बचत हुँदैछ…');
  String saved(String file) =>
      _pick('حُفظت النتيجة في $file', 'Result saved to $file', 'परिणाम $file में सेव हुआ', 'नतिजा $file मा बचत भयो');
  String get notSaved => _pick('تعذّر حفظ النتيجة', "Couldn't save the result", 'परिणाम सेव नहीं हो सका', 'नतिजा बचत गर्न सकिएन');
  String get wordColumn => _pick('الكلمة', 'Word', 'शब्द', 'शब्द');
  String get attemptsColumn => _pick('المحاولتان', 'Attempts', 'प्रयास', 'प्रयासहरू');
  String get noWord => _pick('لا شيء', 'nothing', 'कुछ नहीं', 'केही छैन');
}
