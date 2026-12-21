# keymap

YIVU Corne v4.1 MX 用の QMK キーマップ。`LAYOUT_split_3x6_3_ex2`（左右分割 3x6+3+2、ロータリーエンコーダ 4 基）を使用。

| ファイル      | 配列        | 備考                                                   |
| ------------- | ----------- | ------------------------------------------------------ |
| `keymap_jis.c` | JIS         | 日本語入力向け。`KC_LANGUAGE_1/2/5` で IME 操作        |
| `keymap_us.c` | US ANSI     | 英語配列。レイヤーごとにコメントで区切りを明示          |

## レイヤー構成

どちらも同じ 4 レイヤー構成。

| Layer | 用途                        | 入り方                                  |
| ----- | --------------------------- | --------------------------------------- |
| 0     | ベース                      | —                                       |
| 1     | 数字・記号                  | `LT(1, KC_ESC)`                          |
| 2     | ファンクション・記号        | `LT(2, KC_LGUI)`                         |
| 3     | マウス・メディア・システム  | Layer 1 / 2 上で `MO(3)`                 |

- Layer 0 はホールドタップ多用（`LCTL_T`, `LSFT_T`, `MT(MOD_LCTL | MOD_LSFT, KC_D)` など）。
- Layer 3 にマウスカーソル・ホイール・クリック、音量・輝度・RGB 調整を集約。

## エンコーダ

`ENCODER_MAP_ENABLE` 定義時に有効。4 基とも全レイヤーで同じ割り当て。

| エンコーダ | CCW        | CW         |
| ---------- | ---------- | ---------- |
| 1          | `KC_VOLD`  | `KC_VOLU`  |
| 2          | `KC_MPRV`  | `KC_MNXT`  |
| 3          | `RM_VALD`  | `RM_VALU`  |
| 4          | `KC_RGHT`  | `KC_LEFT`  |

## RGB

`keyboard_post_init_user()` で起動時に RGB Matrix を有効化し、単色ホワイトに固定（EEPROM は書き換えない）。

## セットアップ

### 1. QMK CLI のインストール

公式のブートストラッパで CLI・ツールチェーン・書き込みユーティリティをまとめて入れる。

```sh
curl -fsSL https://install.qmk.fm | sh
```

- Windows: 先に [QMK MSYS](https://msys.qmk.fm/) をインストールし、QMK MSYS 上で実行する
- macOS: Homebrew が必要
- Linux / WSL: Debian 系・Fedora 系・Arch 系などの主要ディストリビューションに対応。musl ベース（Alpine など）は非対応
- FreeBSD: `pkg install -g "py*-qmk"`（メンテナによるサポートではなくコミュニティのベストエフォート）

ディストリビューションのパッケージマネージャで入る QMK は古いので使わない。

### 2. qmk_firmware のクローン

`qmk setup` が未クローンなら `~/qmk_firmware` に自動でクローンし、依存関係も入れる。

```sh
qmk setup
```

手動でクローンする場合:

```sh
git clone --recurse-submodules https://github.com/qmk/qmk_firmware.git ~/qmk_firmware
qmk setup -H ~/qmk_firmware
```

`-H` で qmk_firmware の場所を指定できる。プロンプトは基本 `y` でよい。

### 3. キーマップの配置

使用する配列のファイルを `keymap.c` として QMK のキーマップディレクトリに置く（本例は US 配列。このディレクトリで実行する前提）。

```sh
mkdir -p ~/qmk_firmware/keyboards/crkbd/keymaps/yivu
cp keymap_us.c ~/qmk_firmware/keyboards/crkbd/keymaps/yivu/keymap.c
echo 'ENCODER_MAP_ENABLE = yes' > ~/qmk_firmware/keyboards/crkbd/keymaps/yivu/rules.mk
```

JIS 配列なら `keymap_jis.c` をコピーする。

## ビルド / 書き込み

Corne v4.1 のキーボード ID は `crkbd/rev4_1/standard`。

```sh
qmk compile -kb crkbd/rev4_1/standard -km yivu
qmk flash   -kb crkbd/rev4_1/standard -km yivu
```

`qmk flash` はブートローダ待ちになるので、実行後すぐに片側ずつリセットボタン（またはキー押下）で UF2 モードに入れる。左右両方に書き込む。
