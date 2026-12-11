# Kalori Takip Uygulaması — MVP İş Analizi

Sürüm: 0.2 · Platform: iOS · Tarih: Aralık 2026

> 0.2'deki değişiklikler: Faz 1 kararları (aktivite hızdan önce, hedef kilo yönü, BMI üst sınırı) ve Faz 2 kararları (hesap yerine anonim kimlik, izinler satın almadan sonra, yapay zekâ rızası ilk analizde, paywall davranışı, analitik portu). Değişen bölümler: §1.1, §3, §5, §10, §11, §12, §14, §15, §16, §17, §19, §20.

> Uygulama adı henüz belirlenmedi; doküman boyunca **[Uygulama]** olarak geçer.

---

## 1. Özet

[Uygulama], kullanıcının kişisel bir kalori, makro ve su hedefi almasını, yediklerini fotoğraf çekerek kaydetmesini ve gün içinde hedefe ne kadar yaklaştığını görmesini sağlayan bir iOS uygulamasıdır.

MVP'nin ana döngüsü:

1. Kullanıcı soru-cevap şeklinde ilerleyen bir onboarding'i tamamlar.
2. Kişisel planını (günlük kalori, protein, karbonhidrat, yağ ve su hedefi) görür.
3. Deneme süreli aboneliği başlatır (sert paywall); ardından bildirim ve Apple Sağlık izinlerini verir.
4. Gün içinde yemeklerinin fotoğrafını çeker; yapay zekâ içeriği ve besin değerlerini tahmin eder, kullanıcı onaylar veya düzeltir.
5. Su içtikçe tek dokunuşla kaydeder, kilosunu düzenli olarak girer.

### 1.1 Alınan ürün kararları

| Konu | Karar | Reddedilen alternatif |
|---|---|---|
| Yemek girişi | Fotoğraftan yapay zekâ tahmini, metinle giriş yedek yol | Küratörlü yemek veritabanı ve barkod |
| Gelir modeli | Onboarding sonunda deneme süreli abonelik, sert paywall | Freemium (günlük ücretsiz tarama hakkı) |
| Teknoloji | Native SwiftUI | React Native |
| Satın alma altyapısı | RevenueCat (StoreKit 2 üzerine) | Doğrudan StoreKit 2 ve kendi doğrulama servisimiz |
| Veri saklama | Cihazda (SwiftData); bulutta yalnızca hesap ve abonelik bilgisi | Tam bulut senkronizasyonu |
| Fotoğraf saklama | Tahmin sonrası sunucuda saklanmaz | Fotoğrafları kullanıcı geçmişi için saklamak |
| Kimlik | Hesap oluşturma yok; cihazda üretilen anonim kurulum kimliği (Keychain) backend ve RevenueCat kullanıcı kimliği olarak kullanılır | Zorunlu Sign in with Apple: veri yalnızca cihazda olduğundan kullanıcıya değer katmaz, App Store Kural 5.1.1(v) ile gerilir ve hesap silme yükümlülüğü getirir |
| İzinlerin zamanı | Bildirim ve Apple Sağlık izinleri satın almadan sonra, bağlamıyla istenir | Paywall'dan önce istemek: huniye adım ekler, deneme hatırlatıcısı bağlamı kaybolur |
| Yapay zekâ ve KVKK rızası | İlk fotoğraf veya metin analizinden hemen önce, bir kez | Onboarding'de toplu rıza: işlemle zamanı ayrışır, App Store Kural 5.1.2(i) ile uyumu zayıflar |
| Ürün analitiği | Araç seçilene kadar Domain'de bir port ve yalnızca loglayan bir implementasyon | Araç seçilene kadar ölçmemek: dönüşüm hunisi ilk günden görünmez |

---

## 2. Hedef kitle ve varsayımlar

- 18 yaş ve üzeri, kilo vermek, korumak veya almak isteyen kullanıcılar.
- Birincil pazar Türkiye; uygulama arayüzü Türkçe, İngilizce ikinci dil olarak sonraki sürümde.
- Yerel yemekler (ev yemekleri, sokak yemekleri, tatlılar) doğru tanınmalı; model istemi (prompt) bu doğrultuda hazırlanır.
- Kullanıcılar hızlı kayıt bekler: bir öğünün kaydı 15 saniyenin altında tamamlanabilmeli.

---

## 3. Kapsam

### 3.1 MVP kapsamında

- Onboarding (soru akışı, plan hesaplama, plan sonuç ekranı)
- Anonim kullanıcı kimliği (hesap oluşturma yok)
- Deneme süreli abonelik paywall'u ve deneme bitişi hatırlatıcısı
- Ana sayfa: kalori halkası, makro çubukları, su göstergesi, öğün listesi
- Fotoğrafla yemek ekleme ve onay ekranı
- Metinle yemek ekleme (yedek yol)
- Yemek kaydını düzenleme ve silme, son yenenlerden hızlı ekleme
- Su takibi
- Kilo takibi ve grafik
- Geçmiş (takvim ve gün detayı)
- Apple Health entegrasyonu
- Bildirimler (öğün, su, deneme bitişi hatırlatıcıları)
- Ayarlar (hedefleri düzenleme, birimler, bildirimler, hesap, abonelik)

