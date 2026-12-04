# N8 Polyglot — multilingual menu for EverDrive N8-type flash cartridges (NES / Famicom)

**English · 日本語 · 한국어 · Español · Português · Français · Deutsch · Italiano · Русский · Ελληνικά**

N8 Polyglot is a free replacement menu (`OS.BIN`) for **N8-type flash
cartridges** (EverDrive N8 family) (NES 72-pin and Famicom 60-pin). It shows the menu **and your
file names** in 10 languages: English, Japanese (kana and kanji), Korean
(Hangul), Spanish, Portuguese, French, German, Italian, Russian (Cyrillic)
and Greek.

![screen](screenshots/list.png)

- File names like `ドラゴンクエスト.nes`, `젤다의 전설.nes`, `Тетрис.nes`,
  `Château.nes` are shown as they are, no more `????`.
- Change the language on the help screen; your choice is kept after power-off.
- Recent games and favorites, sorting (A-Z, Z-A, card order), jump by
  initial letter, ROM information, battery saves to the SD card.
- Based on the open firmware **n8-open**. Not made by, and not affiliated
  with, Krikzz (the maker of the original EverDrive).

## Download

**[Download the latest N8-Polyglot zip from Releases](https://github.com/p0lyg0n/n8-polyglot/releases/latest)** —
unzip it; the folder `SD` is what goes on the card.
(日本語: [Releases](https://github.com/p0lyg0n/n8-polyglot/releases/latest) から zip をダウンロードして展開します。`SD` フォルダの中身をカードに入れます。)

Jump to your language:
[English](#english) ·
[日本語](#日本語) ·
[한국어](#한국어) ·
[Español](#español) ·
[Português](#português) ·
[Français](#français) ·
[Deutsch](#deutsch) ·
[Italiano](#italiano) ·
[Русский](#русский) ·
[Ελληνικά](#ελληνικά)

---

## English

### What you need

- An **N8-type flash cartridge** (sold online as "EverDrive N8" or
  "N8 flash cart", with an FPGA board inside).
- A **microSD / SD card** (up to 32 GB is the safest choice), formatted as **FAT32**.
- A computer with an SD card reader.

### Install (5 minutes)

1. **Back up** everything on your SD card to your computer (games, saves).
2. **Format** the card as **FAT32**.
   - Windows: right-click the card → *Format* → File system *FAT32*.
     (Cards over 32 GB: use the free tool "guiformat / FAT32 Format".)
   - Mac: *Disk Utility* → select the card → *Erase* → Format *MS-DOS (FAT)*,
     Scheme *Master Boot Record*.
3. Open the folder `SD` in this package. Copy the folder **`EDFC`** to the
   card **first**, before anything else.
4. Copy your games (`.nes`, `.fds`) to the card. Folders are fine.

> **Mapper cores:** the package contains only the cores published by
> [n8-open](https://github.com/KM198912/n8-open-menu/releases) (22 mappers:
> NROM, MMC1-5, VRC, FME-7 ...). Disk System (`.fds`) and the newest mappers
> are not in an n8-open release yet; such games show `ERROR 43` for now.
5. Put the card in the cartridge, the cartridge in the console, switch on.

> ⚠️ **Important — copy `EDFC` alone, first, on an empty card.** The
> cartridge's start-up program can only read `EDFC/OS.BIN` if the file is
> stored on the card in one piece. Windows and Mac do not guarantee that when
> files are copied onto a card that already has (or had) other files — the
> cartridge then shows a black screen or an error. On a freshly formatted,
> empty card a file copied first is always in one piece. So:
> copy **only** `EDFC`, wait until the copy has finished, and only then copy
> your games. Do not drag `EDFC` and your games onto the card together.

### Choose your language

The menu starts in English. Press **SELECT** (help screen), then **START**
until your language is shown. Press **B** to go back. Done — the choice is
remembered.

### Controls

| Button | What it does |
|---|---|
| ↑ ↓ | move the cursor |
| ← → | previous / next page |
| A | open a folder / file menu (start game, set as START game, ROM info, favorite) |
| B | back |
| START | recent games and favorites |
| SELECT + ← → | jump to the next / previous initial letter |
| SELECT + ↑ ↓ | change the sort order |
| SELECT | help (START there: language, SELECT there: supported mappers) |

### Update from an older version

The safe way (recommended):
1. Copy everything on the card to your computer (games, and the folder
   `EDFC/SAVE` with your saves, and `EDFC/FAV.BIN` with your favorites).
2. Format the card (FAT32).
3. Copy the new `EDFC` folder to the card — alone, first.
4. Copy your old `EDFC/SAVE` folder and `EDFC/FAV.BIN` back into `EDFC`,
   then your games.

Just copying the new `OS.BIN` over the old one often works too, but the
computer may store it in pieces; then the cartridge no longer starts — do
the safe way above.

### Problems

| You see | Do this |
|---|---|
| File names show `?` | `EDFC/FONT.BIN` is missing — copy it again. |
| Menu stays in English, language cannot be changed | same: `EDFC/FONT.BIN` is missing or old. |
| `ERROR 45 CORE FILE MISSING` | copy the whole `EDFC/MAPS` folder again. |
| `ERROR 43 MAPPER UNSUPPORTED` | this game's hardware type is not supported yet (see SELECT → SELECT). |
| `ERROR 46 CORE FILE SPLIT UP` | format the card and install again (`EDFC` first). |
| Black screen at power-on | install again on a freshly formatted card (`EDFC` first). |

---

## 日本語

**エバードライブN8タイプのフラッシュカートリッジ（ファミコン／NES）用の日本語・多言語メニュー**です。
メニューの文字と**ファイル名**が日本語（ひらがな・カタカナ・漢字）で表示されます。
ほかに英語・韓国語・スペイン語・ポルトガル語・フランス語・ドイツ語・
イタリア語・ロシア語・ギリシャ語に切り替えられます。

- `ドラゴンクエスト.nes` のような日本語ファイル名がそのまま読めます（`????` になりません）
- 最近遊んだゲーム・お気に入り、並び替え（A-Z / Z-A / SDの順）、頭文字ジャンプ、ROM情報、
  バッテリーセーブのSDカード保存
- オープンソースのファームウェア **n8-open** がもとになっています。
  本家EverDriveの開発元 Krikzz とは関係ありません。

### 用意するもの

- **エバードライブN8タイプのカートリッジ**（通販で「EverDrive N8」「N8 フラッシュカート」として売られているもの）
- **microSD / SDカード**（32GB以下が安心）。**FAT32** で使います
- SDカードを読めるパソコン

### 入れかた（5分）

1. SDカードの中身（ゲーム・セーブ）を**パソコンにバックアップ**します。
2. カードを **FAT32 でフォーマット**します。
   - Windows：カードを右クリック →「フォーマット」→ ファイルシステム「FAT32」
     （32GBより大きいカードは無料ツール「FAT32 Format（guiformat）」を使います）
   - Mac：「ディスクユーティリティ」→ カードを選ぶ →「消去」→
     フォーマット「MS-DOS (FAT)」、方式「マスター・ブート・レコード」
3. このパッケージの `SD` フォルダを開き、**`EDFC` フォルダを最初に**カードへコピーします。
4. ゲーム（`.nes` / `.fds`）をカードにコピーします。フォルダ分けしてもかまいません。

> **マッパーのコアについて：** パッケージには
> [n8-open](https://github.com/KM198912/n8-open-menu/releases) が公開しているコア（22種類：
> NROM、MMC1〜5、VRC、FME-7 など）だけが入っています。ディスクシステム（`.fds`）と
> 最新のマッパーは、まだ n8-open のリリースに入っていないため、今は `エラー 43` になります。
5. カードをカートリッジに入れ、本体に差して電源を入れます。

> ⚠️ **大事：空のカードに、`EDFC` だけを最初にコピーしてください。**
> カートリッジの起動プログラムは、`EDFC/OS.BIN` がカード上で「ひとかたまり」に
> 置かれていないと読めません。WindowsやMacは、ほかのファイルが入っている
> （入っていた）カードにコピーすると、ファイルをばらばらの場所に書くことがあり、
> そうなると電源を入れても真っ黒、またはエラーになります。
> フォーマットしたばかりの空のカードに最初にコピーしたファイルは、必ずひとかたまりになります。
> **`EDFC` だけをコピーし、コピーが終わってから**ゲームをコピーしてください。
> `EDFC` とゲームをいっしょにドラッグしないでください。

### 日本語にする

最初は英語で起動します。**SELECT**（ヘルプ画面）を押し、**START** を何回か押して
「日本語」にします。**B** で戻ります。設定は電源を切っても残ります。

### ボタン

| ボタン | はたらき |
|---|---|
| ↑ ↓ | カーソル移動 |
| ← → | 前／次のページ |
| A | フォルダを開く／ファイルメニュー（ゲームを始める・STARTボタンに登録・ROM情報・お気に入り） |
| B | 戻る |
| START | 最近のゲーム／お気に入り |
| SELECT + ← → | 頭文字でジャンプ |
| SELECT + ↑ ↓ | 並び順を変える |
| SELECT | ヘルプ（そこで START：言語、SELECT：対応マッパー一覧） |

### 古い版からの更新

確実な方法（おすすめ）：
1. カードの中身をすべてパソコンに保存します（ゲーム、セーブの入った `EDFC/SAVE` フォルダ、
   お気に入りの `EDFC/FAV.BIN`）。
2. カードをフォーマットします（FAT32）。
3. 新しい `EDFC` フォルダを**それだけ・最初に**カードへコピーします。
4. 保存しておいた `EDFC/SAVE` フォルダと `EDFC/FAV.BIN` を `EDFC` の中に戻し、そのあとゲームをコピーします。

新しい `OS.BIN` を上書きコピーするだけでも動くことは多いですが、パソコンがファイルを
ばらばらに書くと起動しなくなります。そのときは上の確実な方法で入れ直してください。

### こまったとき

| 症状 | 対処 |
|---|---|
| ファイル名が `?` になる | `EDFC/FONT.BIN` がありません。コピーし直してください |
| 英語のまま言語を変えられない | 同じく `EDFC/FONT.BIN` がないか古い版です |
| `エラー 45`（コアファイルがない） | `EDFC/MAPS` フォルダを丸ごとコピーし直してください |
| `エラー 43`（未対応のマッパー） | そのゲームの基板の種類はまだ対応していません（SELECT → SELECT で一覧） |
| `エラー 46` / 電源を入れても真っ黒 | フォーマットして入れ直してください（`EDFC` を最初に） |

---

## 한국어

**에버드라이브 N8 타입 플래시 카트리지(패미컴/NES)용 다국어 메뉴**입니다. 메뉴와
**파일 이름이 한글로** 표시됩니다(`젤다의 전설.nes` 등, `????`로 깨지지 않음).
일본어, 영어 등 10개 언어를 지원합니다. 원래 EverDrive 제작사 Krikzz와는 관계없습니다.

### 준비물
- 에버드라이브 N8 타입 카트리지, microSD/SD 카드(32GB 이하 권장, **FAT32**), SD 카드를 읽을 수 있는 PC

### 설치
1. SD 카드의 내용(게임, 세이브)을 PC에 **백업**합니다.
2. 카드를 **FAT32로 포맷**합니다. (Windows: 카드 오른쪽 클릭 → 포맷 → FAT32. Mac: 디스크 유틸리티 → 지우기 → MS-DOS (FAT), 마스터 부트 레코드)
3. 이 패키지의 `SD` 폴더에 있는 **`EDFC` 폴더를 가장 먼저** 카드에 복사합니다.
4. 게임 파일(`.nes`, `.fds`)을 복사합니다.
5. 카드를 카트리지에 넣고 전원을 켭니다.

> `EDFC/OS.BIN`은 카드에 한 덩어리로 저장되어 있어야 읽을 수 있습니다. 빈 카드에 가장 먼저 복사하면 항상 그렇게 됩니다.

### 한국어로 바꾸기
처음에는 영어로 시작합니다. **SELECT**(도움말)를 누르고 **START**를 눌러 「한국어」를 고른 뒤 **B**로 돌아갑니다. 전원을 꺼도 유지됩니다.

### 버튼
↑↓ 커서 이동 · ←→ 이전/다음 페이지 · A 폴더 열기/파일 메뉴 · B 뒤로 · START 최근/즐겨찾기 · SELECT+←→ 첫 글자로 이동 · SELECT+↑↓ 정렬 순서 변경 · SELECT 도움말

### 문제 해결
- 파일 이름이 `?`로 나옴, 언어를 바꿀 수 없음 → `EDFC/FONT.BIN`을 다시 복사하세요.
- 오류 45 → `EDFC/MAPS` 폴더를 다시 복사하세요. 오류 43 → 아직 지원하지 않는 매퍼입니다.
- 화면이 검게 나옴 / 오류 46 → 카드를 포맷하고 `EDFC`부터 다시 설치하세요.

---

## Español

> ⚠️ `EDFC` 폴더만 **먼저, 단독으로** 복사하고, 복사가 끝난 뒤 게임을 복사하세요. 업데이트할 때도 백업 → 포맷 → `EDFC` 먼저 → `EDFC/SAVE`, `EDFC/FAV.BIN`, 게임 순서로 넣는 것이 안전합니다.

**Menú multilingüe para cartuchos tipo EverDrive N8 (NES / Famicom).**
Muestra el menú y **los nombres de archivo con tildes y ñ** (`Ñandú.nes`) y en 10 idiomas.
No está hecho por Krikzz ni tiene relación con él.

**Necesitas:** un cartucho tipo EverDrive N8, una tarjeta microSD/SD (mejor ≤ 32 GB) en **FAT32** y un ordenador.

**Instalación**
1. Haz una **copia de seguridad** de la tarjeta (juegos y partidas).
2. **Formatea** la tarjeta en **FAT32** (Windows: clic derecho → Formatear → FAT32; Mac: Utilidad de Discos → Borrar → MS-DOS (FAT), Registro de arranque maestro).
3. Copia la carpeta **`EDFC`** (dentro de `SD`) a la tarjeta **antes que nada**.
4. Copia tus juegos (`.nes`, `.fds`).
5. Mete la tarjeta en el cartucho y enciende la consola.

> ⚠️ Copia **solo** `EDFC` primero y espera a que termine; después, los juegos. Para actualizar, lo seguro es: copia de seguridad → formatear → `EDFC` primero → devolver `EDFC/SAVE`, `EDFC/FAV.BIN` y los juegos.

**Cambiar a español:** pulsa **SELECT** (ayuda), luego **START** hasta ver «ESPAÑOL», y **B** para volver. Se guarda al apagar.

**Botones:** ↑↓ mover · ←→ página · A abrir / menú de archivo · B atrás · START recientes/favoritos · SELECT+←→ saltar por inicial · SELECT+↑↓ orden · SELECT ayuda.

**Problemas:** nombres con `?` o no se puede cambiar el idioma → vuelve a copiar `EDFC/FONT.BIN`. Error 45 → copia de nuevo `EDFC/MAPS`. Error 43 → mapper aún no compatible. Pantalla negra / error 46 → formatea e instala de nuevo (`EDFC` primero).

---

## Português

**Menu multilíngue para cartuchos tipo EverDrive N8 (NES / Famicom).**
Mostra o menu e **os nomes de arquivo com acentos** (`Ação.nes`) em 10 idiomas.
Não é feito pela Krikzz nem tem ligação com ela.

**Você precisa de:** um cartucho tipo EverDrive N8, um cartão microSD/SD (de preferência ≤ 32 GB) em **FAT32** e um computador.

**Instalação**
1. Faça **backup** do cartão (jogos e saves).
2. **Formate** o cartão em **FAT32** (Windows: botão direito → Formatar → FAT32; Mac: Utilitário de Disco → Apagar → MS-DOS (FAT), Registro Mestre de Inicialização).
3. Copie a pasta **`EDFC`** (dentro de `SD`) para o cartão **primeiro**.
4. Copie seus jogos (`.nes`, `.fds`).
5. Coloque o cartão no cartucho e ligue o console.

> ⚠️ Copie **só** a pasta `EDFC` primeiro e espere terminar; depois, os jogos. Para atualizar, o seguro é: backup → formatar → `EDFC` primeiro → devolver `EDFC/SAVE`, `EDFC/FAV.BIN` e os jogos.

**Mudar para português:** aperte **SELECT** (ajuda), depois **START** até aparecer «PORTUGUÊS», e **B** para voltar. A escolha fica salva.

**Botões:** ↑↓ mover · ←→ página · A abrir / menu do arquivo · B voltar · START recentes/favoritos · SELECT+←→ pular pela inicial · SELECT+↑↓ ordem · SELECT ajuda.

**Problemas:** nomes com `?` ou idioma não muda → copie de novo `EDFC/FONT.BIN`. Erro 45 → copie de novo `EDFC/MAPS`. Erro 43 → mapper ainda não suportado. Tela preta / erro 46 → formate e instale de novo (`EDFC` primeiro).

---

## Français

**Menu multilingue pour cartouches de type EverDrive N8 (NES / Famicom).**
Affiche le menu et **les noms de fichiers accentués** (`Château.nes`) en 10 langues.
Ni fait par Krikzz, ni affilié à Krikzz.

**Il faut :** une cartouche de type EverDrive N8, une carte microSD/SD (idéalement ≤ 32 Go) en **FAT32** et un ordinateur.

**Installation**
1. **Sauvegardez** le contenu de la carte (jeux, sauvegardes).
2. **Formatez** la carte en **FAT32** (Windows : clic droit → Formater → FAT32 ; Mac : Utilitaire de disque → Effacer → MS-DOS (FAT), Enregistrement de démarrage principal).
3. Copiez le dossier **`EDFC`** (dans `SD`) sur la carte **en premier**.
4. Copiez vos jeux (`.nes`, `.fds`).
5. Mettez la carte dans la cartouche et allumez la console.

> ⚠️ Copiez **seulement** `EDFC` d’abord et attendez la fin de la copie, puis les jeux. Pour une mise à jour, le plus sûr : sauvegarde → formatage → `EDFC` d’abord → remettre `EDFC/SAVE`, `EDFC/FAV.BIN` et les jeux.

**Passer en français :** appuyez sur **SELECT** (aide), puis **START** jusqu’à « FRANÇAIS », et **B** pour revenir. Le choix est conservé.

**Boutons :** ↑↓ déplacer · ←→ page · A ouvrir / menu fichier · B retour · START récents/favoris · SELECT+←→ aller à l’initiale · SELECT+↑↓ ordre de tri · SELECT aide.

**Problèmes :** noms avec `?` ou langue impossible à changer → recopiez `EDFC/FONT.BIN`. Erreur 45 → recopiez `EDFC/MAPS`. Erreur 43 → mapper pas encore pris en charge. Écran noir / erreur 46 → formatez et réinstallez (`EDFC` en premier).

---

## Deutsch

**Mehrsprachiges Menü für Module vom Typ EverDrive N8 (NES / Famicom).**
Zeigt das Menü und **Dateinamen mit Umlauten** (`Straße Über.nes`) in 10 Sprachen.
Nicht von Krikzz und nicht mit Krikzz verbunden.

**Du brauchst:** ein Modul vom Typ EverDrive N8, eine microSD/SD-Karte (am besten ≤ 32 GB) mit **FAT32** und einen Computer.

**Installation**
1. **Sichere** den Inhalt der Karte (Spiele, Spielstände).
2. **Formatiere** die Karte mit **FAT32** (Windows: Rechtsklick → Formatieren → FAT32; Mac: Festplattendienstprogramm → Löschen → MS-DOS (FAT), Master Boot Record).
3. Kopiere den Ordner **`EDFC`** (in `SD`) **als Erstes** auf die Karte.
4. Kopiere deine Spiele (`.nes`, `.fds`).
5. Karte ins Modul, Modul in die Konsole, einschalten.

> ⚠️ Kopiere **nur** `EDFC` zuerst und warte, bis das Kopieren fertig ist; erst dann die Spiele. Für ein Update am sichersten: sichern → formatieren → `EDFC` zuerst → `EDFC/SAVE`, `EDFC/FAV.BIN` und die Spiele zurückkopieren.

**Auf Deutsch umstellen:** **SELECT** (Hilfe), dann **START**, bis „DEUTSCH“ erscheint, mit **B** zurück. Die Wahl bleibt gespeichert.

**Tasten:** ↑↓ bewegen · ←→ Seite · A öffnen / Dateimenü · B zurück · START Zuletzt/Favoriten · SELECT+←→ zum Anfangsbuchstaben · SELECT+↑↓ Sortierung · SELECT Hilfe.

**Probleme:** Namen mit `?` oder Sprache lässt sich nicht ändern → `EDFC/FONT.BIN` neu kopieren. Fehler 45 → `EDFC/MAPS` neu kopieren. Fehler 43 → Mapper noch nicht unterstützt. Schwarzer Bildschirm / Fehler 46 → formatieren und neu installieren (`EDFC` zuerst).

---

## Italiano

**Menu multilingue per cartucce tipo EverDrive N8 (NES / Famicom).**
Mostra il menu e **i nomi dei file con accenti** (`Città.nes`) in 10 lingue.
Non è fatto da Krikzz né è affiliato a Krikzz.

**Serve:** una cartuccia tipo EverDrive N8, una scheda microSD/SD (meglio ≤ 32 GB) in **FAT32** e un computer.

**Installazione**
1. Fai un **backup** della scheda (giochi, salvataggi).
2. **Formatta** la scheda in **FAT32** (Windows: tasto destro → Formatta → FAT32; Mac: Utility Disco → Inizializza → MS-DOS (FAT), Master Boot Record).
3. Copia la cartella **`EDFC`** (in `SD`) sulla scheda **per prima**.
4. Copia i tuoi giochi (`.nes`, `.fds`).
5. Inserisci la scheda nella cartuccia e accendi la console.

> ⚠️ Copia **solo** `EDFC` per prima e aspetta la fine della copia, poi i giochi. Per aggiornare, la via sicura: backup → formattare → `EDFC` per prima → rimettere `EDFC/SAVE`, `EDFC/FAV.BIN` e i giochi.

**Passare all’italiano:** premi **SELECT** (aiuto), poi **START** finché appare «ITALIANO», e **B** per tornare. La scelta resta salvata.

**Tasti:** ↑↓ muovi · ←→ pagina · A apri / menu file · B indietro · START recenti/preferiti · SELECT+←→ salta per iniziale · SELECT+↑↓ ordinamento · SELECT aiuto.

**Problemi:** nomi con `?` o lingua non modificabile → ricopia `EDFC/FONT.BIN`. Errore 45 → ricopia `EDFC/MAPS`. Errore 43 → mapper non ancora supportato. Schermo nero / errore 46 → formatta e reinstalla (`EDFC` per prima).

---

## Русский

**Многоязычное меню для картриджей типа EverDrive N8 (NES / Famicom / Денди).**
Меню и **имена файлов на русском** (`Тетрис.nes`) — больше никаких `????`. 10 языков.
Не сделано Krikzz и не связано с Krikzz.

**Нужно:** картридж типа EverDrive N8, карта microSD/SD (лучше до 32 ГБ) в **FAT32** и компьютер.

**Установка**
1. Сделайте **резервную копию** карты (игры, сохранения).
2. **Отформатируйте** карту в **FAT32** (Windows: правый клик → Форматировать → FAT32; Mac: Дисковая утилита → Стереть → MS-DOS (FAT), Основная загрузочная запись).
3. Скопируйте папку **`EDFC`** (из `SD`) на карту **первой**.
4. Скопируйте игры (`.nes`, `.fds`).
5. Вставьте карту в картридж и включите приставку.

> ⚠️ Сначала скопируйте **только** папку `EDFC` и дождитесь окончания копирования, потом игры. Для обновления надёжнее всего: резервная копия → форматирование → `EDFC` первой → вернуть `EDFC/SAVE`, `EDFC/FAV.BIN` и игры.

**Включить русский:** нажмите **SELECT** (справка), затем **START**, пока не появится «РУССКИЙ», и **B** для возврата. Выбор сохраняется.

**Кнопки:** ↑↓ курсор · ←→ страница · A открыть / меню файла · B назад · START недавние/избранное · SELECT+←→ переход по букве · SELECT+↑↓ сортировка · SELECT справка.

**Проблемы:** в именах `?` или язык не меняется → снова скопируйте `EDFC/FONT.BIN`. Ошибка 45 → снова скопируйте `EDFC/MAPS`. Ошибка 43 → маппер пока не поддерживается. Чёрный экран / ошибка 46 → отформатируйте и установите заново (`EDFC` первой).

---

## Ελληνικά

**Πολύγλωσσο μενού για κασέτες τύπου EverDrive N8 (NES / Famicom).**
Δείχνει το μενού και **ονόματα αρχείων στα ελληνικά** (`Ωμέγα.nes`), σε 10 γλώσσες.
Δεν είναι προϊόν της Krikzz ούτε συνδέεται με αυτήν.

**Χρειάζεστε:** κασέτα τύπου EverDrive N8, κάρτα microSD/SD (καλύτερα ≤ 32 GB) σε **FAT32** και υπολογιστή.

**Εγκατάσταση**
1. Κρατήστε **αντίγραφο ασφαλείας** της κάρτας (παιχνίδια, αποθηκεύσεις).
2. **Διαμορφώστε** την κάρτα σε **FAT32** (Windows: δεξί κλικ → Διαμόρφωση → FAT32· Mac: Βοήθημα δίσκων → Διαγραφή → MS-DOS (FAT), Master Boot Record).
3. Αντιγράψτε τον φάκελο **`EDFC`** (μέσα στο `SD`) στην κάρτα **πρώτο**.
4. Αντιγράψτε τα παιχνίδια σας (`.nes`, `.fds`).
5. Βάλτε την κάρτα στην κασέτα και ανοίξτε την κονσόλα.

> ⚠️ Αντιγράψτε **μόνο** τον φάκελο `EDFC` πρώτα και περιμένετε να τελειώσει, μετά τα παιχνίδια. Για ενημέρωση, το ασφαλέστερο: αντίγραφο → διαμόρφωση → `EDFC` πρώτο → επαναφορά `EDFC/SAVE`, `EDFC/FAV.BIN` και παιχνιδιών.

**Ελληνικά στο μενού:** πατήστε **SELECT** (βοήθεια), μετά **START** μέχρι να εμφανιστεί «ΕΛΛΗΝΙΚΑ», και **B** για επιστροφή. Η επιλογή αποθηκεύεται.

**Κουμπιά:** ↑↓ κέρσορας · ←→ σελίδα · A άνοιγμα / μενού αρχείου · B πίσω · START πρόσφατα/αγαπημένα · SELECT+←→ άλμα στο γράμμα · SELECT+↑↓ ταξινόμηση · SELECT βοήθεια.

**Προβλήματα:** `?` στα ονόματα ή η γλώσσα δεν αλλάζει → αντιγράψτε ξανά το `EDFC/FONT.BIN`. Σφάλμα 45 → αντιγράψτε ξανά το `EDFC/MAPS`. Σφάλμα 43 → ο mapper δεν υποστηρίζεται ακόμη. Μαύρη οθόνη / σφάλμα 46 → διαμορφώστε και εγκαταστήστε ξανά (`EDFC` πρώτο).

---

## Package contents

| Path | |
|---|---|
| `SD/EDFC/OS.BIN` | the menu |
| `SD/EDFC/FONT.BIN` | fonts and the texts of the 10 languages |
| `SD/EDFC/MAPROUT.BIN`, `SD/EDFC/MAPS/*.RBF` | mapper cores, unchanged from the [n8-open release](https://github.com/KM198912/n8-open-menu/releases) (GPL v3) |
| `LICENSES.txt` | licenses |

## Credits and licenses

- Menu: based on **n8-open** by KM198912 ([n8-open-menu](https://github.com/KM198912/n8-open-menu)) —
  GNU GPL v3 or later. Source code: <https://github.com/p0lyg0n/n8-polyglot>.
- Japanese font: **美咲フォント (Misaki font)** by 門真 なむ (Little Limit) — free license (see `LICENSES.txt`).
- Korean font: **Galmuri** by Lee Minseo — SIL Open Font License 1.1.
- Not affiliated with Krikzz. "EverDrive" is a trademark of its owner,
  used here only to say which cartridges this works with.
- No games, BIOS or firmware dumps are included.

<!-- search keywords: EverDrive N8 menu, EverDrive N8 OS.BIN, N8 flash cart OS.BIN, NES Famicom flash cartridge Japanese menu, multilingual,
エバードライブ N8 EverDrive N8 日本語 メニュー ファミコン 日本語ファイル名 文字化け,
에버드라이브 N8 한글 메뉴 패미컴 한글 파일명,
EverDrive N8 menú español, EverDrive N8 menu português, menu français EverDrive N8,
EverDrive N8 Menü deutsch Umlaute, EverDrive N8 menu italiano,
EverDrive N8 меню на русском Денди Famicom, EverDrive N8 ελληνικό μενού -->
