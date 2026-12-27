# Varlıklar ve yeniden üretim

Oyun çalışırken indirme yapmaz. Aşağıdaki dosyalar kaynak paketindedir. Dışa aktarımlarda Godot bunları uygulamaya gömer.

## Ortam ve kaplamalar

[Poly Haven CC0](https://polyhaven.com/license) kaynakları. Sayfa görselleri kullanılmadı. [Brown Photostudio 02](https://polyhaven.com/a/brown_photostudio_02) ve [Wood Table 001](https://polyhaven.com/a/wood_table_001) için doğrudan dosyalar aşağıda.

| Proje yolu | Dosya |
|---|---|
| assets/studio.hdr | [4096 × 2048 Radiance HDR](https://dl.polyhaven.org/file/ph-assets/HDRIs/hdr/4k/brown_photostudio_02_4k.hdr) |
| assets/wood_diff.jpg | [2048 × 2048 · Albedo](https://dl.polyhaven.org/file/ph-assets/Textures/jpg/2k/wood_table_001/wood_table_001_diff_2k.jpg) |
| assets/wood_nor_gl.jpg | [2048 × 2048 · OpenGL normal](https://dl.polyhaven.org/file/ph-assets/Textures/jpg/2k/wood_table_001/wood_table_001_nor_gl_2k.jpg) |
| assets/wood_rough.jpg | [2048 × 2048 · Pürüzlülük](https://dl.polyhaven.org/file/ph-assets/Textures/jpg/2k/wood_table_001/wood_table_001_rough_2k.jpg) |
| assets/wood_ao.jpg | [2048 × 2048 · Ortam gölgelemesi](https://dl.polyhaven.org/file/ph-assets/Textures/jpg/2k/wood_table_001/wood_table_001_ao_2k.jpg) |

Gerçek ahşap taraması renk ve vernik katmanlarıyla koyulaştırılır. Ayrı bir ceviz ağacı türü doğrulaması yapılmadı. ThemeManager.gd ortam kaynağı yoksa ProceduralSkyMaterial üretir. wood.gdshader albedo yoksa FastNoiseLite ile damar, diğer kanallar eksikse varsayılan normal, pürüz ve gölge kullanır. Vernik ve aşınma kuyu profilinden, köşe renginden ve gürültüden hesaplanır. detail.gdshader taş damarlarını, metal çiziklerini ve dokumayı üretir. 3B modeller koddan üretilir.

## Sesler

Taşlar için altı çarpışma, toplama, dökülme, zil ve ortam sesi matematiksel olarak üretildi. Bu projede üretilen müzik dışı WAV efektleri [CC0](https://creativecommons.org/publicdomain/zero/1.0/) olarak sunulur. Üçüncü taraf ses kaydı kullanılmadı.

Müzik, kullanıcının ilettiği metnin 07, 78, 03 ve 02 numaralı satırlarındaki kısa nota parçalarının sentezidir. Başlıklar da kullanıcının metninden alındı. Sırasıyla Serenler Zeybeği, Safranbolu Yolları, Karahisar Kalesi ve Kâhta Çayı çalar. Eksik bölümler tamamlanmadı. Nota süreleri, tını, yaklaşık koma aralıkları ve dinamikler uygulama tercihidir. Bunlar otantik kayıt veya doğrulanmış tam eser değildir. Paylaşılan dizilerin anonimlik ve dağıtım hakları bağımsız doğrulanmadı. Kodun MIT lisansı müzik üzerinde yeni bir hak vermez.

WAV dosyalarını yeniden üretmek gerekirse Python 3 ve NumPy bulunan bir geliştirme bilgisayarında proje kökünde `python3 tools/ses.py` çalıştırılır. Çıktı assets/ses dizinidir. Godot yeniden içe aktarır. Oyunun kendisi bu araçları gerektirmez.

## Yazı tipleri ve motor

[Gentium Book Basic](https://software.sil.org/gentium/) ve [Lato](https://www.latofonts.com/) Türkçe desteği için yerel dağıtımdan alındı. İkisi de SIL OFL 1.1 lisanslıdır. Lisanslar assets/Gentium.txt ve assets/Lato.txt içinde. [Godot Engine](https://godotengine.org/license/) ve bileşenleri için bildirimler assets/Godot.txt içinde. Bu dosyayı üretmek için `godot --headless -s tools/lisans.gd` kullanılabilir. Projenin özgün kaynak kodu MIT lisanslıdır.
