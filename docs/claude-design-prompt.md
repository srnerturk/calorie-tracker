# Claude Design Promptu — Kalori Takip Uygulaması

Aşağıdaki metni olduğu gibi Claude Design'a yapıştırabilirsin. Köşeli parantezli yerleri istersen doldur.

---

Bir iOS kalori takip uygulaması için yüksek kaliteli mobil ekran tasarımları istiyorum. Uygulama SwiftUI ile geliştirilecek, bu yüzden tasarım Apple'ın Human Interface Guidelines'ına yakın, native hissettiren ama kendine özgü bir kimliği olan bir tasarım olmalı.

## Ürün

Uygulamanın adı şimdilik **[Uygulama Adı]**. Kullanıcı, soru-cevap şeklinde ilerleyen bir onboarding'den sonra kişisel günlük kalori, makro ve su hedefi alıyor. Yemeklerinin fotoğrafını çekiyor, yapay zekâ yemeği ve besin değerlerini tahmin ediyor, kullanıcı onaylayıp kaydediyor. Gün içinde su içtikçe tek dokunuşla ekliyor. Uygulama onboarding sonunda deneme süreli bir abonelik paywall'u gösteriyor. Hedef kitle Türkiye'de 18 yaş üstü, kilo vermek, korumak veya almak isteyen kullanıcılar. Tüm arayüz metinleri Türkçe.

## Görsel yön

- Temiz, ferah, sıcak ve motive edici; klinik veya "diyet baskısı" hissettirmeyen bir ton.
- Bol beyaz alan, yuvarlatılmış kartlar (16–20 pt köşe yarıçapı), yumuşak gölgeler.
- Tipografi: SF Pro; büyük ve kalın rakamlar (kalori, kilo gibi değerler ekranın odak noktası).
- Renk: Tek bir canlı ana vurgu rengi, makrolar için birbirinden net ayrışan üç yardımcı renk (protein, karbonhidrat, yağ) ve su için bir mavi ton. Hedef aşımı kırmızı değil, yumuşak bir turuncu ile gösterilmeli.
- Açık ve koyu mod için ayrı varyasyonlar.
- Cihaz çerçevesi: iPhone 15 (393 × 852 pt), Dynamic Island ve home indicator alanlarına saygı gösterilmeli.
- Dokunma hedefleri en az 44 × 44 pt; metin kontrastı WCAG AA seviyesinde.

## Tasarlanacak ekranlar

### 1. Onboarding — Karşılama
Uygulama logosu ve adı, kısa değer önerisi ("Fotoğrafını çek, kalorisini bil"), bir tabak yemeğin üzerinde kalori etiketlerinin belirdiğini gösteren bir görsel, altta "Başla" ana butonu ve "Zaten hesabım var" metin bağlantısı.

### 2. Onboarding — Hedef seçimi
Üstte ilerleme çubuğu ve geri butonu. Başlık: "Hedefin ne?". Üç büyük seçim kartı: "Kilo vermek", "Kilomu korumak", "Kilo almak"; her birinde ikon ve kısa açıklama. Biri seçili halde göster. Altta "Devam" butonu.

### 3. Onboarding — Mevcut kilo
Başlık: "Şu anki kilon kaç?". Ortada büyük rakamla seçili değer (ör. 82 kg), altında yatay kaydırmalı bir cetvel seçici. Üstte kg / lb seçici.

### 4. Onboarding — Hız
Başlık: "Ne kadar hızlı ilerlemek istersin?". Haftalık kilo değerini gösteren bir slider (0.25 – 1.0 kg/hafta), seçili değer 0.5 kg. Slider'ın altında canlı güncellenen "Hedefine 14 Mayıs 2027'de ulaşabilirsin" kartı. En hızlı seçenekte küçük bir bilgilendirme notu.

### 5. Onboarding — Plan hazırlanıyor
Ortada dolan dairesel bir ilerleme göstergesi (%), altında sırayla tamamlanan adımlar: "Metabolizman hesaplanıyor", "Kalori hedefin belirleniyor", "Makro dağılımın ayarlanıyor", "Su hedefin hesaplanıyor". Tamamlananlar onay işaretli.

