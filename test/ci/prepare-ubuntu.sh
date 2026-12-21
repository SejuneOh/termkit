#!/usr/bin/env bash
#
# 새 ubuntu:24.04 컨테이너(root)에 설치 시험 전 시스템 패키지를 넣는다. CI 와 docker 시험이 같이 쓴다.
#
# - git curl ca-certificates: install.sh 가 요구하는 최소 (termkit 은 sudo 를 부르지 않으므로 미리 넣는다)
# - build-essential unzip python3-venv: treesitter 파서 빌드, zip 으로 배포되는 Mason 도구, Mason Python 도구.
#   없으면 termkit 이 그 항목을 건너뛰고 doctor 가 경고만 하므로, 시험에서는 넣어서 전부 실제로 설치되는지 본다.
#   (test/docker/Dockerfile 의 EXTRA_PACKAGES 예와 같은 목록)
# - libicu74: .NET 으로 만든 Mason 도구(marksman 등)가 시작할 때 필요하다. 데스크톱·WSL Ubuntu 에는 들어 있지만
#   최소 컨테이너 이미지에는 없어서, 없으면 marksman 이 "Couldn't find a valid ICU package" 로 죽는다.
#   (termkit doctor 는 아직 이것을 점검하지 않는다)

set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends git curl ca-certificates build-essential unzip python3-venv libicu74
rm -rf /var/lib/apt/lists/*
