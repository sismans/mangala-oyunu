# Mangala oyunu

<h2 align="center">⬇ <a href="https://github.com/sismans/mangala-oyunu/releases/latest/download/Mangala-Pardus.zip">Pardus / Linux için indir</a></h2>
<h2 align="center">⬇ <a href="https://github.com/sismans/mangala-oyunu/releases/latest/download/Mangala-Windows.zip">Windows için indir</a></h2>
<p align="center"><b>Sürüm 1.0</b> · Kurulum gerektirmez · İnternetsiz çalışır · Ücretsiz</p>
<p align="center"><a href="https://sismans.github.io/mangala-oyunu/">Tanıtım ve indirme sayfası</a></p>

<p align="center"><img src="docs/ekran/mac.jpg" width="820" alt="Bilgisayara karşı maç, oynama ipucu açık"></p>
<p align="center">
  <img src="docs/ekran/menu.jpg" width="270" alt="Ana menü">
  <img src="docs/ekran/ders.jpg" width="270" alt="Adım adım öğretici">
  <img src="docs/ekran/osmanli.jpg" width="270" alt="Osmanlı görünümü, iki kişilik oyun">
</p>

Türk zekâ ve strateji oyunu Mangala'nın üç boyutlu, Türkçe bilgisayar sürümü. Tek başına bilgisayara karşı veya aynı cihazda iki kişi oynanır. Bilmeyenler için beş hamlelik bir öğretici vardır.

- **Üç seviye:** Çırak, Kalfa ve Usta
- **İki kişilik oyun:** aynı bilgisayarda sırayla
- **Oynama ipuçları:** hamlenin sonucunu önceden gösterir, Ayarlar'dan kapatılabilir
- **İki görünüm:** klasik tahta veya yeniçeriler, yurtlar ve kalelerle Osmanlı
- **Kurallar:** Tüm Akıl ve Zekâ Oyunları Federasyonu'nun turnuva kurallarındaki dört temel kural

## İndirme

