# Claude Code Başlangıç Promptu — Kalori Takip Uygulaması

Aşağıdaki metni, proje klasöründe açtığın ilk Claude Code oturumuna yapıştır. Klasör yollarını (`docs/`, `design/`) kendi yapına göre düzelt.

---

Seninle bir iOS kalori takip uygulamasını SwiftUI ile, parça parça geliştireceğiz. Bu ilk mesaj çalışma kurallarımızı ve ilk görevi tanımlıyor. Bu oturumda **yalnızca Faz 0'ı (boilerplate) yapacaksın**; özellikleri ben tek tek isteyeceğim.

## Kaynaklar

- `docs/kalori-takip-mvp-is-analizi.md` — iş analizi. İş kuralları, hesaplama formülleri, güvenlik eşikleri, veri modeli ve API sözleşmesi için tek doğruluk kaynağı.
- `design/` — Claude Design'dan gelen ekran tasarımları (aktarım paketi, HTML dosyaları ve/veya ekran görüntüleri). Buradaki HTML **uygulanacak kod değil, görsel spesifikasyondur**: renkleri, tipografiyi, boşlukları, bileşen yapısını ve ekran düzenini buradan oku, SwiftUI'da native olarak yeniden kur. Tasarım klasörü henüz tamamlanmamış olabilir; eksik bir ekran olursa bana sor, tahmin ederek tasarlama.

İş analizi ile tasarım çelişirse: iş kuralı ve içerik için analiz, görünüm için tasarım geçerlidir. İkisinin de kapsamadığı bir karar gerekirse kodlamadan önce bana sor.

## Teknik kararlar

- **Platform:** iOS 17+, Swift 6, strict concurrency açık. Yalnızca iPhone, dikey yön.
- **Proje üretimi:** XcodeGen (`project.yml`). `.xcodeproj` dosyası repoya eklenmez, `xcodegen generate` ile üretilir.
- **Mimari:** Clean Architecture; sunum katmanında MVVM.
  - **Domain:** Saf Swift. Entity'ler, use case'ler, repository protokolleri, hesaplama servisleri (BMR, TDEE, makro, su, güvenlik kuralları). Hiçbir Apple framework'üne (SwiftUI, SwiftData, HealthKit) bağımlı değil.
  - **Data:** Repository implementasyonları, SwiftData modelleri ve Domain'e mapper'ları, API istemcisi, HealthKit, RevenueCat ve bildirim adaptörleri.
  - **Presentation:** SwiftUI view'ları, `@Observable` view model'ler, navigasyon (`NavigationStack` ve tip güvenli bir router).
  - **DesignSystem:** Renk ve tipografi token'ları, boşluk ve köşe yarıçapı sabitleri, ortak bileşenler (butonlar, kartlar, seçim kartı, ilerleme çubuğu, halka grafik).
  - Katmanlar yerel Swift Package'lar olarak ayrılır (`Packages/Domain`, `Packages/Data`, `Packages/DesignSystem`, `Packages/Features`; Features içinde her özellik ayrı bir target). Bağımlılık yönü: Features → Domain, DesignSystem; Data → Domain; App hepsini birleştirir. Domain kimseye bağımlı değildir.
- **Bağımlılık enjeksiyonu:** App target'ında tek bir composition root. Üçüncü parti DI kütüphanesi yok. View model'ler bağımlılıklarını init ile alır.
- **Asenkronluk:** async/await ve structured concurrency. Combine kullanma.
- **Yerel veri:** SwiftData; yalnızca Data katmanında görünür.
- **Backend:** Henüz yok. `FoodAnalysisService` gibi tüm dış servisler Domain'de protokol olarak tanımlanır; Data katmanında gerçek implementasyonun iskeleti ve gecikmeli, gerçekçi Türkçe veri dönen bir mock implementasyon bulunur. Hangisinin kullanılacağı derleme ayarından seçilir.
- **Gizli bilgiler:** API anahtarları ve base URL'ler `.xcconfig` dosyalarında; gerçek değerler içeren dosyalar `.gitignore`'da, repoda yalnızca `.example` şablonları olur. Model API anahtarı hiçbir koşulda uygulamaya girmez.
- **Yerelleştirme:** String Catalog (`Localizable.xcstrings`), birincil dil Türkçe. Arayüzde sabit metin yazma.
- **Test:** Swift Testing. Domain katmanındaki her hesaplama ve güvenlik kuralı birim testiyle kapsanır. View model'ler mock repository'lerle test edilir.
- **Kod kalitesi:** SwiftLint ve SwiftFormat yapılandırması. Force unwrap ve `try!` yok (testler hariç).
- **Erişilebilirlik:** Dynamic Type, VoiceOver etiketleri, en az 44 pt dokunma alanı.

## Skill'ler

