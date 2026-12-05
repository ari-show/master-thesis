FROM ubuntu:26.04

# タイムゾーン設定（対話モード回避）
ENV TZ=Asia/Tokyo
ENV DEBIAN_FRONTEND=noninteractive
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone

# TeX Live のインストール
# texlive-full（6GB 超）ではなく，論文で使うパッケージを含むコレクションのみを入れる．
#   texlive-lang-japanese    : upLaTeX, upBibTeX, jsclasses, 日本語フォント設定
#   texlive-latex-recommended: fancyhdr, float, listings, url, xcolor など
#   texlive-latex-extra      : cite, algorithm など追加パッケージ
#   texlive-science          : algorithmic など
#   texlive-fonts-recommended: 標準的な欧文フォント
# 足りないパッケージがある場合はここに追加するか，
# `docker compose build --build-arg TEXLIVE_PACKAGES=texlive-full` で full 版を作れる．
ARG TEXLIVE_PACKAGES="texlive-lang-japanese texlive-latex-recommended texlive-latex-extra texlive-science texlive-fonts-recommended texlive-plain-generic"
RUN apt-get update && apt-get install -y --no-install-recommends \
    ${TEXLIVE_PACKAGES} \
    latexmk \
    fonts-ipafont \
    fonts-ipaexfont \
    ca-certificates \
    curl \
    gnupg \
    gzip \
    zip \
    unzip \
    git \
    make \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# 作業ディレクトリの作成
RUN mkdir -p /work/tex /work/output
WORKDIR /work

# 環境変数の設定
ENV LANG=ja_JP.UTF-8

# Node.js 22 をインストール（公式リポジトリ使用，CI の textlint と同じバージョン）
RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash - \
    && apt-get install -y --no-install-recommends nodejs \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Node.js パッケージ（textlint）のインストール
# compose.yaml でリポジトリを /work にマウントしても隠れないよう，
# /work/node_modules は匿名ボリュームとして保持する（compose.yaml 参照）．
ENV PATH=/work/node_modules/.bin:$PATH
COPY package.json package-lock.json /work/
RUN npm ci
