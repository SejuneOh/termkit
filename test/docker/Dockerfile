# termkit 시험용 Ubuntu. root 로는 최소 준비(git·curl·ca-certificates)만 하고,
# 실제 설치·시험은 sudo 없는 일반 사용자 dev 로 한다.
#
#   docker build -t termkit-test:24.04 test/docker
#   docker run -d --name termkit-test -v "$PWD":/src:ro termkit-test:24.04
#   docker exec -u dev termkit-test bash -lc 'cp -a /src ~/termkit && bash ~/termkit/install.sh'
#   docker exec -it -u dev -w /home/dev termkit-test bash
FROM ubuntu:24.04

RUN apt-get update \
 && apt-get install -y --no-install-recommends git curl ca-certificates \
 && rm -rf /var/lib/apt/lists/* \
 && useradd -m -s /bin/bash dev

# 한글·Nerd Font 아이콘이 깨지지 않게 UTF-8 locale 과 색 지원 터미널 (C.UTF-8 은 이미지에 들어 있다)
ENV LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    TERM=xterm-256color \
    COLORTERM=truecolor

USER dev
WORKDIR /home/dev
CMD ["sleep", "infinity"]
