# Changelog

## [0.7.1](https://github.com/SejuneOh/termkit/compare/v0.7.0...v0.7.1) (2026-12-28)


### Bug Fixes

* **claude:** skill-hub 가 관리하는 스킬 링크는 바꾸지 않음 ([7310642](https://github.com/SejuneOh/termkit/commit/7310642dc77ca04088cf5a7f7380ab23b2e308fe))
* **claude:** skill-hub 가 관리하는 스킬 링크는 바꾸지 않음 ([38c0ce5](https://github.com/SejuneOh/termkit/commit/38c0ce5ea166dc4eb3701072c31a0795e0837b86))

## [0.7.0](https://github.com/SejuneOh/termkit/compare/v0.6.0...v0.7.0) (2026-12-28)


### Features

* **terminals:** OpenMono D2 Nerd 글꼴과 라이선스를 넣고 WSL 에서 자동 설치 ([94520b7](https://github.com/SejuneOh/termkit/commit/94520b7059994edde5621f21d31b6ec868e8219e))
* **terminals:** OpenMono D2 Nerd 글꼴과 라이선스를 넣고 WSL 에서 자동 설치 ([0cba9a6](https://github.com/SejuneOh/termkit/commit/0cba9a689c5913169ac16ebbaa88427e228b18a7))
* **zellij:** pane 하나의 기록만 nvim 읽기 화면으로 열기 ([998cd7e](https://github.com/SejuneOh/termkit/commit/998cd7e08ef138612e596c6505e578ff1d04244e))
* **zellij:** pane 하나의 기록만 nvim 읽기 화면으로 열기 ([1d63e1f](https://github.com/SejuneOh/termkit/commit/1d63e1f6c02781255b3eccc6bc249529cd745258))


### Performance Improvements

* **zellij:** pane 기록 읽기 화면을 플러그인 없이 열기 ([b54c576](https://github.com/SejuneOh/termkit/commit/b54c576cdb7e9a8956b6355baa390b7d834e1f99))
* **zellij:** pane 기록 읽기 화면을 플러그인 없이 열기 ([d717581](https://github.com/SejuneOh/termkit/commit/d71758176264a2bd1cde1f576bf1bf78dae3c891))

## [0.6.0](https://github.com/SejuneOh/termkit/compare/v0.5.0...v0.6.0) (2026-12-21)


### Features

* **doctor:** libicu 없음 점검과 설치 안내 ([aafa4db](https://github.com/SejuneOh/termkit/commit/aafa4db492ebb836fea1521d1441aed125861214))
* **doctor:** libicu 없음 점검과 설치 안내 ([3882cd4](https://github.com/SejuneOh/termkit/commit/3882cd4097a64656beba29c9861349f8d3ef02b0)), closes [#85](https://github.com/SejuneOh/termkit/issues/85)

## [0.5.0](https://github.com/SejuneOh/termkit/compare/v0.4.0...v0.5.0) (2026-12-21)


### Features

* termkit upgrade 로 도구·플러그인 버전 올리기 ([a582844](https://github.com/SejuneOh/termkit/commit/a582844cace7d170239331e6a34968eb256504f8)), closes [#69](https://github.com/SejuneOh/termkit/issues/69)


### Bug Fixes

* **cli:** macOS bash 3.2 에서 doctor 가 "n_ok개: unbound variable" 로 죽는 문제 ([9245b95](https://github.com/SejuneOh/termkit/commit/9245b950ed7d3c031a35c1fa2ccf04381e8e6586))
* **nvim:** macOS 에서는 netcoredbg 를 설치 목록에서 뺌 ([fd222b9](https://github.com/SejuneOh/termkit/commit/fd222b98a77d3771516394e5c6ebc1d7359ff297))
* **nvim:** smart-splits 를 v2 로 고정하고 WezTerm 키 설정을 직접 적음 ([75f6066](https://github.com/SejuneOh/termkit/commit/75f6066210e296cc8a681e3725df3c33cdfdfdbc)), closes [#80](https://github.com/SejuneOh/termkit/issues/80)

## [0.4.0](https://github.com/SejuneOh/termkit/compare/v0.3.0...v0.4.0) (2026-12-21)


### Features

* **nvim:** claudecode.nvim으로 Claude Code CLI를 Neovim에 IDE처럼 연결 ([58c541a](https://github.com/SejuneOh/termkit/commit/58c541aef5d24cf64975258a7e74f275c7de57eb))
* **nvim:** claudecode.nvim으로 Claude Code CLI를 Neovim에 IDE처럼 연결 ([7c77fd4](https://github.com/SejuneOh/termkit/commit/7c77fd4b35c8e03f3951e11db58f60048b16a120))
* **nvim:** Neovim 0.12 기본 실행 취소 기록과 파일 비교 기능을 켬 ([cd69025](https://github.com/SejuneOh/termkit/commit/cd69025bd4ba60bfe7a025daa631a8702d44765b))
* **nvim:** 화면 가독성 개선과 내장 실행 취소 기록·파일 비교 켜기 ([21ad97e](https://github.com/SejuneOh/termkit/commit/21ad97ec4fb38c4bb651a33eeab63bba68341c88))
* 한 줄 설치 install.sh 와 termkit 명령 ([#67](https://github.com/SejuneOh/termkit/issues/67)) ([afc5c40](https://github.com/SejuneOh/termkit/commit/afc5c402a69993a1c4196720cddf70d2b9c4dc2f))
* 한 줄 설치 install.sh 와 termkit 명령 (update·doctor) ([7481eba](https://github.com/SejuneOh/termkit/commit/7481ebaa7f298a4674f8fb3478c6793280932f7d))


### Bug Fixes

* **installer:** 원라이너가 압축 폴더 이름에 기대지 않게 고침 ([#65](https://github.com/SejuneOh/termkit/issues/65)) ([3b0e8fe](https://github.com/SejuneOh/termkit/commit/3b0e8fef0a4837084532891c37937f0e2f7cc797))
* **nvim:** 자동완성 메뉴를 Tab과 화살표로도 선택 ([83fb31e](https://github.com/SejuneOh/termkit/commit/83fb31e9ca67c303c18d259e1b310f53853b166f))
* PR [#74](https://github.com/SejuneOh/termkit/issues/74) 리뷰 반영 - 설정 덮어쓰기·설치 위치·doctor 판정 ([#67](https://github.com/SejuneOh/termkit/issues/67)) ([2128664](https://github.com/SejuneOh/termkit/commit/212866479d2124b13aa56b941ddc0c2108d4fe47))
* termkit doctor 가 nvim 을 띄워도 세션·상태 파일을 쓰지 않게 함 ([#67](https://github.com/SejuneOh/termkit/issues/67)) ([a166fce](https://github.com/SejuneOh/termkit/commit/a166fcec1be71bbf4b6d6935fc3a061207a36861))
* termkit doctor 가 nvim 점검이 끝나지 않았을 때 '모두 있음' 을 쓰지 않음 ([#67](https://github.com/SejuneOh/termkit/issues/67)) ([355a9ed](https://github.com/SejuneOh/termkit/commit/355a9ed9cbde14ef1b566291f1aaf5f722949940))
* termkit doctor 의 nvim 점검을 임시 데이터 폴더에서 실행 ([#67](https://github.com/SejuneOh/termkit/issues/67)) ([a1ef52c](https://github.com/SejuneOh/termkit/commit/a1ef52c30cbe5b90bf77ea841b327644ea7b377e))
* termkit update 의 pull 실패 안내를 실제 원인에 맞춤 ([#67](https://github.com/SejuneOh/termkit/issues/67)) ([b35a8f8](https://github.com/SejuneOh/termkit/commit/b35a8f817c3c02312187db734373f1ba3752a197))
* **zellij:** 0.46 에서 하단 바가 두 줄이 되던 옛 플러그인 지정 3줄 제거 ([#66](https://github.com/SejuneOh/termkit/issues/66)) ([c2aa3e4](https://github.com/SejuneOh/termkit/commit/c2aa3e41bca5ef4e699d9c99f372e0889c9d3e20))
* **zellij:** 0.46 에서 하단 바가 두 줄이 되던 옛 플러그인 지정 제거 ([09830c0](https://github.com/SejuneOh/termkit/commit/09830c065eb540022631562f2b69d3ec2541970c))
* 컨테이너·SSH 세션에서는 Nerd Font 를 경고하지 않음 ([#67](https://github.com/SejuneOh/termkit/issues/67)) ([ff30cf7](https://github.com/SejuneOh/termkit/commit/ff30cf7ac0dd820eb88609f6355ce403ca93f28e))

## [0.3.0](https://github.com/SejuneOh/NvimDevelop/compare/v0.2.0...v0.3.0) (2026-11-20)


### Features

* **claude:** add per-section list mode and article tagging to obsidian skill ([09cbe41](https://github.com/SejuneOh/NvimDevelop/commit/09cbe4126cf1de6558bcdcfb5b0deeed285ffb0e))
* **claude:** add readable skill and prompt-injection hook ([afb76cc](https://github.com/SejuneOh/NvimDevelop/commit/afb76cce9a11886a59fc3fab0147c7b6b724a5b6))
* **claude:** add vault sync actions to obsidian skill ([0b2a0d9](https://github.com/SejuneOh/NvimDevelop/commit/0b2a0d90533d4ca365b09c2fff36336da0f85510)), closes [#24](https://github.com/SejuneOh/NvimDevelop/issues/24)
* **claude:** obsidian 스킬 기사 후보 태그를 article-candidate로 변경 ([7dcff78](https://github.com/SejuneOh/NvimDevelop/commit/7dcff781df05c60bc872229a12124729573f3f86))
* **claude:** obsidian 스킬 기사 후보 태그를 article-candidate로 변경 ([0b743e1](https://github.com/SejuneOh/NvimDevelop/commit/0b743e1e66ea41249e8857d90d57c10de600ddbd))
* **claude:** readable 스킬과 프롬프트 주입 훅을 저장소에 추가 ([2beeb56](https://github.com/SejuneOh/NvimDevelop/commit/2beeb56f510c02dfad2aad86fcc80d3af04834af))
* **nvim:** always show gitignored entries in nvim-tree ([f47b8ac](https://github.com/SejuneOh/NvimDevelop/commit/f47b8ac6898a28b55f35803d62aa1a34ef7c4e47))
* **nvim:** Harpoon 슬롯에 별칭을 붙여 퀵 메뉴에 표시 ([41685d4](https://github.com/SejuneOh/NvimDevelop/commit/41685d4cfed15bbdb58e49ec49781a701a48c6ad))
* **nvim:** Harpoon 슬롯에 별칭을 붙여 퀵 메뉴에 표시 ([bd3977f](https://github.com/SejuneOh/NvimDevelop/commit/bd3977f705e7506f7da0b8800f4c428f3739349a)), closes [#39](https://github.com/SejuneOh/NvimDevelop/issues/39)
* **nvim:** HTML 파일 브라우저 미리보기 단축키 추가 ([4218bea](https://github.com/SejuneOh/NvimDevelop/commit/4218beab46b5443d6c44e9802c0e7194800a8774))
* **nvim:** HTML 파일 브라우저 미리보기 단축키 추가 ([6ea3381](https://github.com/SejuneOh/NvimDevelop/commit/6ea338122e2bcdfb8108bfa44fcc1c3c307d2f3c)), closes [#26](https://github.com/SejuneOh/NvimDevelop/issues/26)
* **nvim:** octo.nvim으로 GitHub 이슈·PR·프로젝트를 Neovim에서 보기 ([5f64cea](https://github.com/SejuneOh/NvimDevelop/commit/5f64ceafa87973462e9340f0929c1cac0c841c6c))
* **nvim:** octo.nvim으로 GitHub 이슈·PR·프로젝트를 Neovim에서 보기 ([f64a891](https://github.com/SejuneOh/NvimDevelop/commit/f64a891600725553d9a9918c9e389ccde6fab5ca))
* **nvim:** 검색 창을 telescope에서 fzf-lua로 바꿈 ([6981f65](https://github.com/SejuneOh/NvimDevelop/commit/6981f658bcaab5c17dce4aebbc798529a9ee9fc6))
* **nvim:** 자동완성을 blink.cmp, 검색 창을 fzf-lua로 바꾸고 시작 경고 수정 ([0032cfc](https://github.com/SejuneOh/NvimDevelop/commit/0032cfcc6e591cae60610c04c9924125ef05eb92))
* **nvim:** 자동완성을 nvim-cmp에서 blink.cmp로 바꿈 ([483446d](https://github.com/SejuneOh/NvimDevelop/commit/483446daecd3e95611c4e53500b158c1c18ad434))
* **nvim:** 터미널과 Neovim 테마를 OneDark Warm으로 통일 ([#47](https://github.com/SejuneOh/NvimDevelop/issues/47)) ([68e7986](https://github.com/SejuneOh/NvimDevelop/commit/68e7986d2ff956845f5273fe0e4f2eaefa74dec7))


### Bug Fixes

* **nvim:** C# 들여쓰기를 4칸으로 고정해 Visual Studio 포맷과 일치시킴 ([9872972](https://github.com/SejuneOh/NvimDevelop/commit/987297221525b4f5139a2908c8c7cc269d9bca75))
* **nvim:** C# 들여쓰기를 4칸으로 고정해 Visual Studio 포맷과 일치시킴 ([763a08c](https://github.com/SejuneOh/NvimDevelop/commit/763a08cc6491420fc94e2482b93cf0723f503401))
* **nvim:** C# 저장 포맷을 csharpier에서 Roslyn LSP로 전환 ([874073f](https://github.com/SejuneOh/NvimDevelop/commit/874073f9c4d4fb0756e90fb744a4915d8b85d3e2))
* **nvim:** C# 저장 포맷을 csharpier에서 Roslyn LSP로 전환 ([bf24f55](https://github.com/SejuneOh/NvimDevelop/commit/bf24f5581b700b7bb3babd4b7937a4c28e0ac770))
* **nvim:** easy-dotnet의 중복 Roslyn 서버를 비활성화 ([6cf9624](https://github.com/SejuneOh/NvimDevelop/commit/6cf9624d400fe1e44dd0a3b30b4732c5896724c0))
* **nvim:** easy-dotnet의 중복 Roslyn 서버를 비활성화해 C# 진단 오류를 해소 ([e61454a](https://github.com/SejuneOh/NvimDevelop/commit/e61454a299d3e8d7116da6bf936659b3ed2a9ce5))
* **nvim:** markdown Tab 들여쓰기를 전역 2칸에 맞춤 ([07b00ea](https://github.com/SejuneOh/NvimDevelop/commit/07b00eaaaa7659f20356970a817ef9b743dc81d6))
* **nvim:** markdown과 lua 들여쓰기를 공백 2칸으로 통일하고 잔여 도구 정리 ([fb5e7fc](https://github.com/SejuneOh/NvimDevelop/commit/fb5e7fc63d8301cb76b59d77cadea28abc1f7dd9))
* **nvim:** nvim-treesitter를 더 이상 관리되지 않는 master에서 main으로 옮김 ([4798058](https://github.com/SejuneOh/NvimDevelop/commit/4798058db82a392742d24b066722f97aeef5e92a))
* **nvim:** octo가 SSH 별칭 저장소를 찾고 저장소별 계정을 쓰도록 함 ([b0fb798](https://github.com/SejuneOh/NvimDevelop/commit/b0fb798cc3ea745b11a368c512768f31fccfdbb6))
* **nvim:** smart-splits 새 옵션 구조에 맞추고 lazy-lock.json 동기화 ([9afcdc1](https://github.com/SejuneOh/NvimDevelop/commit/9afcdc1a2140aea779861603cadfd5fc4e3efe5f))
* **nvim:** stylua 들여쓰기를 공백 2칸으로 고정하고 기존 파일을 맞춤 ([fdc191f](https://github.com/SejuneOh/NvimDevelop/commit/fdc191f5395b17f4a0ae61adf090da1d6aaa9043))
* **nvim:** WSL 시작 시간을 줄이고 nvim-treesitter를 main으로 옮김 ([3d2ec64](https://github.com/SejuneOh/NvimDevelop/commit/3d2ec64bdb30a54577fa64d61ee83b4b08e83b53))
* **nvim:** 끝 쉼표가 있는 launch.json 때문에 nvim-dap 설정이 실패하지 않게 함 ([1b6ad21](https://github.com/SejuneOh/NvimDevelop/commit/1b6ad21fc12ceba37addd12905a1762d77c510b7))
* **nvim:** 미리보기 단축키가 파일 버퍼가 아니면 중단하도록 보강 ([6aee6ac](https://github.com/SejuneOh/NvimDevelop/commit/6aee6acf06a74a12af0d4b649a1b2b1053b98140))
* **nvim:** 작업 디렉터리가 삭제되면 살아 있는 디렉터리로 옮김 ([ed81291](https://github.com/SejuneOh/NvimDevelop/commit/ed812918d1d1e5b11d4bdd56bda02a07b9e06b7c))


### Performance Improvements

* **nvim:** WSL에서 클립보드 자동 감지를 건너뛰어 시작 시간을 줄임 ([b740d90](https://github.com/SejuneOh/NvimDevelop/commit/b740d909b14e5cbbb3a9fbb7d43c4d766f3d69e8))

## [0.2.0](https://github.com/SejuneOh/NvimDevelop/compare/v0.1.0...v0.2.0) (2026-06-05)


### Features

* **nvim:** add quality-of-life plugins and penumbra_dark theme ([ce25783](https://github.com/SejuneOh/NvimDevelop/commit/ce25783d60016754dca2023dce614121e72e6abc))
* **nvim:** add quality-of-life plugins and penumbra_dark theme ([17e7245](https://github.com/SejuneOh/NvimDevelop/commit/17e7245478f3c842ed86a74a89b14eb24f4fb6ca))
* **nvim:** avoid zellij keymap conflicts ([f07e999](https://github.com/SejuneOh/NvimDevelop/commit/f07e999eeb92da0fcf25a2549f0cefbbfc1f1ebf))
* **wsl:** print installed components at end of install ([10b8d08](https://github.com/SejuneOh/NvimDevelop/commit/10b8d0802674ec1369419a13cb2c0bcd2861c33e))
* **wsl:** print installed components at end of install ([0e6f01c](https://github.com/SejuneOh/NvimDevelop/commit/0e6f01c7d2d2d48415e1c9a63ffd456c2a846c48))


### Bug Fixes

* **nvim:** avoid zellij keymap conflicts (Alt+hjkl, Esc-Esc terminal) ([2eefc1d](https://github.com/SejuneOh/NvimDevelop/commit/2eefc1d35beb6b92ea26b06a8c68cc17db4786a7))
* **nvim:** make terminal Esc-Esc mapping global so :source applies it ([c630ae2](https://github.com/SejuneOh/NvimDevelop/commit/c630ae2a684766282f5999bd77f45280c356d044))