| İşletim sisteminiz | İndirilecek dosya | Nasıl açılır |
|---|---|---|
| Pardus, Debian, Ubuntu vb. (x86-64) | [Mangala-Pardus.zip](https://github.com/sismans/mangala-oyunu/releases/latest/download/Mangala-Pardus.zip) | Arşivi çıkarın, `Mangala.sh` dosyasını çalıştırın. Metin düzenleyici açılırsa o klasörde terminale `sh Mangala.sh` yazın. |
| Windows 10/11 (x86-64) | [Mangala-Windows.zip](https://github.com/sismans/mangala-oyunu/releases/latest/download/Mangala-Windows.zip) | Arşivi çıkarın, `Mangala.bat` dosyasına çift tıklayın. Windows "tanınmayan uygulama" uyarısı verirse *Ek bilgi → Yine de çalıştır*. |

Görüntü açılmazsa aynı klasördeki `Uyumluluk.sh` veya `Uyumluluk.bat` ile başlatın.

## Kısaca kurallar

1. Kendi kuyularından birini seç. İlk taş o kuyuda kalır, diğerleri sağa doğru birer birer dağıtılır. Kuyuda tek taş varsa bir sağa taşınır. Rakibin hazinesine taş bırakılmaz.
2. Son taş kendi hazinene düşerse yeniden oynarsın.
3. Son taş rakip kuyusundaki sayıyı çift yaparsa o kuyunun tamamını alırsın.
4. Son taş kendi boş kuyuna düşerse ve karşısında taş varsa ikisini de alırsın.
5. Taşları ilk biten oyuncu rakibin kalan taşlarını da alır. Hazinesinde en çok taş olan seti kazanır.

Kaynaklar ve yorumlanan maddeler: [KURALLAR.md](docs/KURALLAR.md)

## Oynama

- Pardus / Linux x86-64 için Mangala.x86_64 dosyasını çalıştır. Arşivi açınca çalıştırma izni kaybolursa o dizinde `chmod +x Mangala.x86_64` ardından `./Mangala.x86_64` kullan.
- Windows x86-64 için Mangala.exe dosyasını aç. Uygulama imzasızdır.
- Vulkan açılmazsa aynı dizindeki Uyumluluk.sh veya Uyumluluk.bat ile başlat. Elle başlatırken `--rendering-method gl_compatibility` ekleyebilirsin. Bu seçenek de uygun OpenGL desteği gerektirir.
- Tam ekran açılır. F11 pencereyi değiştirir. Esc ana menüye döner ve o anki maçı bitirir. Taşlar hareket ederken hamlenin tamamlanmasını bekle. Menüden çıkış yapılabilir.
- Alt sıradan dolu bir kuyuya tıkla. Bilgisayara karşı oynarken sağ tuşla sürükleyerek kamerayı döndür, tekerlekle yaklaş. Eğitimde ve iki kişide yönlerin değişmemesi için kamera sabittir. Üstteki düğme ile açıları değiştir. Altın halka kaynağı, yeşil halka hedefi gösterir.
- Ayarlar ve Akademi ilerlemesi Godot kullanıcı klasöründeki ayarlar.cfg dosyasına yazılır. Devam eden maç kaydedilmez.

## Tahta görünümü

Ana menüde Klasik veya Osmanlı görünümünü seç. Osmanlı temasında her taş bir yeniçeri, her kuyu bir yurt, her hazine bir kale olur. Sağdaki kale alt sıraya, soldaki kale üst sıraya aittir. Hamle kuralları değişmez. Bir defaya mahsus Osmanlı görünümünü başlatmak için çalıştırılabilir dosya adının sonuna `-- --osmanli` eklenebilir.

## Üç mod

**Adım adım öğren** beş kısa hamleden oluşur. İlk hamleyi oyun gösterir. Sonra ışıklı yere tıkla veya Oyna düğmesine bas. Taşlar kendiliğinden dağılır. Göster düğmesi örneği yeniden oynatır. Boşluk veya Enter, Oyna ve Devam et düğmelerinin yerine geçer. Yanlış tıklama tahtayı değiştirmez. Son hamleden sonra tek setlik Çırak maçına geçebilirsin.

**Dersler** içinden kısa eğitime kaldığın yerden devam edebilir veya 17 ayrıntılı adıma ve üç bulmacaya ulaşabilirsin. İlk taşı tek tek elle yerleştirmen ya da son yeri tahmin etmen gerekmez. Değişen sayılar hamle sonunda 4 → 5 şeklinde görünür.

**İki kişi** aynı cihazda oynanır. 1. oyuncu alttan sağa, 2. oyuncu üstten sola oynar. Ekranda sıra kimdeyse onun satır etiketi renkle dolar. Ek hamlede aynı oyuncu devam eder. Bilgisayar ve oynama ipuçları devre dışıdır. Tek set, üç set ve beşli seri desteklenir.

**Bilgisayara karşı oyna** tek set, üç setlik tur ve beşli seri sunar. Çırak bazen rastgele oynar. Kalfa hemen taş getiren hamleleri ve tekrar oynama fırsatlarını sıralar. Usta için zaman bütçeli, iteratif derinleşen alfa-beta araması ayrı iş parçacığındadır. Tek sette Çırak veya Kalfa karşısında oynama ipuçları kullanılabilir. İpuçlarını Ayarlar ekranındaki **Oynama ipuçları** düğmesinden veya maç sırasında üst çubuktan kapatabilirsin; seçim kaydedilir. Usta ve çok setli maçlarda yardımlar kapanır. İpuçları açıksa maç sonunda daha fazla anlık kazanç getiren bir hamle saptanırsa aynı konumu tekrar deneyebilirsin. Bu kısa değerlendirme uzun vadede en iyi hamleyi garanti etmez.

[Kurallar ve 15 bağlantının incelemesi](docs/KURALLAR.md) · [Varlıklar, kaynak bağlantıları ve lisanslar](docs/VARLIKLAR.md)

## Godot ile açma ve sahne düzeni

1. Godot 4.8 stable standart sürümünde project.godot dosyasını içe aktar. İlk açılışta HDR ve PBR dokularının yerel işlenmesini bekle.
2. F5 ile src/Main.tscn başlar. Node3D köküne bağlı src/Main.gd sahneyi çalışırken kurar. Düzenleyicide boş kök görmek normaldir. Çalışan düğümleri Uzak sahne ağacından inceleyebilirsin.
3. src/core yalnızca oyunu ve aramayı yönetir. Küçük kuyular 0–5 ve 7–12, hazineler 6 ve 13, karşı konum 12−i. src/tutorial öğretim akışını, src/ui arayüzü, src/audio yerel oynatmayı yürütür.
4. src/visuals altında BoardBuilder3D geometrileri, ThemeManager PBR ve ortamı, CameraDirector kamera ve tıklama izdüşümünü, StoneManager3D yuvaları ve hareketi, VFXManager ışık ve parçacıkları yönetir. Kamera hedefi tahta yüzeyinde y=0. Kuyu aralığı 1,6 birimdir.
5. Forward+ ve Dengeli varsayılandır. Dengeli modda HDR, yönlü gölge, SSAO, ACES ve parlama kullanılır. Yüksek ayrıca SDFGI, SSIL, SSR, hacimsel sis, toz ve uzak odak bulanıklığını açar. Compatibility modunda gelişmiş efektler, ekran kırılması ve GPU izleri kapanır. Desteklenen temel halka ve yay efektleri kalır.

## Test ve dışa aktarım

Godot komutunu kendi çalıştırılabilir dosyanın adıyla değiştir. Aşağıdaki komutlar proje kökünden çalışır.

```sh
godot --headless --import
godot --headless -s tests/test_rules.gd
godot --headless -s tests/test_reference.gd
godot --headless -s tests/test_game.gd
godot --headless -s tests/test_input.gd
godot --rendering-method gl_compatibility -s tests/scene.gd
godot -s tests/scene.gd
```

İlk dört test kural ve taş korunumunu, motorun bağımsız ikinci bir kural uygulamasıyla eşleştiğini, dersleri, yapay zekâ maçını ve fare etkileşimlerini denetler. Görüntü testi ekran gerektirir ve user://test_*.png dosyalarını yazar. Gerçek ekran kartında iki profili, üç temayı, F11'i, zoom ve sesi dene. 3 sette başlangıçların yer değiştirdiğini, 5 sette sonraki oyuncunun seçildiğini kontrol et.

Sürümle eşleşen 4.8.stable dışa aktarma şablonları yalnızca yeni derleme için gerekir. build/Pardus ve build/Windows klasörlerini oluştur. Godot Dışa Aktar menüsünde Linux ve Windows Desktop hazırdır. Komut satırında aşağıdaki iki komut kullanılabilir.

```sh
godot --headless --export-release Linux
godot --headless --export-release "Windows Desktop"
```

Her iki hedef x86-64 ve gömülü PCK kullanır. Dağıtımda lisans bildirimlerini ve uyumluluk başlatıcılarını birlikte taşı. Son kontrolü hedef işletim sisteminde ağ kapalıyken yap. Önbelleksiz ilk çalıştırmada shader hazırlığı zaman alabilir.

İki hedefi ve zip paketlerini tek seferde üretmek için `GODOT=/yol/godot sh paket/paketle.sh` kullan. `v` ile başlayan bir etiket gönderildiğinde GitHub Actions aynı paketleri üretip sürüm sayfasına ekler.

## Lisans

Kaynak kod [MIT](LICENSE) lisanslıdır. Yazı tipi, kaplama, ses ve müzikle ilgili bilgiler [VARLIKLAR.md](docs/VARLIKLAR.md) dosyasındadır.

## Geliştirici

**Süleyman Şişman**
