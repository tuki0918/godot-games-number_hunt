# Number Hunt

Godot Engine 4.6.2 で作成した、数字探しタイムアタックゲームです。

画面にランダム配置された `1` から `25` の番号ボタンを、小さい順にタッチまたはクリックしていき、クリアタイムを競います。スマホ縦画面を基準にしつつ、PCブラウザでも遊べるようにしています。

![Number Hunt gameplay](recordings/number-hunt-play.gif)

## 必要環境

- Godot Engine 4.6.2
- macOS / Apple Intel 環境で確認済み
- itch.io 公開時は Godot の Web / HTML5 Export Template が必要です

## 遊び方

1. Godot でこのフォルダを開きます。
2. `scenes/Main.tscn` を実行します。
3. `START` を押します。
4. 表示された数字を `1` から `25` まで順番に押します。
5. 間違った番号を押すと赤く点滅します。
6. `25` まで押すとクリアタイムが表示されます。

## 実行方法

Godot エディタから実行する場合:

1. Godot を起動します。
2. このプロジェクトフォルダを開きます。
3. `scenes/Main.tscn` を開きます。
4. 再生ボタンで実行します。

コマンドラインから実行する場合:

```bash
/Applications/Godot.app/Contents/MacOS/Godot --path . --scene res://scenes/Main.tscn
```

## 録画方法

Godot の Movie Maker 機能で録画できます。

通常のシーン表示を録画する場合:

```bash
/Applications/Godot.app/Contents/MacOS/Godot --path . --scene res://scenes/Main.tscn --write-movie recordings/number-hunt-scene.avi --fixed-fps 60 --quit-after 240
```

自動プレイ付きで録画する場合:

```bash
/Applications/Godot.app/Contents/MacOS/Godot --path . --scene res://scenes/Main.tscn --write-movie recordings/number-hunt-play.avi --fixed-fps 60 --quit-after 420 -- --recording-demo
```

`--recording-demo` は録画確認用の起動引数です。通常起動では自動プレイされません。

## GIF 変換方法

録画したAVIをREADMEなどに載せやすいGIFへ変換するには、ffmpegを使います。

まずパレットを生成します。

```bash
ffmpeg -y -i recordings/number-hunt-play.avi -vf "fps=12,scale=360:-1:flags=lanczos,palettegen" recordings/number-hunt-play-palette.png
```

次に、そのパレットを使ってGIFを書き出します。

```bash
ffmpeg -y -i recordings/number-hunt-play.avi -i recordings/number-hunt-play-palette.png -lavfi "fps=12,scale=360:-1:flags=lanczos[x];[x][1:v]paletteuse=dither=bayer:bayer_scale=3" recordings/number-hunt-play.gif
```

## 検証

静的チェック:

```bash
bash tests/static_project_check.sh
```

Godot でシーン読み込みだけ確認する場合:

```bash
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --scene res://scenes/Main.tscn --quit-after 5
```

## ファイル構成

```text
.
├── project.godot
├── scenes/
│   └── Main.tscn
├── scripts/
│   └── main.gd
├── tests/
│   └── static_project_check.sh
├── recordings/
└── docs/
    └── superpowers/
```

## 実装メモ

- UI は `Control` / `Button` ベースです。
- 番号ボタンは実行時に生成されます。
- 番号は 5x5 の論理グリッドに配置され、少しだけ位置をずらして探す感覚を出しています。
- 番号ボタンは白背景、黒文字、大きめの文字サイズにしています。
- 正解時はボタンが拡大しながら消えます。
- 不正解時はボタンが赤く点滅します。

## itch.io 公開メモ

itch.io へ公開する場合は、Godot の Web Export Preset を追加し、HTML5 用に書き出します。書き出したファイル一式を ZIP にして itch.io のゲームページへアップロードします。
