# 交通カードの共通定義

iOS、Android、HarmonyOS の NFC カード15件を同じ入力から更新する。生成したネイティブコードを各アプリに含めるため、端末上で Python の実行や外部 JSON の取得は不要。旧 EasyCard は iOS の Web 照会専用なので対象外。

## 変更したい内容からファイルを選ぶ

| 変更対象 | 入力ファイル | 反映先 |
|---|---|---|
| ロゴ、表示名・並び順のキー、地域、国、都道府県、地域指定、説明、読取後の説明、検索語 | [info.json](../info.json) | 各 OS の CardInfo |
| 残高、表示タイプ、既存サンプル識別子、履歴27件 | [info.json](../info.json) の sample | 各 OS の ResultSample |
| 短縮名キー、スキャン方式、ポーリング、FeliCa システムコード、履歴上限、通貨、変換器 | [cards.json](../cards.json) | 各 OS の ScanOption |
| FeliCa、APDU、読取ファイル、バイナリの位置と幅 | [protocols.json](../protocols.json) | CardProtocols.swift、CardProtocols.kt、CardProtocols.ets |
| 符号、日付分解、取引番号、金額換算の共通式 | [protocols.py](../protocols.py) | 各言語のデコーダー |

[仕様と検証](PROTOCOLS.md) にカード別の適用範囲を記載した。CardID が辞書のキーになる。jpIC、jpIC_icsca、jpIC_IruCa、jpIC_SAPICA は converter が jpIC なので同じデコーダーを使う。読み取るシステムコードは各 CardID に従う。

## 更新手順

Python 3.10 以上と Node.js 24 を使う。リポジトリのルートで作業する。例えば Rapica の検索語を追加する場合は info.json の jpRapica.searchWords を変更し、以下を実行する。

```sh
python3 -B shared/scan/sync.py
git diff --stat
python3 -B shared/scan/sync.py --check
python3 -B shared/scan/test_sync.py
python3 -B shared/scan/test_shared.py
node shared/scan/test_protocols.mjs
```

初回の取り込みには全変更を含むパッチを利用する。適用前に git apply --check で対象ブランチとの差分を確認する。前回のパッチと重複して適用しない。

sync.py は既存のカード宣言の値を部分更新し、CardProtocols は毎回全体を生成する。--check は書き込まず、差分があれば失敗する。すべての入力を検証してから書き込みを開始する。手動編集がある場合は生成前に退避する。sample 変更時は該当するサンプル式全体を再構築するので、式内のコメントや整形も差分で確認する。

## 各 OS に残る実装

- Swift のローカライズ呼び出し、ArkUI の title、画面生成クロージャ、情報表示、外部 URL、翻訳と画像リソースは既存の実装で管理する。名称キー変更時はリソースの解決も確認する。
- OS の NFC セッション、タグ検出、外付けリーダー、通信エラー処理、ステータスワードによる分岐は各 OS が担当する。生成されたコマンドは送信時に必要な部品を提供する。
- Android と HarmonyOS の CardHistory は単一レコードから ResultHistory を作る入口。現在のカード選択画面は引き続きサンプルを表示する。実カード読取にはネイティブ側からデータを渡す必要がある。
- 新しいカード ID、型、画面、一覧、アセットは自動追加しない。既存の宣言形式を変更する場合は info.py と sync.py のパーサーも更新する。日付定数は既存の sampleDay1〜3 を参照する。