### 6. Onboarding — Plan sonucu
Başlık: "Planın hazır". Büyük bir kartta günlük kalori hedefi (ör. 1.850 kcal). Altında üç makro halkası: Protein 140 g, Karbonhidrat 185 g, Yağ 60 g. Su hedefi kartı: 2,75 L. Hedef kilo ve tahmini tarih (82 kg → 74 kg, 14 Mayıs 2027) gösteren küçük bir ilerleme çizgisi grafiği. Altta "Devam" butonu ve küçük puntoda "Bu plan tıbbi tavsiye değildir" notu.

### 7. Paywall
Üstte kişisel bir başlık: "Hedefine ulaşmak için her şey hazır". Dört özellik maddesi ikonlarla: Fotoğrafla anında kalori, Kişisel kalori ve makro planı, Su ve kilo takibi, Akıllı hatırlatıcılar. Deneme zaman çizelgesi (dikey, üç adım): "Bugün — Tüm özelliklere erişim", "5. gün — Hatırlatma bildirimi", "7. gün — Abonelik başlar". İki paket kartı: "Yıllık" (seçili, "En avantajlı" etiketi, aylık karşılığı fiyatı, "7 gün ücretsiz") ve "Haftalık". Fiyat yerlerine [fiyat] yaz. Büyük ana buton: "Ücretsiz denemeyi başlat". Altında küçük puntoda yenileme koşulları metni ve yan yana "Satın alımları geri yükle · Kullanım Koşulları · Gizlilik". Sağ üstte düşük vurgulu bir kapatma (X) ikonu.

### 8. Ana sayfa
- Üstte "Bugün" başlığı ve haftanın günlerini gösteren yatay tarih şeridi (bugün seçili).
- Büyük kalori halkası: ortada "1.120 kcal kaldı", altında "Hedef 1.850 · Yenen 730".
- Üç makro çubuğu yan yana: Protein 52/140 g, Karbonhidrat 80/185 g, Yağ 25/60 g.
- Su kartı: 1,25 / 2,75 L, ilerleme göstergesi, "+200 ml" ve "+500 ml" hızlı butonlar.
- Öğün listesi: "Kahvaltı · 420 kcal" (menemen, simit, çay; küçük fotoğraf küçük resimleriyle), "Öğle · 310 kcal" (mercimek çorbası, çoban salata), "Akşam" (boş, "Ekle" çağrısıyla), "Ara öğün" (boş).
- Altta tab bar: Bugün, Geçmiş, ortada belirgin ve yükseltilmiş bir kamera butonu, İlerleme, Ayarlar.

### 9. Fotoğraf analizi ve onay ekranı
- Üstte çekilmiş yemek fotoğrafı (bir tabak karnıyarık, pilav ve cacık).
- Altta açılan bir sheet: Başlık "Akşam yemeği" (öğün seçici olarak), altında kalem listesi:
  - Karnıyarık · 1 porsiyon (250 g) · 340 kcal
  - Pirinç pilavı · 1 kase (180 g) · 290 kcal — düşük güvenle işaretli ("Emin değiliz, kontrol eder misin?")
  - Cacık · 1 kase (150 g) · 75 kcal
- Her kalemde porsiyon ayarı ve silme imkânı olduğunu hissettiren bir düzen.
- "Kalem ekle" satırı.
- Altta toplam (705 kcal ve makrolar) ve büyük "Kaydet" butonu.
- Ayrıca aynı ekranın analiz sürerken hali: fotoğraf üzerinde tarama animasyonu hissi veren bir efekt ve "Tabağın analiz ediliyor…" yazısı.

## Teslim

- Her ekranı ayrı bir çerçeve olarak, ekran 1'den 9'a soldan sağa sırala.
- Ana sayfa ve paywall için koyu mod varyasyonunu da ekle.
- Kullandığın renkleri, tipografi ölçeklerini ve köşe yarıçaplarını küçük bir stil özeti olarak ayrı bir çerçevede göster; SwiftUI'a aktarırken bunları kullanacağım.
