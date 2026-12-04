# TeX Templates

東京都市大学大学院 環境情報学研究科の修士論文向け LaTeX テンプレートです．upLaTeX，BibTeX，VS Code Dev Containers，textlint を使える構成にしています．

## ディレクトリ構成

```
.
├── Dockerfile
├── compose.yaml
├── contents/
│   ├── 01_introduction.tex : 序論
│   ├── 02_preparation.tex : 準備
│   ├── 03_default_method.tex : 関連研究
│   ├── 04_propose_method.tex : 提案手法
│   ├── 05_experiment.tex : 実験
│   ├── 06_consideration.tex : 考察
│   ├── 07_conclusion.tex : 結論
│   ├── 08_acknowledgements.tex : 謝辞
│   └── appendix.tex : 付録
├── images/ : 図を配置する
├── src/ : ソースコードを配置する
├── latexmkrc : LaTeX 環境やコンパイルなどの設定ファイル
├── proceedings.bib : 学会名などの BibTeX マクロ
├── ref.bib : 参考文献を記述する
├── tcu-thesis.sty : 表紙・内容梗概・余白などのレイアウト定義
└── thesis.tex : メインファイル
```

## 使い始める

1. `thesis.tex` の日本語・英語題目，氏名，学籍番号，提出日，キーワード，内容梗概を変更する．
2. 年度・指導教員・所属は `tcu-thesis.sty` の `\jdoctitle`，`\supervisor`，`\jdepartmentstr`，`\jcoursestr` を変更する．
3. `contents/` 配下の各章に本文を書く．
4. 図は `images/` に配置する．
5. 参考文献は `ref.bib` に追加する．

## 環境起動

TeX Live 環境のイメージは GitHub Actions でビルドし，GitHub Container Registry（`ghcr.io/ari-show/master-thesis`）に公開しています．手元でビルドする必要はありません．イメージは Apple Silicon（M チップ）の Mac 向けに arm64 のみ提供しています．

```bash
# ビルド済みイメージを取得する（初回・Dockerfile 更新後）
docker compose pull

# コンテナを起動してシェルに入る
docker compose run --rm texlive bash
```

`Dockerfile`，`package.json`，`package-lock.json` を変更して main に push すると，`.github/workflows/docker-image.yml` がイメージを再ビルドして `latest` タグを更新します．Dockerfile の変更を手元で試す場合は `docker compose build` でローカルビルドできます．

イメージには `texlive-full` ではなく，論文で使うパッケージを含む TeX Live コレクションのみを入れています．パッケージが見つからない場合は，コンテナ内で `scripts/check-tex-deps.sh` を実行すると不足しているものを確認できます．不足分は `Dockerfile` の `TEXLIVE_PACKAGES` に追加してください（`docker compose build --build-arg TEXLIVE_PACKAGES=texlive-full` で full 版も作れます）．CI ではイメージのビルド後に依存チェックと `thesis.tex` のコンパイルを行い，通ったものだけを公開します．

## PDF の生成

コンテナ内で以下を実行します．

```bash
latexmk thesis.tex
```

VS Code Dev Containers を使う場合は，開発コンテナに入った状態で `thesis.tex` を保存すると LaTeX Workshop の設定でビルドできます．

## 環境について

- Ubuntu 22.04
- TeX Live
- upLaTeX
- latexmk
- textlint

## 依存関係の更新とセキュリティ

Dependabot は npm パッケージ，GitHub Actions，Docker ベースイメージの更新を毎週確認し，更新用 PR を作成します．脆弱性のある依存関係は Dependabot alerts で検知し，修正可能な場合はセキュリティ更新 PR を作成します．

GitHub Actions は PR，main ブランチへの push，毎週の定期実行で `npm audit --package-lock-only` を実行します．Dockerfile 内でインストールする apt パッケージや NodeSource のセットアップスクリプトは Dependabot の更新対象には含まれません．

## 参考文献

文献は [ref.bib](./ref.bib) に記述します．

```bib
@article{example2023,
  author    = {John Doe and Jane Smith},
  title     = {An Example Article},
  journal   = {Journal of Examples},
  year      = {2023},
  volume    = {42},
  number    = {1},
  pages     = {1--10},
  month     = jan,
  note      = {An optional note},
  doi       = {10.1234/example.2023.42.1},
}
```

本文中では BibTeX のキーを指定して引用します．

```tex
\cite{example2023}
```

## textlint

```bash
npx textlint "contents/**/*.tex" thesis.tex
```

日本語の工学系論文向けルールプリセットを使用し，句読点を「，」「．」に統一する設定にしています．
