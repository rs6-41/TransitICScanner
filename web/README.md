# ウェブサイト

[デジタル庁デザインシステム](https://github.com/digital-go-jp/design-system-example-components-html)をベースに構築されています。

## Dockerで起動

リポジトリのルートで `./web/run-docker.sh` を実行します。`web/` のDockerfileでイメージをビルドし、Apacheを `127.0.0.1:8080` で起動します。更新時は同じスクリプトを再実行してください。ビルドが成功してから既存のサイト用コンテナを置き換えます。

ポートを変える場合は `WEB_PORT=8081 ./web/run-docker.sh` を実行します。サーバーの全インターフェースで待ち受ける場合は `WEB_BIND_ADDRESS=0.0.0.0` を指定できます。

## 端末の画面画像

iPhone・iPad・Apple Watchの画面画像は、`../iOS/AppStoreScreenshots/<言語>/raw/` の `iphone_result.png`、`ipad_result.png`、`watch_result.png` を元に、`assets/screenshots/<言語>/` に `iphone.png`、`ipad.png`、`watch.png` として配置します。Web用のiPhone画像は長辺1100px、iPad画像は長辺1240pxに縮小し、Apple Watchは原寸を使用しています。言語別の画像を読み込めない場合は日本語画像を表示します。ウィジェット画像と端末の枠画像は全言語で共通です。画面の内容を更新する場合は、`localization.csv` の代替テキストも確認してください。

## 対応カードの更新

`cards.json` の各項目に地域名（`region`）とカード名の配列（`cards`）を記載します。配列の順に表示されます。ページを開くとGitHubの `main` ブランチにある `web/cards.json` を優先して読み込みます。まだ `main` にファイルがない場合や取得に失敗した場合は、サイトに同梱した `web/cards.json` を表示します。`main` 側のファイルを更新すれば、サイトのイメージを再ビルドせずにカード一覧を更新できます。

## 表示言語の更新

`?lang=ja` や `?lang=zh-Hant` で表示言語を指定できます。URLに有効な指定がない場合はブラウザの優先言語を使い、対応する翻訳がなければ英語で表示します。言語ピッカーで選択するとURLも更新されます。

`localization.csv` をUTF-8で編集します。先頭列の `key` はHTMLの `data-i18n` などと対応し、後続の言語列に翻訳を記載します。空の翻訳は日本語にフォールバックします。言語を追加する場合は、CSVに言語コードの列を追加し、`index.html` の言語ピッカーに同じ `data-language` のメニュー項目を追加してください。対応カード一覧を翻訳する場合は、`cards.json` の地域名またはカード名を `key` にします。

アプリ名は `../localization/InfoPlist.csv` の `CFBundleDisplayName` と揃えています。
