#!/usr/bin/env python3
"""Writes wave-two fastlane listings (Play: all six, Apple: zh-Hans, hi, ar-SA).
Text is machine-quality and NOT natively reviewed. Questions stay EN/FR."""
import pathlib
R = pathlib.Path(__file__).resolve().parent.parent
M = R / 'fastlane' / 'metadata'
TERMS = 'https://roidnet.com/links/app-terms.html'
L = {
 'zh': dict(play='zh-CN', apple='zh-Hans',
  title='加拿大入籍考试 2027', short='20题45分钟模拟考、记忆盒、省份地图。题目为英语和法语。',
  name='加拿大入籍考试备考', sub='探索加拿大学习与模拟', kw='公民,入籍,宣誓,考试,题库,移民,学习指南,加拿大,练习,模拟,历史,政府',
  promo='按章节学习、用真实格式的模拟考试练习，并看着备考程度提升。可离线使用。',
  body=['按章节学习《发现加拿大》，用与官方考试相同的格式练习：20 道题、45 分钟、答对 15 题通过。','',
  '- 631 道原创题目，覆盖 11 个章节','- 考试日模拟、薄弱环节练习、记忆盒','- 词汇表与各章简短课程，可朗读','- 省份地图实验室、时间线、宣誓练习','- 可离线使用，无需账号','',
  '题目为英语和法语，菜单和按钮为简体中文。翻译为新内容，欢迎反馈。','',
  '本应用是独立的学习辅助工具，与加拿大政府或 IRCC 没有隶属关系，也不提供法律或移民建议。官方指南和考试规则为最终依据。']),
 'hi': dict(play='hi-IN', apple='hi',
  title='कनाडा नागरिकता टेस्ट 2027', short='20 प्रश्न, 45 मिनट के मॉक टेस्ट, मेमोरी बॉक्स, प्रांत मैप।',
  name='कनाडा नागरिकता टेस्ट तैयारी', sub='Discover Canada अध्ययन और मॉक', kw='नागरिकता,परीक्षा,शपथ,प्रश्न,इमिग्रेशन,गाइड,कनाडा,अभ्यास,इतिहास,सरकार,तैयारी',
  promo='अध्याय के अनुसार पढ़ें, असली परीक्षा के प्रारूप में अभ्यास करें और अपनी तैयारी बढ़ती देखें। ऑफ़लाइन चलता है।',
  body=['Discover Canada गाइड को अध्याय दर अध्याय सीखें और असली परीक्षा के प्रारूप में अभ्यास करें: 20 प्रश्न, 45 मिनट, पास होने के लिए 15 सही।','',
  '- 11 अध्यायों में 631 मौलिक प्रश्न','- टेस्ट डे मॉक, कमज़ोर विषयों का अभ्यास, मेमोरी बॉक्स','- शब्दावली और हर अध्याय के छोटे पाठ, ज़ोर से सुनने की सुविधा','- प्रांत मैप लैब, समयरेखा, शपथ अभ्यास','- ऑफ़लाइन चलता है, खाता ज़रूरी नहीं','',
  'प्रश्न अंग्रेज़ी और फ़्रेंच में हैं; मेनू और बटन हिन्दी में। अनुवाद नए हैं, सुझाव भेजें।','',
  'यह ऐप स्वतंत्र अध्ययन सहायक है। इसका कनाडा सरकार या IRCC से कोई संबंध नहीं है और यह कानूनी या इमिग्रेशन सलाह नहीं देता। आधिकारिक गाइड और परीक्षा के नियम अंतिम हैं।']),
 'ar': dict(play='ar', apple='ar-SA',
  title='اختبار المواطنة الكندية 2027', short='اختبارات تجريبية 20 سؤالًا في 45 دقيقة وصندوق ذاكرة وخريطة المقاطعات.',
  name='اختبار المواطنة الكندية', sub='دراسة Discover Canada', kw='مواطنة,كندا,قسم,اختبار,أسئلة,هجرة,دليل,تدريب,تاريخ,حكومة,تحضير',
  promo='ادرس فصلًا فصلًا، وتدرّب بصيغة الاختبار الحقيقي وشاهد جاهزيتك تنمو. يعمل دون اتصال.',
  body=['تعلّم دليل Discover Canada فصلًا فصلًا وتدرّب بصيغة الاختبار الحقيقي: 20 سؤالًا و45 دقيقة والنجاح بـ 15 إجابة صحيحة.','',
  '- 631 سؤالًا أصليًا في 11 فصلًا','- اختبارات يوم الاختبار وتدريب نقاط الضعف وصندوق الذاكرة','- مسرد ودروس قصيرة لكل فصل مع القراءة بصوت عالٍ','- خريطة المقاطعات والخط الزمني وتدريب القسم','- يعمل دون اتصال وبلا حساب','',
  'الأسئلة بالإنجليزية والفرنسية، والقوائم والأزرار بالعربية. الترجمات جديدة ونرحب بملاحظاتك.','',
  'هذا التطبيق أداة دراسة مستقلة وغير تابع لحكومة كندا أو IRCC ولا يقدّم نصيحة قانونية أو نصيحة هجرة. الدليل الرسمي وقواعد الاختبار هما المرجع النهائي.']),
 'ur': dict(play='ur',
  title='کینیڈین شہریت ٹیسٹ 2027', short='20 سوالات، 45 منٹ کے مشقی ٹیسٹ، میموری باکس، صوبہ نقشہ۔',
  body=['Discover Canada گائیڈ باب بہ باب سیکھیں اور اصل امتحان کی شکل میں مشق کریں: 20 سوالات، 45 منٹ، پاس ہونے کے لیے 15 درست۔','',
  '- 11 ابواب میں 631 اصل سوالات','- ٹیسٹ ڈے مشق، کمزور حصوں کی مشق، میموری باکس','- لغت اور ہر باب کے مختصر اسباق، بلند آواز سے سننے کی سہولت','- صوبہ نقشہ لیب، ٹائم لائن، حلف کی مشق','- آف لائن چلتی ہے، اکاؤنٹ کی ضرورت نہیں','',
  'سوالات انگریزی اور فرانسیسی میں ہیں؛ مینو اور بٹن اردو میں۔ ترجمے نئے ہیں، رائے بھیجیں۔','',
  'یہ ایپ آزاد مطالعہ معاون ہے۔ اس کا حکومتِ کینیڈا یا IRCC سے کوئی تعلق نہیں اور یہ قانونی یا امیگریشن مشورہ نہیں دیتی۔ سرکاری گائیڈ اور امتحان کے قواعد حتمی ہیں۔']),
 'pa': dict(play='pa',
  title='ਕੈਨੇਡੀਅਨ ਨਾਗਰਿਕਤਾ ਟੈਸਟ 2027', short='20 ਸਵਾਲ, 45 ਮਿੰਟ ਦੇ ਮੌਕ ਟੈਸਟ, ਮੈਮੋਰੀ ਬਾਕਸ, ਸੂਬਾ ਨਕਸ਼ਾ।',
  body=['Discover Canada ਗਾਈਡ ਅਧਿਆਇ ਦਰ ਅਧਿਆਇ ਸਿੱਖੋ ਅਤੇ ਅਸਲੀ ਇਮਤਿਹਾਨ ਦੇ ਰੂਪ ਵਿੱਚ ਅਭਿਆਸ ਕਰੋ: 20 ਸਵਾਲ, 45 ਮਿੰਟ, ਪਾਸ ਹੋਣ ਲਈ 15 ਸਹੀ।','',
  '- 11 ਅਧਿਆਇਆਂ ਵਿੱਚ 631 ਮੌਲਿਕ ਸਵਾਲ','- ਟੈਸਟ ਡੇ ਮੌਕ, ਕਮਜ਼ੋਰ ਥਾਵਾਂ ਦਾ ਅਭਿਆਸ, ਮੈਮੋਰੀ ਬਾਕਸ','- ਸ਼ਬਦਾਵਲੀ ਅਤੇ ਹਰ ਅਧਿਆਇ ਦੇ ਛੋਟੇ ਪਾਠ, ਉੱਚੀ ਸੁਣਨ ਦੀ ਸਹੂਲਤ','- ਸੂਬਾ ਨਕਸ਼ਾ ਲੈਬ, ਟਾਈਮਲਾਈਨ, ਸਹੁੰ ਦਾ ਅਭਿਆਸ','- ਆਫ਼ਲਾਈਨ ਚੱਲਦੀ ਹੈ, ਖਾਤੇ ਦੀ ਲੋੜ ਨਹੀਂ','',
  'ਸਵਾਲ ਅੰਗਰੇਜ਼ੀ ਅਤੇ ਫ਼ਰੈਂਚ ਵਿੱਚ ਹਨ; ਮੀਨੂ ਅਤੇ ਬਟਨ ਪੰਜਾਬੀ ਵਿੱਚ। ਅਨੁਵਾਦ ਨਵੇਂ ਹਨ, ਸੁਝਾਅ ਭੇਜੋ।','',
  'ਇਹ ਐਪ ਸੁਤੰਤਰ ਅਧਿਐਨ ਸਹਾਇਕ ਹੈ। ਇਸਦਾ ਕੈਨੇਡਾ ਸਰਕਾਰ ਜਾਂ IRCC ਨਾਲ ਕੋਈ ਸਬੰਧ ਨਹੀਂ ਅਤੇ ਇਹ ਕਾਨੂੰਨੀ ਜਾਂ ਇਮੀਗ੍ਰੇਸ਼ਨ ਸਲਾਹ ਨਹੀਂ ਦਿੰਦੀ। ਸਰਕਾਰੀ ਗਾਈਡ ਅਤੇ ਇਮਤਿਹਾਨ ਦੇ ਨਿਯਮ ਹੀ ਅੰਤਿਮ ਹਨ।']),
 'tl': dict(play='fil',
  title='Canadian Citizenship Test 2027', short='Mock test na 20 tanong sa 45 minuto, memory box, mapa ng probinsya.',
  body=['Pag-aralan ang gabay na Discover Canada kabanata por kabanata at magsanay sa format ng totoong pagsusulit: 20 tanong, 45 minuto, 15 tama para pumasa.','',
  '- 631 orihinal na tanong sa 11 kabanata','- Test Day mock, drill sa mahihinang bahagi, memory box','- Glossary at maikling aralin sa bawat kabanata, may pakikinig nang malakas','- Lab ng mapa ng probinsya, timeline, pagsasanay sa panunumpa','- Gumagana offline, walang account','',
  'Nasa English at French ang mga tanong; nasa Tagalog ang mga menu at button. Bago ang mga salin, magpadala ng puna.','',
  'Malayang kagamitan sa pag-aaral ang app na ito. Hindi ito kaugnay sa Pamahalaan ng Canada o IRCC at hindi nagbibigay ng legal o immigration na payo. Ang opisyal na gabay at mga patakaran ng pagsusulit ang huling batayan.']),
}
def w(p, t):
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(t.strip() + '\n', encoding='utf-8')
for code, d in L.items():
    body = '\n'.join(d['body'])
    a = M / 'android' / d['play']
    w(a / 'title.txt', d['title']); w(a / 'short_description.txt', d['short'])
    w(a / 'full_description.txt', body)
    w(a / 'changelogs' / 'default.txt', '1.0')
    if 'apple' in d:
        i = M / d['apple']
        w(i / 'name.txt', d['name']); w(i / 'subtitle.txt', d['sub'])
        w(i / 'keywords.txt', d['kw']); w(i / 'promotional_text.txt', d['promo'])
        w(i / 'description.txt', body + '\n\nTerms of Use: ' + TERMS)
        w(i / 'release_notes.txt', '1.0')
        w(i / 'support_url.txt', 'https://roidnet.com')
        w(i / 'privacy_url.txt', 'https://roidnet.com/links/app-privacy.html')
print('ok')
# images from store/<code>/ (built by tools/build_frames.py <code>)
import shutil
S = R / 'store'
APPLE = {'zh': 'zh-Hans', 'hi': 'hi', 'ar': 'ar-SA'}
for code, d in L.items():
    base = S / code
    if not (base / 'play').exists():
        continue
    img = M / 'android' / d['play'] / 'images'
    (img / 'phoneScreenshots').mkdir(parents=True, exist_ok=True)
    for i, f in enumerate(sorted((base / 'play').glob('0*.png')), 1):
        shutil.copy(f, img / 'phoneScreenshots' / f'{i}.png')
    shutil.copy(base / 'play' / 'feature_graphic.png', img / 'featureGraphic.png')
    if code in APPLE:
        sd = R / 'fastlane' / 'screenshots' / APPLE[code]
        sd.mkdir(parents=True, exist_ok=True)
        for f in sorted((base / 'apple').glob('*.png')):
            shutil.copy(f, sd / f.name)
