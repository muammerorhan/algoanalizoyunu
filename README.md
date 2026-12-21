# Korsan Hazinesi Oyunu

İzmir Kâtip Çelebi Üniversitesi — *Algoritma Analizi ve Tasarımı (2026)* dersi **Üçüncü Ödev** projesi.

## Özellikler

- **200 Bölümlük Oyun Yapısı:**
  - Bölüm 1–2: 4 sandık (`1–8`), her iki bölümde sandık sayısı 2 artar; Bölüm 97–200: 100 sandık (`1–200`).
  - Her bölümde `1..2n` (sınırlar dâhil) aralığından `n` farklı tam sayı seçilip rastgele dizilir.
  - **Deterministik Bölüm Üreteci (`LevelGenerator`):** Aynı bölüm başka bir rakip modunda oynandığında hem sandık dizilimi hem de ilk hamleyi yapan taraf korunur.
- **Üç Rakip Modu (`AiOpponent`):**
  - **Kolay (Rastgele):** Sol veya sağ ucu eşit olasılıkla seçer.
  - **Orta (Açgözlü / Greedy):** İki uçtan altın değeri daha büyük olanı alır.
  - **Zor (Dinamik Programlama):** Tüm bitişik `[l, r]` sandık aralıkları için bottom-up $O(n^2)$ DP tablosu (`dp[l][r]`) oluşturur ve oyuncunun en iyi yanıtı vereceği varsayımıyla en yüksek puan farkını veren ucu seçer.
- **Dinamik Programlamayı Görünür Kılma (`WhyThisChestScreen`):**
  - Zor modda bilgisayar hamlesinden sonra aktifleşen **Neden bu sandık?** ekranında karar anındaki dizi, sol/sağ uç için beklenen puan farkları ve seçilen uç görüntülenir.
- **100 Sandık İçin Altın Mini-Haritası (`GoldMinimap`) ve Sabit Uç Kontrolleri:**
  - Uzun dizilerde tüm sandıkların değer dağılımını kuşbakışı gösterir; dokunarak/sürükleyerek istenen konuma zıplanabilir.
  - Dizi kaydırılırken **Solu al** ve **Sağı al** düğmeleri ekranda sabit kalır.

## Proje Yapısı

- `lib/models/` — `zorluk_modu.dart`, `bolum_ayari.dart`, `dp_aciklamasi.dart`, `oyun_durumu.dart`
- `lib/engine/` — `bolum_uretici.dart`, `dinamik_programlama_cozucu.dart`, `rakip_karar_verici.dart`, `oyun_kontrolcusu.dart`
- `lib/theme/` — `korsan_temasi.dart`
- `lib/ui/` — `oyun_ekrani.dart`, `neden_bu_sandik_ekrani.dart`, `altin_mini_haritasi.dart`, `bolum_secici.dart`, `sandik_karti.dart`, `sandik_cizimleri.dart`
- `test/` — 200 bölüm kuralı, determinizm, PDF kontrol örneği `[4, 8, 1, 3]`, minimax doğrulaması ve arayüz testleri

## Çalıştırma ve Test

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```
