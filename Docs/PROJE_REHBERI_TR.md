# betaJam3 Proje Rehberi (yeni programcı için)

Bu belge, projeye sonradan katılan bir programcının (ve onun yapay zekâ asistanının) projeyi hızlıca anlayıp kaldığımız yerden devam etmesi için yazıldı. Proje USB ile teslim edilir; tek ihtiyacınız bu klasör, Godot 4.7 ve bu belge.

> Durum notu: M1 (hareket, nişan, atış) kodlandı. M1'in son iki bölümü (1.8 vuruş algılama, 1.9 test sokağı) Saroz'un testini bekliyor olabilir; kesin durum için `Docs/TASKS.md` ve varsa `Docs/HANDOFF_M1.md` dosyasına bakın.

## 1. Oyun nedir?

- **Tür:** Açılı (3/4) tepeden bakışlı arcade nişancı / psikolojik gerilim. PC (Steam/Epic), klavye + fare.
- **Tema:** "snowball" (kartopu). Game jam projesi, oyun süresi 4 5 dakika.
- **Özet:** Oyun, neşeli bir kış karnavalı kartopu savaşı gibi görünür. Son hedef vurulunca filtre kırılır: oyuncu aslında gerçek bir silah kullanmıştır. Sonda VUR / VURMA seçimi, siyah ekran ("THE END") ve psikiyatri odası sahnesi gelir. Odada oyuncu **doktoru** oynar ve doktorun cümlelerini seçer.
- **Tasarım belgeleri:** `Docs/GDD.md` (İngilizce, güncel), `Docs/GDD_tr.docx` (özgün Türkçe), `Docs/TASKS.md` (görev listesi, Saroz'un dosyası). Çelişki olursa sıra: TASKS.md > GDD.md > GDD_tr.docx.
- **Ekip:** Saroz (programcı, tasarım) + 2 sanatçı. Sanat ve ses henüz yok, her şey "greybox" (renkli kutular).

## 2. Önemli tasarım kararları

- Oyuncu (Leo) **16x32 piksel**, ayakları alt orta noktada. Çarpışma şekli sadece ayaklarda küçük bir kutu (12x6). Vurulma alanı (Hurtbox) ise tüm 16x32 gövde.
- Çözünürlük **1920x1080** sabit. Düşük çözünürlüklü taban yok; piksel görünümü için kamera **tamsayı zoom** ile yakınlaştırılır (varsayılan 4, fare tekerleği ile 3 ile 6 arası). Dokular için "nearest" filtre ayarı seviye kök düğümündedir (`the_level.tscn` > `texture_filter`).
- **Harita bir sokaktır (yatay kaydırma):** kamera sadece yatay hareket eder, üstte ve altta binalar vardır, oyuncu sokakta sağa doğru ilerler ama geri de dönebilir (iki yönlü). Ayrıntı: `Docs/CHANGE_street_map.md`. Tek bir uzun harita görseli kullanılacak, tilemap yok.
- Kontroller: WASD hareket, fare nişan, **sol tık kısa basış** = hızlı atış, **sol tık basılı tut** = şarjlı büyük atış (oyuncu yavaşlar), **Space** = sabit mesafeli dash, **R** = 6 gözlü mermi tepsisini doldur (hareket edilebilir, dolum sırasında atış yapılamaz), fare tekerleği = zoom. Sağ tık (ultimate) M2'de gelecek.
- Kar toplama yok. Mermi sadece 6 gözlü tepsiden gelir.
- Hedefler: 15 kaçan sivil (M2) ve daha dayanıklı "dövüşçüler" (M3). Dövüşçüler kovalar ve geri kartopu atar. Oyuncunun canı bitince oyun yeniden başlar.

## 3. Kurulum ve çalıştırma

1. Godot **4.7** (standart sürüm, GDScript; .NET gerekmez) kurun.
2. USB'deki `beta-jam-3` klasörünü diske kopyalayın (örnek: `C:\Godot\Projects\beta-jam-3`). `.godot` klasörü bir önbellektir, kopyalanmasa da olur.
3. Godot'ta **Import** ile `project.godot` dosyasını açın. İlk açılış dosyaları içe aktarır, bir iki dakika sürebilir.
4. **F5** ile çalıştırın. Ana sahne: `scenes/the_level.tscn`.
5. Önemli proje ayarı: **Physics Interpolation açık** (`physics/common/physics_interpolation`). Kapanırsa karakter hareket ederken titrer.

## 4. Kodlama kuralları (bu projede zorunlu)

Bu kurallar Saroz'un Claude hesabındaki "skill" dosyalarından geliyor. Sizin yapay zekâ asistanınızda bu skill'ler olmayabilir, bu yüzden kurallar burada açıkça yazıldı:

1. **Aşağı çağır, yukarı sinyal ver:** üst düğüm çocuklarının metodunu çağırabilir. Çocuk, üstüne veya kardeşine uzanmaz; sinyal yayar. Bağlantısız sistemler küçük bir olay yolu (Autoload) üzerinden konuşur. Autoload en fazla iki tane: `Events` (sadece sinyaller) ve `GameState`.
2. **Kompozisyon:** davranışı küçük, tek işli sahnelerle/bileşenlerle kurun (Health, Hurtbox, Aim, Thrower...). Derin kalıtım zinciri ve dev tek script yok.
3. **Veri Resource'larda:** sayılar (hız, hasar, mesafe) `Resource` sınıflarında (`class_name`, `@export`, `.tres`) durur. Script sadece davranış içerir. Çalışma zamanı durumu (örneğin kalan mermi) Resource'ta değil, düğümde durur.
4. **Her sahne kendi başına çalışır** (F6). Dışarıdan ihtiyaç duyduğunu `@export` referansı veya sinyalle alır.
5. Her yerde **statik tip** (`var hiz: float`, `func vur(miktar: int) -> void`).
6. Resmi GDScript stil rehberi: `snake_case` fonksiyon/değişken, `PascalCase` sınıf ve sahne dosyası, `UPPER_SNAKE_CASE` sabit, `_alt_cizgi` özel üye, geçmiş zamanlı sinyal adı (`health_depleted`), `_on_<dugum>_<sinyal>` işleyici.
7. Düğüm referansları `@onready` veya `@export` ile önbelleğe alınır. `_process` içinde `get_node()` yok. Mümkünse sinyal, Timer ve Tween kullanın, boştaki düğümde `set_process(false)`.
8. Bitmiş kodda gereksiz null kontrolü ve debug `print` yok. Kurulum hataları tipli `@export` ile yakalanır.
9. Yorumlar "ne yaptığını" değil "neden"i anlatır.

## 5. Klasör yapısı

```
beta-jam-3/
  project.godot
  Docs/                  tasarım ve görev belgeleri (bu dosya dahil)
  scenes/                .tscn sahneleri (the_level, Player, Snowball, Wall, TargetDummy, GameCamera, DebugGrid)
    ui/AmmoTray.tscn     mermi tepsisi arayüzü
  scripts/
    camera/game_camera.gd
    player/              player, player_aim, player_thrower, player_ammo, player_dash, dash_trail, charge_indicator
    projectiles/snowball.gd
    components/          health.gd, hurtbox.gd
    targets/target_dummy.gd
    world/wall.gd
    ui/ammo_tray.gd
    resources/           player_stats.gd, snowball_stats.gd, ammo_stats.gd
    debug/debug_grid.gd  geçici referans ızgarası
    autoloads/           (henüz boş)
  resources/stats/       PlayerStats.tres, TapSnowballStats.tres, ChargedSnowballStats.tres, AmmoStats.tres
  tools/                 tek kullanımlık kurulum scriptleri (silinebilir)
  Art/
```

## 6. Sistemler (M1'de yapılanlar)

| Sistem | Dosya | Ne yapar |
|---|---|---|
| Hareket | `player.gd` | `CharacterBody2D` (Floating modu, yukarıdan bakış). 8 yönlü WASD, ivmelenme/yavaşlama, dash sırasında hareketi devralır. |
| Nişan | `player_aim.gd` | Farenin dünya koordinatındaki konumundan yönü hesaplar (`direction`). Kamera nerede olursa olsun doğru çalışır. |
| Atış | `player_thrower.gd` | Basınca saymaya başlar. Bırakınca: kısa basış = hafif atış, uzun basış (0.25 sn) = şarjlı büyük atış. `charging_changed` ve `charge_ratio_changed` sinyallerini yayar. |
| Mermi tepsisi | `player_ammo.gd`, `ammo_tray.gd` | 6 göz, R ile 1.2 sn dolum. Atış harcarsa `ammo_changed` sinyali, reddedilirse `throw_denied` sinyali. Arayüz sadece sinyalleri dinler. |
| Kartopu | `snowball.gd` | `Area2D`. Zemin noktası üzerinde ilerler, görünen top parabol ile yukarı kaldırılır, gölgesi yerde kalır. İmleç noktasına düşer (min/max menzil). Hurtbox veya duvara çarpınca kaybolur (`_spent` ile çift vuruş yok). |
| Dash | `player_dash.gd`, `dash_trail.gd` | Sabit 80 px mesafe, duvar varsa erken durur, 0.7 sn bekleme. İz bırakan kopyalar sahneye eklenir. |
| Kamera | `game_camera.gd` | Oyuncuyu yumuşak takip, imlece doğru hafif bakış, tamsayı zoom (tekerlek), harita sınırları (`world_bounds`). |
| Can ve vurulma | `health.gd`, `hurtbox.gd` | `Hurtbox` tüm gövdeyi kaplar ve `hit_taken(damage, direction)` yayar. `Health` canı tutar. |
| Test hedefi | `target_dummy.gd` | Vurulunca yanıp söner, canı bitince düşer, 1.5 sn sonra kalkar. |
| Duvar | `wall.gd` | Boyutu Inspector'dan ayarlanan greybox duvar (`size`), "world" katmanında. |

### Ayar nerede?

Tüm sayılar `resources/stats/` altındaki `.tres` dosyalarında; Godot'ta çift tıklayıp Inspector'dan değiştirilir.

- **PlayerStats:** hız 120, ivme 1000, yavaşlama 1400, şarj yavaşlaması 0.4, dash mesafesi 80, dash hızı 520, dash bekleme 0.7.
- **TapSnowballStats:** hız 280, menzil 24 ile 200, yay yüksekliği 12, bekleme 0.25, hasar 1, maliyet 1.
- **ChargedSnowballStats:** hız 180, menzil 40 ile 240, yay 18, bekleme 0.5, boyut x2, hasar 2, maliyet 2, şarj başlangıcı 0.25 sn, şarj süresi 0.8 sn.
- **AmmoStats:** 6 mermi, 1.2 sn dolum.

### Çarpışma katmanları (project.godot'ta isimlendirildi)

| Katman | Ad | Kim kullanır |
|---|---|---|
| 1 | player | oyuncunun gövdesi |
| 2 | civilian | siviller (şimdilik test hedefleri) |
| 3 | fighter | dövüşçüler (M3) |
| 4 | player_projectile | oyuncunun kartopları |
| 5 | enemy_projectile | düşman kartopları (M3) |
| 6 | world | duvarlar, binalar |

Oyuncu kartopunun maskesi: world + civilian + fighter. Oyuncu katmanı yok, bu yüzden kendi topu ona çarpmaz.

## 7. Bilinen noktalar ve tuzaklar

- **Kartoplar `get_tree().current_scene` altına eklenir.** İleride seviyeye bir "Snowballs" kök düğümü eklenirse buraya taşınmalı (Saroz da önerdi).
- **Hurtbox tüm 16x32 gövdeyi kaplar**, çarpışma ise sadece ayaklardadır. Kartopunun zemin noktası gövde alanından geçerse vurur. Çok cömert hissettirirse Hurtbox küçültülür.
- **Kartopu duvarın tabanında durur**, üst kenarında değil. Gerçek harita (M4) gelince gözden geçirilecek.
- **Tıklama:** hafif atış artık basış anında değil, bırakma anında çıkar (şarj ile ayırt edebilmek için).
- **Dosyaları Godot dışından düzenleyince** (yapay zekâ ile) Godot "dosya değişti" diye sorar: **Reload from disk** seçin ya da **Project > Reload Current Project** yapın. "Keep Local" seçerseniz değişiklikler kaybolur.
- **Sahneleri elle kurmak yerine** tek kullanımlık `EditorScript`'ler yazıldı (`tools/` klasörü). Çalıştırma: scripti açın, **File > Run** (Ctrl+Shift+X). İşi bitmiş olanlar silinebilir.
- Godot'un gömülü "Game" sekmesi ekranın alt kısmını kırpabilir; arayüzü kenara yakın yerleştirdiyseniz oyunu ayrı pencerede çalıştırarak kontrol edin.
- `scenes/DebugGrid.tscn` geçici bir referans ızgarasıdır. Gerçek harita görseli gelince kaldırılacak.

## 8. Yol haritası (ayrıntı: `Docs/TASKS.md`)

- **M1** Hareket, nişan, atış (yapıldı, bkz. durum notu).
- **M2** Siviller (dolaşır, kaçar, düşer), "KALAN OYUNCU" sayacı, combo çubuğu, Snow Fever, ultimate (sağ tık), vuruş hissi (hit-stop, ekran sarsıntısı).
- **M3** Dövüşçüler (kovalar, geri atar), oyuncu canı ve ölüm, ekran dışı işlem kapatma. Saroz dövüşçülerin ince bir dilimini erken istiyor: siviller ve oyuncu canından hemen sonra.
- **M4** Sokak haritası: uzun harita görseli, çarpışma ve gezinme alanı, derinlik katmanları (binalar, ağaçlar), kar yığınları, limonata, yerleştirme.
- **M5** Yansıma ipucu (dükkan camları), son hedef ve VUR/VURMA seçimi, diyalog sistemi, psikiyatri odası ve doktor seçimleri.
- **M6** Sanat ve ses yerleştirme, menüler, export, jam sayfası.

Çalışma ritmi: her milestone ayrı bir oturumda, **bir bölüm yap, dur, Saroz Godot'ta test etsin, sonra devam et.** Her milestone sonunda `HANDOFF_Mx.md` yazılır.

## 9. Sanatçılar için ölçüler

- Karakter 16x32, ayak noktası alt orta.
- Küçük kartopu 6x6 (tuval 8x8), şarjlı kartopu 12x12 (tuval 14x14), gölge 8x4 ve 14x6. Boyutlar çift sayı, topun merkezi tuvalin merkezinde, arka plan saydam.
- Sokak görseli tek uzun şerit. Yükseklik 270 (zoom 4) veya 360 (zoom 3) olabilir, bu karar sanatçılarla netleşecek. Ağaç, bina, lamba gibi uzun nesneler ayrı katman olarak verilmeli. Alt kardaki kar yığını da ön plan katmanı olacak.

## 10. Yapay zekâ ile devam etmek

Yapay zekâ asistanınıza (Claude, ChatGPT vb.) projeyi verirken şu başlangıç istemini kullanabilirsiniz:

```
Godot 4.7 (GDScript) ile yapılan 2D game jam projesine katılıyorum (betaJam3, tema: snowball).
Önce Docs/PROJE_REHBERI_TR.md, Docs/CLAUDE.md, Docs/GDD.md, Docs/TASKS.md ve varsa en son
Docs/HANDOFF_M*.md dosyalarını oku. Kodlama kuralları rehberin 4. bölümünde; hepsine uy
(statik tip, aşağı çağır yukarı sinyal ver, veri Resource'larda, bileşen sahneler).
Çalışma şekli: TASKS.md'deki bölümleri sırayla, her seferinde bir bölüm yap, sonra dur ve
bana Godot'ta nasıl test edeceğimi (düğüm ve Inspector ayarları dahil) söyle.
Mevcut betikleri ve project.godot'u değiştirmeden önce bana sor. Sahne kurulumunu elle
yaptırma, tek kullanımlık bir EditorScript yaz. Sadece greybox (renkli kutular) kullan.
Dürüst ol: bir fikir işe yaramayacaksa söyle, kötü alışkanlıkları belirt.
Görevim: <buraya hangi bölüm/milestone olduğunu yaz>.
```

Dikkat: yapay zekâ doğrudan klasörünüzde dosya yazıyorsa, yazdıktan sonra Godot'ta dosyaları yeniden yükleyin (bkz. 7. bölüm).

## 11. Kısa sözlük

- **Greybox:** gerçek sanat yerine renkli kutularla yapılan ilk sürüm.
- **Hurtbox:** vurulan alan. **Health:** can bileşeni. **Bileşen:** tek işi olan küçük düğüm/sahne.
- **Resource (.tres):** sayısal verilerin durduğu dosya.
- **Sinyal:** bir düğümün "bir şey oldu" diye haber vermesi (`signal`).
