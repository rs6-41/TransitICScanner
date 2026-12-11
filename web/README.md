# AsiaTrainCard ウェブサイト

「世界IC残高確認」の日本語・英語紹介サイトです。作業フォルダで以下を実行して http://localhost:8000 を開いてください。対応カードと翻訳の読み込みにはHTTP経由での表示が必要です。

```sh
python3 -m http.server 8000
```

公開する場合は `index.html`、`site.css`、`cards.js`、`cards.json`、`localization.js`、`localization.csv`、`assets/`、`vendor/` を同じ構成で配置してください。

`vendor/dads/` は[デジタル庁デザインシステムのHTMLサンプル](https://github.com/digital-go-jp/design-system-example-components-html/tree/65cf9bb6dfd1e0df0a974f7b32e7f89b87bc0645)の共通・ボタン・アコーディオンのCSSとMITライセンスです。アプリアイコンと画面画像は[アプリのリポジトリ](https://github.com/rs6-41/TransitICScanner)の素材を縮小して使用しています。

## 端末の画面画像

iPhoneは `assets/balance.png` を縦長のスクリーンショットに、iPadは `assets/ipad-balance.png` を横向きの4:3のスクリーンショットに差し替えてください。端末枠はそれぞれ `assets/iphone-frame.png` と `assets/ipad-frame.png` です。画面の内容が変わった場合は `index.html` の代替テキストも更新してください。

## 対応カードの更新

`cards.json` の各項目に地域名（`region`）とカード名の配列（`cards`）を記載します。配列の順に表示されます。ページを開くとJavaScriptが `cards.json` を読み込みます。公開後は `cards.json` の差し替えで表を更新できます。

## 表示言語の更新

`localization.csv` をUTF-8で編集します。先頭列の `key` はHTMLの `data-i18n` などと対応し、後続の言語列に翻訳を記載します。空の翻訳は日本語にフォールバックします。言語を追加する場合は、CSVに言語コードの列を追加し、`index.html` の言語ピッカーに同じコードの選択肢を追加してください。対応カード一覧を翻訳する場合は、`cards.json` の地域名またはカード名を `key` にします。
