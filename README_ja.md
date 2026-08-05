[English](README.md) | [日本語](README_ja.md)

# updownioctl

[updown.io](https://updown.io/) の監視を操作する、POSIX `sh` + `jq` 製 CLI です。

## 機能

- 全モニター停止: `stop-all`
- 全モニター開始: `start-all`
- 対話的に複数モニターを選択: `stop` / `start`
- 一括更新は、状態変更が必要なモニターのみ実行
- Homebridge 用の監視状態取得: `status`（全モニターが有効なら状態メッセージを表示して終了コード `0`、それ以外は終了コード `1`）
- エラーチェック: `health`（有効なモニターに異常があれば `exit 1`）
- 初回 API キー設定と安全なローカル保存
- 並列更新（`UPDOWN_CONCURRENCY`）

## 要件

- POSIX 互換 `sh`
- `curl`
- `jq`
- `awk`, `mktemp`, `stty`

## インストール

```sh
make install
```

デフォルトインストール先: `/usr/local/bin/updownioctl`

プレフィックスを変える場合:

```sh
make install PREFIX="$HOME/.local"
```

インストールせずに実行:

```sh
./bin/updownioctl
```

## 使い方

```sh
# 対話メニューを開く
updownioctl

# モニターを選んで停止/開始（対話）
updownioctl stop
updownioctl start

# 全モニター停止/開始
updownioctl stop-all
updownioctl start-all

# Homebridge の state_cmd 用（true / false を出力）
updownioctl status

# ヘルスチェック（有効モニターのみ）
updownioctl health

# 終了コードを反転（error=0, ok=1）
updownioctl health --invert-exit

# APIキー再設定
updownioctl config
```

互換オプション（受け付けのみ）:

```sh
updownioctl stop-all --yes
updownioctl start-all --non-interactive
```

## キー操作

### メインメニュー

- `1`..`5` で即実行（Enter不要）

### 選択画面

| キー | 動作 |
|---|---|
| `k` / `↑` / `Ctrl-P` | 上に移動 |
| `j` / `↓` / `Ctrl-N` | 下に移動 |
| `Space` | 選択トグルして次の項目へ移動 |
| `A` | 現在表示中の項目を全選択 |
| `/` | フィルタ入力モード |
| `Enter` | 選択項目で実行（またはフィルタ入力終了） |
| `Backspace` | フィルタ入力中に1文字削除 |
| `Esc` | フィルタ解除（選択画面は閉じない） |
| `q` | 選択画面をキャンセル |

## 設定

API キーが未設定の場合、初回実行時に入力を求めます。

- https://updown.io/settings/edit

保存先:

- macOS: `~/Library/Application Support/updownioctl/config`
- Linux: `~/.config/updownioctl/config`（`XDG_CONFIG_HOME` 優先）

権限:

- 設定ディレクトリ: `0700`
- 設定ファイル: `0600`

保存せずに一時的にキーを使う:

```sh
UPDOWN_API_KEY=your-api-key updownioctl
```

## 環境変数

- `UPDOWN_API_KEY`: 保存済みキーを上書き
- `UPDOWN_CONFIG_DIR`: 設定ディレクトリを上書き
- `UPDOWN_CONCURRENCY`: 一括更新の並列数（デフォルト `6`）
- `NO_COLOR=1`: ANSIカラーを無効化

## 開発

```sh
make lint
make test
```

## API利用

- `GET /api/checks`
- `PUT /api/checks/:token`

認証は `X-API-KEY` ヘッダを利用します。

## License

MIT