### 3.2 Kapsam dışı (sonraki sürümler)

- Sosyal özellikler, arkadaş ekleme, paylaşım
- Tarif ve öğün planı önerileri
- Yapay zekâ koç veya sohbet
- Apple Watch uygulaması, widget'lar
- Barkod okuma
- Gelişmiş raporlar ve dışa aktarma
- Bulut senkronizasyonu ve çoklu cihaz; bununla birlikte hesap ve Sign in with Apple
- Android

---

## 4. Teknik mimari

### 4.1 iOS uygulaması

- **Minimum sürüm:** iOS 17 (SwiftData ve güncel SwiftUI API'leri için).
- **Arayüz:** SwiftUI; Swift Charts (kilo grafiği).
- **Yerel veri:** SwiftData.
- **Sağlık verisi:** HealthKit.
- **Satın alma:** RevenueCat SDK.
- **Kamera:** AVFoundation tabanlı özel kamera ekranı; galeriden seçim için PhotosPicker.
- **Bildirimler:** UserNotifications (yerel bildirimler).
- **Analitik:** Ürün analitiği aracı sonra seçilecek (bkz. Açık sorular); olay listesi Bölüm 13'te.

### 4.2 Backend

- Node.js veya .NET ile ince bir API katmanı. Görevleri:
  - Sign in with Apple doğrulaması ve kendi JWT'mizi üretmek
  - Abonelik yetkisini doğrulamak (RevenueCat webhook'ları ve REST API)
  - Görsel dil modeline istek atmak, yanıtı şemaya göre doğrulamak
  - Kullanıcı başına tarama limitlerini uygulamak
- **Model API anahtarı yalnızca backend'de bulunur, uygulama içine asla gömülmez.**
- Fotoğraflar bellekte işlenir, diske veya depolama servisine yazılmaz, loglanmaz.

### 4.3 Akış

```
iOS → (JWT + fotoğraf) → Backend → yetki ve limit kontrolü → Görsel dil modeli
                                   ← JSON tahmin ← şema doğrulaması ←
```

---

## 5. Onboarding

Her ekranda tek soru bulunur. Üstte ilerleme çubuğu, solda geri butonu yer alır. Cevap seçildiğinde "Devam" butonu aktifleşir. Kullanıcı onboarding'i yarıda bırakırsa cevapları cihazda saklanır ve kaldığı yerden devam eder. İlerleme sayacı yalnızca o kullanıcıya gösterilen soru ekranlarını sayar (hedef "korumak" ise 9, değilse 11).

### 5.1 Ekranlar

| # | Ekran | İçerik | Zorunlu | Doğrulama |
|---|---|---|---|---|
| 1 | Karşılama | Değer önerisi, örnek görsel, "Başla" | — | — |
| 2 | Hedef | Kilo vermek / Kilomu korumak / Kilo almak | Evet | — |
| 3 | Cinsiyet | Kadın / Erkek (hesaplama için gerekli olduğu kısa bir notla) | Evet | — |
| 4 | Doğum tarihi | Tarih seçici | Evet | 18 yaş altı → Bölüm 5.3 |
| 5 | Boy | Cm veya ft/in, kaydırmalı seçici | Evet | 120–230 cm |
| 6 | Mevcut kilo | Kg veya lb, kaydırmalı seçici | Evet | 35–300 kg; mevcut BMI → Bölüm 5.3 |
| 7 | Hedef kilo | Kaydırmalı seçici; altında "X kg vermek gerçekçi bir hedef" gibi geri bildirim ve hedefteki BMI | Hedef "korumak" değilse | Hedef yönünde olmalı; Bölüm 5.3 |
| 8 | Aktivite seviyesi | 5 seçenek, her biri kısa açıklamalı | Evet | — |
| 9 | Hız | Slider; tahmini hedefe ulaşma tarihi ve günlük kalori farkı canlı güncellenir | Hedef "korumak" değilse | Bölüm 6.3, 6.4 |
| 10 | Haftalık egzersiz | 0 / 1–2 / 3–4 / 5+ gün | Evet | — |
| 11 | Beslenme tercihi | Standart / Vejetaryen / Vegan / Pesketaryen | Evet | — |
| 12 | Engeller | "Seni en çok ne zorluyor?" (çoklu seçim): Tutarlılık, Atıştırma, Zaman, Motivasyon, Ne yiyeceğimi bilmemek | Hayır | — |
| 13 | Nasıl çalışır | Uygulamanın nasıl çalıştığını anlatan kısa görsel ekran | — | — |
| 14 | Plan hazırlanıyor | 3–4 saniyelik animasyon, sırayla tamamlanan adımlar ("Metabolizman hesaplanıyor" vb.) | — | — |
| 15 | Plan sonucu | Günlük kalori, makro dağılımı, su hedefi, tahmini hedef tarihi, tıbbi uyarı | — | — |
| 16 | Paywall | Bölüm 11 | Evet | — |
| 17 | Bildirim izni | Açıklama ekranı, ardından sistem izni; verilirse deneme bitişi hatırlatıcısı kurulur | Hayır | Reddedilirse akış devam eder |
| 18 | Apple Sağlık izni | Açıklama ekranı (Bölüm 15'teki veriler), ardından sistem izni | Hayır | Reddedilirse akış devam eder |

Notlar:
- Ekran 12'nin cevabı hesaba girmez; ileride kişiselleştirilmiş bildirim metinleri için saklanır.
- Ekran 11'in cevabı MVP'de hesaba girmez, yapay zekâ isteminde bağlam olarak kullanılır.
- Aktivite seviyesi hızdan önce sorulur: hız ekranı minimum kalori tabanını (Bölüm 6.4) uygulamak için TDEE'ye, TDEE de aktivite seviyesine ihtiyaç duyar.
- Profil, kilo ve ilk hedefler plan sonucu ekranında "Devam" denildiğinde kaydedilir. Uygulama sonraki açılışlarda profili olan ama aboneliği olmayan kullanıcıyı doğrudan paywall'a götürür.
- Ekran 17–18 yalnızca ilk satın almadan sonra bir kez gösterilir. Apple Sağlık verisiyle onboarding ekranlarını önceden doldurma MVP'den çıkarıldı (izin, ölçü ekranlarından sonra istendiği için uygulanamıyordu).
- Karşılama ekranında "Zaten hesabım var" bulunmaz (hesap yok). Uygulamayı yeniden kuran kullanıcı onboarding'i tekrar yapar ve aboneliğini paywall'daki "Satın alımları geri yükle" ile geri alır.

### 5.2 Aktivite seviyesi seçenekleri

| Seçenek | Açıklama | Katsayı |
|---|---|---|
| Hareketsiz | Masa başı iş, çok az yürüyüş | 1.2 |
| Az aktif | Günlük hafif yürüyüş | 1.375 |
| Orta aktif | Ayakta geçen iş veya düzenli hafif egzersiz | 1.55 |
| Çok aktif | Fiziksel iş veya neredeyse her gün antrenman | 1.725 |
| Aşırı aktif | Ağır fiziksel iş ve yoğun antrenman | 1.9 |

### 5.3 Güvenlik kuralları

| Kural | Davranış |
|---|---|
| Yaş 18'in altında | Akış durur; uygulamanın 18 yaş ve üzeri için olduğunu anlatan bilgilendirme ekranı gösterilir. Plan oluşturulmaz. |
| Hedef kilonun BMI değeri 18.5'in altında | Hedef kabul edilmez; "Bu hedef sağlıklı aralığın altında" mesajı, sağlıklı aralık (BMI 18.5–24.9, üst sınır yalnızca bilgi amaçlı) ve önerilen en düşük hedef (tam kg'a yukarı yuvarlanmış) gösterilir. |
| Mevcut BMI 18.5'in altında ve hedef "kilo vermek" | Mevcut kilo ekranından sonra gösterilir (BMI ancak o zaman bilinir). "Kilo vermek" kullanılamaz; kullanıcı "korumak" veya "almak" seçerek devam eder. |
| Hedef kilo hedefin yönünde değil | "Kilo vermek" için hedef mevcut kilonun altında, "kilo almak" için üstünde olmalı; değilse "Devam" pasif kalır ve nedeni gösterilir. |
| Hesaplanan kalori minimum tabanın altında | Bölüm 6.4'teki kural uygulanır. |

Bu eşikler ürün varsayılanlarıdır; yayın öncesinde bir diyetisyen tarafından gözden geçirilmelidir.

---

## 6. Plan hesaplama

### 6.1 Bazal metabolizma (Mifflin-St Jeor)

- Erkek: `BMR = 10 × kilo(kg) + 6.25 × boy(cm) − 5 × yaş + 5`
- Kadın: `BMR = 10 × kilo(kg) + 6.25 × boy(cm) − 5 × yaş − 161`

### 6.2 Günlük enerji ihtiyacı

`TDEE = BMR × aktivite katsayısı`

### 6.3 Hedefe göre ayarlama

Yaklaşık değer: 1 kg vücut ağırlığı ≈ 7700 kcal. Günlük fark = `haftalık hız(kg) × 1100`.

| Hedef | Hız seçenekleri (kg/hafta) | Varsayılan | Günlük hedef |
|---|---|---|---|
| Kilo vermek | 0.25 / 0.5 / 0.75 / 1.0 | 0.5 | TDEE − fark |
| Korumak | — | — | TDEE |
| Kilo almak | 0.25 / 0.5 | 0.25 | TDEE + fark |

Tahmini hedef tarihi: `bugün + |mevcut kilo − hedef kilo| / haftalık hız` hafta.

### 6.4 Minimum kalori tabanı

- Kadın: 1200 kcal, erkek: 1500 kcal.
- Hesaplanan hedef tabanın altına düşerse hedef tabana sabitlenir, hız ekranında "Bu hız için önerilen kalori çok düşük, daha yavaş bir hız seçmeni öneririz" uyarısı gösterilir ve tahmini tarih buna göre yeniden hesaplanır.

### 6.5 Makro dağılımı

| Hedef | Protein | Karbonhidrat | Yağ |
|---|---|---|---|
| Kilo vermek | %30 | %40 | %30 |
| Korumak | %25 | %50 | %25 |
| Kilo almak | %25 | %50 | %25 |

Gram karşılığı: protein ve karbonhidrat 4 kcal/g, yağ 9 kcal/g. Sonuçlar 5 grama yuvarlanır, kalori hedefi 10 kcal'e yuvarlanır.

### 6.6 Su hedefi

- `su (ml) = 33 × mevcut kilo(kg)`
- Aktivite seviyesi "Çok aktif" veya "Aşırı aktif" ise +500 ml.
- 250 ml'ye yuvarlanır, 1500–4000 ml aralığında sınırlanır.

### 6.7 Yeniden hesaplama

- Kullanıcı ayarlardan profil bilgisini veya hedefi değiştirdiğinde plan yeniden hesaplanır ve yeni değerler onay ekranında gösterilir.
- Yeni kilo girişi 2 kg veya daha fazla değişim gösterirse "Planını güncelleyelim mi?" önerisi çıkar (otomatik güncellenmez).

---

## 7. Ana sayfa

### 7.1 Bileşenler

- **Tarih şeridi:** Haftanın günleri; geçmiş günlere dokunup o günün özetine geçilir. Gelecek günler pasif.
- **Kalori halkası:** Ortada kalan kalori; altında "Hedef / Yenen" değerleri. Hedef aşılırsa halka farklı renkte tamamlanır, "X kcal fazla" yazar (yargılayıcı olmayan dil).
- **Makro çubukları:** Protein, karbonhidrat, yağ; yenen / hedef gram.
- **Su kartı:** Yenen / hedef ml, ilerleme göstergesi, "+200 ml" ve "+500 ml" hızlı ekleme butonları.
- **Öğün listesi:** Kahvaltı, Öğle, Akşam, Ara öğün. Her öğünde toplam kalori ve kayıtlar (küçük fotoğraf, ad, kalori). Boş öğünde "Ekle" çağrısı.
- **Ana ekleme butonu:** Altta ortada belirgin kamera butonu; dokunulduğunda kamera açılır. Uzun basışta veya ikincil menüde "Metinle ekle", "Su ekle", "Kilo gir" seçenekleri.

### 7.2 Öğün ataması

Yeni kayıt varsayılan olarak saate göre öğüne atanır; kullanıcı onay ekranında değiştirebilir.

| Saat aralığı | Varsayılan öğün |
|---|---|
| 04:00–10:59 | Kahvaltı |
| 11:00–15:59 | Öğle |
| 16:00–21:59 | Akşam |
| 22:00–03:59 | Ara öğün |

### 7.3 Durumlar

- **Boş gün:** Halka dolu değil, kısa bir teşvik metni ve kamera butonuna yönlendirme.
- **Analiz sürüyor:** Tahmini bekleyen kayıt, ilgili öğünde iskelet (skeleton) görünümle gösterilir; kullanıcı ana sayfada gezinmeye devam edebilir.
- **Abonelik bitmiş:** Ana sayfa okunabilir, ekleme butonu paywall'u açar.

---

## 8. Yemek ekleme

### 8.1 Fotoğrafla ekleme akışı

1. Kamera ekranı açılır: deklanşör, flaş, galeriden seç, kapat. Üstte "Tabağın tamamını kadraja al" ipucu.
2. Fotoğraf cihazda uzun kenarı 1024 px olacak şekilde küçültülür, JPEG (kalite 0.7) olarak backend'e gönderilir.
3. Analiz sırasında fotoğraf üzerinde tarama animasyonu gösterilir. Hedef süre 8 saniyenin altında; 20 saniyede zaman aşımı.
4. Onay ekranı açılır (Bölüm 8.2).
5. Kullanıcı "Kaydet" dediğinde kayıt öğüne eklenir, ana sayfaya dönülür. Fotoğraf yalnızca cihazda küçük boyutlu olarak saklanır.

### 8.2 Onay ekranı

- Üstte fotoğraf, altında tespit edilen kalemler listesi.
- Her kalem: ad, porsiyon (gram ve, varsa, ölçü birimi: "1 kase", "2 dilim"), kalori, makrolar.
- Güven skoru düşük kalemler (< 0.6) bir uyarı işaretiyle vurgulanır: "Emin değiliz, kontrol eder misin?"
- Kullanıcı:
  - Kalem adını değiştirebilir (değişiklik sonrası değerler yeniden hesaplanır, Bölüm 8.4).
  - Porsiyonu slider veya sayı girişiyle değiştirebilir; besin değerleri orantılı güncellenir.
  - Kalemi silebilir.
  - "Kalem ekle" ile metinle yeni kalem ekleyebilir.
  - Öğünü ve saati değiştirebilir.
- Altta toplam kalori ve makrolar, "Kaydet" butonu.

### 8.3 Metinle ekleme

- Serbest metin alanı: "2 yumurta, 1 dilim beyaz peynir, 5 zeytin, 1 bardak çay".
- Backend metni ayrıştırır, aynı JSON şemasını döner, aynı onay ekranı açılır.
- Fotoğrafın çekilemediği durumlar (paketli ürün, içecek, geçmiş bir öğün) için kullanılır.

### 8.4 Kalem adı değiştirildiğinde

Yeni ad ve mevcut gram değeri metinle ekleme endpoint'ine gönderilir, dönen değerler kalemin yerine geçer.

### 8.5 Son yenenler ve favoriler

- "Ekle" menüsünde son 20 kayıt listelenir; dokunulduğunda aynı değerlerle onay ekranı açılır (yapay zekâ çağrısı yapılmaz, tarama hakkından düşmez).
- Bir kayıt favorilere eklenebilir.

### 8.6 Hata durumları

| Durum | Davranış |
|---|---|
| Fotoğrafta yemek yok | "Bu fotoğrafta yemek bulamadık" mesajı; tekrar çek veya metinle ekle seçenekleri. Tarama hakkından düşmez. |
| Ağ hatası veya zaman aşımı | Hata mesajı ve "Tekrar dene"; fotoğraf cihazda tutulur. |
| Günlük tarama limiti doldu | Limitin ertesi gün yenileneceği bilgisi; metinle ekleme ve son yenenler kullanılabilir. |
| Abonelik aktif değil | Paywall açılır. |
| Model geçersiz JSON döndürdü | Backend bir kez yeniden dener; yine başarısızsa genel hata mesajı. |

### 8.7 Tarama limitleri

| Durum | Günlük fotoğraf | Günlük metin |
|---|---|---|
| Deneme süresinde | 15 | 30 |
| Aktif abone | 30 | 60 |

Limitler backend'de uygulanır, gece yarısında (kullanıcının saat dilimine göre) sıfırlanır. Değerler ürün varsayılanıdır; maliyet verisine göre güncellenir.

---

## 9. Su, kilo ve geçmiş

### 9.1 Su takibi

- Ana sayfadan hızlı ekleme (200 ml ve 500 ml); miktarlar ayarlardan değiştirilebilir.
- Su kartına dokunulduğunda günün su kayıtları listelenir, kayıt silinebilir.
- Hedefe ulaşıldığında kısa bir kutlama animasyonu.
- Apple Health izni varsa her kayıt Health'e "Su" olarak yazılır.

### 9.2 Kilo takibi

- Kilo girişi: tarih (varsayılan bugün) ve kilo.
- Grafik: 1 ay / 3 ay / tümü; hedef kilo yatay çizgi olarak gösterilir.
- Apple Health izni varsa Health'ten kilo okunur ve uygulamadan girilen kilo Health'e yazılır. Aynı gün için iki kaynak varsa en son kayıt kullanılır.
- Haftalık kilo girişi hatırlatıcısı (Bölüm 10).

### 9.3 Geçmiş

- Takvim görünümü; her günün altında hedefe göre durum noktası (hedef içinde / aşıldı / kayıt yok).
- Güne dokunulduğunda o günün ana sayfa özeti salt okunur değil, düzenlenebilir olarak açılır (geçmiş kayıt eklenebilir, düzeltilebilir).

---

## 10. Bildirimler

| Bildirim | Varsayılan | Zaman | Not |
|---|---|---|---|
| Öğün hatırlatıcısı | Açık | 09:00, 13:00, 19:30 | O öğüne kayıt girildiyse gönderilmez |
| Su hatırlatıcısı | Açık | 10:00–20:00 arası 2 saatte bir | Su hedefine ulaşıldıysa gönderilmez |
| Kilo girişi | Açık | Pazartesi 08:00 | — |
| Deneme bitişi | Açık | Ücretlendirmeden 2 gün önceki gün, 10:00 | Kullanıcı kapatabilir, ancak paywall'da bahsedilir |

Tüm saatler ayarlardan değiştirilebilir. Bildirim metinleri yargılayıcı olmayan, teşvik edici bir dille yazılır.

Bildirim izni satın almadan hemen sonra istenir (Bölüm 5.1, ekran 17); izin verilirse deneme bitişi hatırlatıcısı o anda kurulur. Hatırlatma zamanı geçmişte kalıyorsa kurulmaz. Öğün ve su hatırlatıcıları yerel bildirimlerle günlük kurulur; o günün öğünü veya su hedefi tamamlandığında o günün bildirimi iptal edilir.

---

## 11. Paywall ve abonelik

### 11.1 Ekran içeriği

- Başlık: "Hedefine ulaşmak için her şey hazır".
- Öne çıkan özellikler (3–4 madde): fotoğrafla kalori, kişisel plan, su ve kilo takibi.
- Deneme zaman çizelgesi: Bugün tam erişim → (deneme süresi − 2). gün hatırlatma → deneme süresinin son günü ücretlendirme (7 günlük denemede 5. ve 7. gün).
- Paketler:
  - **Yıllık:** 7 gün ücretsiz deneme; "En avantajlı" etiketi, aylık karşılığı gösterilir. Varsayılan seçili.
  - **Haftalık:** Deneme yok.
- Ana buton: seçili paketin denemesi varsa "Ücretsiz denemeyi başlat", yoksa "Abone ol".
- Kullanıcı deneme hakkını daha önce kullandıysa (StoreKit/RevenueCat uygunluk kontrolü) deneme ifadeleri ve zaman çizelgesi gösterilmez, yenileme metni ilk ücretlendirmenin hemen olacağını söyler.
- Fiyatlar ve paketler RevenueCat Offerings'ten gelir; uygulamada fiyat yazılmaz, StoreKit'in yerelleştirilmiş fiyat metni kullanılır.
- Alt kısımda: fiyat ve yenileme koşulları metni, "Satın alımları geri yükle", Kullanım Koşulları ve Gizlilik Politikası bağlantıları.

### 11.2 Kurallar

- Sert paywall: Aktif deneme veya abonelik olmadan ana sayfaya geçilmez. Onboarding sonrası paywall'da kapatma veya geri butonu yoktur; gizli kapatma butonu kullanılmaz (App Review'da aldatıcı tasarım riski).
- Kullanıcı uygulamayı kapatıp açarsa yine paywall'u görür.
- Abonelik durumu okunamazsa (ör. ilk açılışta çevrim dışı) profili olan kullanıcı salt okunur moda alınır; kilitlenmez.
- Abonelik sona erdiğinde ana sayfa ve geçmiş salt okunur erişilebilir; ekleme işlemleri paywall'u açar. Kullanıcının verisi silinmez.
- Fiyatlar App Store Connect'te belirlenir (bkz. Açık sorular).

### 11.3 Teknik

- RevenueCat "premium" yetkisi (entitlement) tek bir yetki olarak tanımlanır.
- Backend, RevenueCat webhook'larıyla kullanıcının yetki durumunu kendi veritabanında tutar; her yapay zekâ isteğinde bu durumu kontrol eder.
- RevenueCat, cihazda üretilip Keychain'de saklanan anonim kurulum kimliğiyle yapılandırılır; backend de aynı kimliği kullanır (Bölüm 14.1). Keychain kaydı uygulama silinip yeniden kurulduğunda da kalır.
- Debug derlemesinde gerçek satın alma yerine gecikmeli bir mock abonelik servisi kullanılır.

### 11.4 App Store uyumu (Kural 3.1.2)

- Fiyat, dönem ve deneme sonrası ücret açıkça görünür.
- Geri yükleme butonu bulunur.
- Kullanım koşulları ve gizlilik politikası bağlantıları paywall'da ve uygulama açıklamasında bulunur.
- Aboneliğin nasıl iptal edileceği ayarlarda anlatılır ve App Store abonelik yönetimine bağlantı verilir.

---

## 12. Ayarlar

- **Profil ve hedefler:** Boy, kilo, doğum tarihi, cinsiyet, hedef, hedef kilo, hız, aktivite seviyesi. Değişiklik sonrası yeni plan onay ekranı (Bölüm 6.7).
- **Hedefleri elle düzenleme:** Kalori ve makro hedeflerini elle değiştirme; minimum taban kuralı burada da geçerli.
- **Birimler:** Metrik / imperial.
- **Su:** Hızlı ekleme miktarları, su hedefi.
- **Bildirimler:** Bölüm 10'daki her bildirim için aç/kapa ve saat.
- **Apple Health:** Bağlantı durumu, izinleri yönetmeye yönlendirme.
- **Abonelik:** Mevcut paket, yenileme tarihi, "Aboneliği yönet" (App Store), "Satın alımları geri yükle".
- **Verilerim:** "Verilerimi sil": cihazdaki tüm veri ve backend'deki anonim kullanıcı kaydı (kullanım sayaçları dahil) silinir. Abonelik App Store'da kalır; geri yükleme ile yeniden bağlanır.
- **Yasal:** Gizlilik politikası, kullanım koşulları, KVKK aydınlatma metni, "Tıbbi tavsiye değildir" uyarısı.

---

## 13. Veri modeli (cihaz, SwiftData)

```swift
UserProfile
  id, sex, birthDate, heightCm, unitSystem
  goal (lose | maintain | gain), targetWeightKg, weeklyPaceKg
  activityLevel, exerciseFrequency, dietPreference, obstacles[]
  createdAt, updatedAt

DailyTargets            // plan değiştikçe yeni kayıt; geçmiş günler eski hedefle gösterilir
  id, effectiveFrom
  calories, proteinG, carbsG, fatG, waterMl
  isManualOverride

FoodEntry
  id, date, mealType (breakfast | lunch | dinner | snack)
  source (photo | text | recent)
  thumbnailData?               // yalnızca cihazda, küçük boyut
  items: [FoodItem]
  isFavorite, createdAt, updatedAt

FoodItem
  id, name, grams, unitLabel?, unitCount?
  calories, proteinG, carbsG, fatG
  confidence?, isUserEdited

WaterEntry
  id, date, amountMl, healthKitUUID?

WeightEntry
  id, date, weightKg, source (manual | healthKit), healthKitUUID?
```

Notlar:
- Günlük toplamlar saklanmaz, kayıtlardan hesaplanır.
- `DailyTargets` sürümlenir; böylece hedef değiştiğinde geçmiş günlerin durumu bozulmaz.

---

## 14. Backend API

`/v1/auth/anonymous` dışındaki tüm istekler `Authorization: Bearer <JWT>` başlığıyla gelir.

### 14.1 `POST /v1/auth/anonymous`

İstek: cihazdaki kurulum kimliği (UUID) ve App Attest doğrulaması. Yanıt: uygulama JWT'si. İlk istekte backend kullanıcı kaydını oluşturur; aynı kimlikle gelen sonraki istekler yeni JWT alır. Kullanıcı kimliği, RevenueCat'in kullandığı kurulum kimliğinin aynısıdır. App Attest, limit ve deneme kötüye kullanımına karşıdır.

### 14.2 `POST /v1/food/analyze-photo`

İstek (multipart): `image` (JPEG), `locale` ("tr-TR"), `dietPreference`, `mealType`.

### 14.3 `POST /v1/food/analyze-text`

İstek (JSON): `text`, `locale`, opsiyonel `grams` (kalem adı değişikliği için).

### 14.4 Ortak yanıt şeması

```json
{
  "items": [
    {
      "name": "Mercimek çorbası",
      "grams": 250,
      "unitLabel": "kase",
      "unitCount": 1,
      "calories": 180,
      "proteinG": 10,
      "carbsG": 26,
      "fatG": 4,
      "confidence": 0.85
    }
  ],
  "noFoodDetected": false,
  "remainingQuota": { "photo": 12, "text": 30 }
}
```

### 14.5 Hata kodları

| Kod | Anlam |
|---|---|
| 401 | Geçersiz veya süresi dolmuş JWT |
| 402 | Aktif yetki yok (paywall açılır) |
| 422 | Görsel veya metin işlenemedi |
| 429 | Günlük limit doldu (`resetsAt` alanıyla) |
| 504 | Model zaman aşımı |

### 14.6 Model istemi gereksinimleri

- Yanıt yalnızca şemaya uygun JSON olmalı; backend şema doğrulaması yapar.
- Türk mutfağı yemekleri öncelikli olarak tanınmalı, adlar Türkçe dönmeli.
- Porsiyon, tabak ve çatal-kaşık gibi referans nesnelere göre tahmin edilmeli.
- Görünmeyen içerikler (yağ, sos, şeker) için makul varsayım yapılıp kalori buna göre hesaplanmalı.
- Yemek olmayan görsellerde `noFoodDetected: true` dönülmeli.
- Kullanıcıya ait başka hiçbir bilgi (fotoğraftaki kişiler, mekân) yanıtta yer almamalı.

Doğruluk testi için yayın öncesi en az 100 fotoğraflık, gramajı tartılarak belirlenmiş bir Türk yemekleri test seti hazırlanır.

---

## 15. Apple Health entegrasyonu

| Veri | Okuma | Yazma |
|---|---|---|
| Kilo | Evet | Evet |
| Su | Hayır | Evet |
| Diyet enerjisi, protein, karbonhidrat, yağ | Hayır | Evet (kayıt başına) |
| Boy, doğum tarihi, cinsiyet | MVP'de hayır (önceden doldurma kaldırıldı) | Hayır |
| Adımlar, aktif enerji, antrenmanlar | MVP'de hayır | — |

İzin, satın almadan sonra bir kez istenir (Bölüm 5.1, ekran 18) ve ayarlardan yönetilir. Açıklama ekranı yalnızca bu tablodaki verileri anar.

Kayıt silindiğinde veya düzenlendiğinde Health'teki karşılığı da güncellenir.

---

## 16. Gizlilik ve uyum

- **KVKK:** Sağlık verisi özel nitelikli kişisel veri sayılır. Aydınlatma metni paywall'da ve ayarlarda bağlantı olarak bulunur. Fotoğrafın veya metnin üçüncü taraf bir yapay zekâ sağlayıcısına gönderildiğine dair açık rıza, ilk analizden hemen önce bir kez alınır; rıza sürümü ve tarihi cihazda saklanır, rıza verilmeden analiz isteği gönderilmez. Bu sıra App Store Kural 5.1.2(i) ile de uyumludur. Metinler ve rızanın hukuki dayanağı yayın öncesinde hukuk tarafından onaylanmalıdır (Bölüm 20).
- **Veri minimizasyonu:** Backend'de yalnızca anonim kullanıcı kimliği, abonelik durumu ve günlük kullanım sayaçları tutulur. Apple kimliği veya e-posta toplanmaz. Yemek kayıtları, kilo ve profil verisi cihazda kalır.
- **Fotoğraflar:** Sunucuda saklanmaz ve loglanmaz. Model sağlayıcısının veri saklama ve eğitimde kullanmama koşulları sözleşme düzeyinde doğrulanır.
- **App Store gizlilik etiketleri:** Sağlık ve fitness, kullanıcı içeriği (fotoğraflar), tanımlayıcılar, satın alımlar.
- **Tıbbi uyarı:** Uygulamanın tıbbi tavsiye vermediği, sağlık sorunu olanların doktora danışması gerektiği onboarding sonucunda ve ayarlarda belirtilir.
- **Veri silme:** Hesap olmadığı için hesap silme zorunluluğu doğmaz; buna rağmen "Verilerimi sil" uygulama içinden yapılabilir (Bölüm 12).

---

## 17. Analitik olayları

| Olay | Özellikler |
|---|---|
| `onboarding_step_viewed` | `step`, `index` |
| `onboarding_step_completed` | `step`, `value` (hassas olmayan alanlar için) |
| `onboarding_completed` | `goal`, `pace` |
| `plan_result_viewed` | — |
| `paywall_viewed` | `source` (onboarding / expired / settings) |
| `paywall_purchase_tapped` | `product_id`, `has_trial` |
| `trial_started` | `product_id` |
| `subscription_started` / `subscription_cancelled` | `product_id` (RevenueCat entegrasyonundan) |
| `purchase_failed` | `product_id`, `error` (iptal hariç) |
| `purchases_restored` | `has_access` |
| `permission_prompted` | `permission` (notifications / health), `granted` |
| `food_scan_started` / `food_scan_succeeded` / `food_scan_failed` | `source`, `duration_ms`, `item_count`, `error` |
| `food_entry_saved` | `source`, `edited_item_count`, `deleted_item_count` |
| `water_added` | `amount_ml` |
| `weight_logged` | `source` |
| `quota_reached` | `type` |

Araç seçilene kadar olaylar Domain'deki `AnalyticsTracker` portundan geçer ve yalnızca cihaz loguna yazılır. Kilo, boy ve yaş gibi değerler analitiğe gönderilmez. `edited_item_count` ve `deleted_item_count`, model doğruluğunun dolaylı ölçüsü olarak izlenir.

---

## 18. Başarı metrikleri

- Onboarding tamamlama oranı (karşılamadan paywall'a)
- Paywall → deneme başlatma oranı
- Deneme → ücretli abonelik dönüşümü
- Gün 1, 7 ve 30 tutundurma (retention)
- Kullanıcı başına günlük kayıt sayısı
- Onay ekranında düzenlenen kalem oranı (düşük olması iyi)
- Kullanıcı başına aylık yapay zekâ maliyeti / aylık gelir

---

## 19. Kabul kriterleri (özet)

- Onboarding, Bölüm 5.3'teki tüm güvenlik kurallarını uygular; 18 yaş altı kullanıcı plan alamaz.
- Deneme hakkı olmayan kullanıcıya paywall'da deneme vaat edilmez.
- Bildirim izni verilen ve denemede olan kullanıcıya ücretlendirmeden önce hatırlatma gider.
- Hesaplanan kalori hedefi hiçbir durumda Bölüm 6.4'teki tabanın altına düşmez (elle düzenleme dahil).
- Aktif yetkisi olmayan bir kullanıcının backend'e attığı analiz isteği 402 döner.
- Fotoğraf sunucuda diske veya loga yazılmaz.
- Onay ekranında porsiyon değiştirildiğinde besin değerleri orantılı ve anında güncellenir.
- Uygulama çevrim dışıyken ana sayfa, geçmiş, su ve kilo girişi çalışır; yalnızca yapay zekâ analizi ağ ister.
- Apple Health ve bildirim izinleri reddedildiğinde hiçbir akış kırılmaz.
- Rıza verilmeden hiçbir fotoğraf veya metin backend'e gönderilmez.
- Paywall, App Store Kural 3.1.2'nin gerektirdiği tüm öğeleri içerir.
- "Verilerimi sil", backend'deki anonim kullanıcı kaydını ve cihazdaki tüm veriyi kaldırır.

---

## 20. Açık sorular

1. Uygulama adı ve marka kimliği.
2. Yıllık ve haftalık paket fiyatları (Türkiye ve diğer bölgeler).
3. Görsel dil modeli seçimi: Türk yemekleri test setiyle doğruluk, gecikme ve maliyet karşılaştırması yapılmalı.
4. Tarama limitlerinin nihai değerleri (maliyet verisine göre).
5. Cihaz verisinin yedeklenmesi: Bulut senkronizasyonu kapsam dışı olduğu için uygulama silinip yeniden yüklendiğinde kayıtlar kaybolur. MVP'de bu kabul edilebilir mi, yoksa iCloud (CloudKit) senkronizasyonu eklenmeli mi?
6. Ürün analitiği aracı (ör. Mixpanel, Amplitude, PostHog).
7. Güvenlik eşiklerinin bir diyetisyen tarafından onaylanması.
8. ~~İngilizce dil desteğinin zamanlaması.~~ İngilizce, desteklenmeyen cihaz dilleri için yedek dil olarak MVP'de var.
9. KVKK aydınlatma metni ve yapay zekâ açık rızası metinlerinin, yurt dışına aktarım dayanağının hukuk tarafından onayı.
10. Kullanım Koşulları, Gizlilik Politikası ve KVKK aydınlatma metni URL'leri.
11. Abonelik ayarları tasarımındaki (E5) "Sınırsız fotoğrafla kalori" ifadesi, Bölüm 8.7'deki günlük limitlerle çelişiyor; ya limit ifadesi ya da tasarım değişmeli.
12. Tasarım güncellemeleri: hesap ekranı (A12) kaldırıldı, Apple Sağlık izin ekranındaki (A10) veri listesi Bölüm 15'e göre düzeltilmeli, paywall'ın deneme hakkı olmayan kullanıcı için hâli tasarlanmalı.