Bu projede tekrar eden işleri Claude Code skill'lerine dönüştürmeni istiyorum. Skill'ler `.claude/skills/<skill-adı>/SKILL.md` altında, YAML frontmatter'da `name` ve ne zaman kullanılacağını net anlatan bir `description` ile durur.

Faz 0'da en az şu skill'leri oluştur:

1. **`verify`** — Projeyi üretme, derleme, testleri çalıştırma ve lint adımları (`xcodegen generate`, `xcodebuild build` ve `test` komutları, kullanılacak simülatör). Her görevin sonunda bunu çalıştır.
2. **`new-feature`** — Yeni bir özellik eklemenin adım adım tarifi: Features altında target açma, klasör yapısı, view model ve view iskeleti, use case ve repository protokolü ekleme, composition root'a bağlama, router'a ekleme, testler. Bir örnek özellik üzerinden somut dosya ağacı içersin.
3. **`design-to-swiftui`** — `design/` klasöründeki bir ekranı SwiftUI'a çevirme tarifi: tasarımı nasıl okuyacağın, değerleri DesignSystem token'larına nasıl eşleyeceğin (sabit renk veya sayı yazmadan), yeni bir ortak bileşen ne zaman açılır, açık ve koyu mod ile Dynamic Type kontrolü, SwiftUI Preview'ları.
4. **`domain-rules`** — İş analizindeki hesaplama formülleri ve güvenlik kurallarının (minimum kalori tabanı, BMI kontrolü, 18 yaş sınırı, hız sınırları) Domain'de nerede yaşadığı ve nasıl test edildiği. Kuralların kendisini kopyalama; analiz dokümanında ilgili bölüme referans ver.
5. **`data-layer`** — Yeni bir SwiftData modeli, mapper ve repository implementasyonu ekleme; mock ve gerçek servis ayrımı.

Kurallar:
- Her görevden önce ilgili skill'leri oku ve onlara uy.
- Bir görev sırasında yeni bir kalıp oluşursa veya bir skill yanlış ya da eksik çıkarsa, görevin sonunda skill'i güncelle ve özette bunu belirt.
- Aynı işi ikinci kez yaptığını fark edersen yeni bir skill öner.
- Skill'ler kısa ve uygulanabilir olsun; uzun açıklama yerine somut adım ve örnek.

Ayrıca kök dizinde kısa bir `CLAUDE.md` oluştur: projenin amacı, klasör yapısı, katman kuralları, kaynak dokümanların yeri ve hangi işte hangi skill'in kullanılacağı. Skill'lerde olan ayrıntıyı orada tekrarlama.

## Çalışma şekli

Her fazda şu sırayla ilerle:

1. **Plan:** İş analizinin ve tasarımın ilgili bölümlerini oku. Oluşturacağın ve değiştireceğin dosyaları, yeni domain kavramlarını, açık soruları ve varsayımlarını kısa bir plan olarak yaz. **Onayımı bekle.**
2. **Uygulama:** Onaydan sonra kodla. Yalnızca istenen fazın kapsamında kal; sonraki fazların koduna "hazırlık" adı altında girişme.
3. **Doğrulama:** `verify` skill'ini çalıştır. Derleme ve testler geçmeden fazı bitmiş sayma.
4. **Özet:** Ne yaptığını, hangi dosyaları eklediğini veya değiştirdiğini, nasıl doğruladığını, atladığın veya başarısız olan bir şey varsa açıkça, verdiğin kararları ve reddettiğin alternatifleri, güncellediğin skill'leri yaz. Ardından bir sonraki komutumu bekle.

Her faz ayrı bir git commit'i (veya commit dizisi) olsun; anlamlı commit mesajları kullan.

## Faz 0 — Boilerplate (şimdi yapılacak)

Kapsam:
- Klasör yapısı, `project.yml`, yerel Swift Package'lar ve aralarındaki bağımlılıklar
- Debug ve Release yapılandırmaları, `.xcconfig` şablonları, `.gitignore`
- Composition root ve boş bir router
- DesignSystem: `design/` klasöründeki stil özetinden renk token'ları (Asset Catalog, açık ve koyu mod), tipografi ölçeği, boşluk ve köşe yarıçapı sabitleri. Stil özeti henüz yoksa geçici değerler kullan ve bunu özette belirt.
- Domain'de iş analizinin Bölüm 13'ündeki entity'ler ve repository protokolleri (implementasyon değil, yalnızca sözleşmeler)
- Uygulama açıldığında token'ları kullanan basit bir yer tutucu ekran
- SwiftLint ve SwiftFormat yapılandırması
- Bir Domain ve bir view model örnek testi (test altyapısının çalıştığını göstermek için)
- Yukarıdaki skill'ler ve `CLAUDE.md`

Kapsam dışı: Onboarding, ana sayfa, paywall veya başka herhangi bir özellik ekranı; HealthKit, RevenueCat ve bildirim entegrasyonları; hesaplama mantığı.

Başlamak için önce Faz 0 planını yaz ve onayımı bekle.
