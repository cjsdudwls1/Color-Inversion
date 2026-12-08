# 색상 반전 — 작업 맥락 (Claude 세션용)

안드로이드 시스템 "색상 반전"을 버튼·빠른 설정 타일·위젯·고정 알림으로 켜고 끄는 초경량 앱.
패키지 `com.cjsdudwls1.colorinversion`, Kotlin, 외부 라이브러리 없음. 기능·원리·테스트 표는 `README.md`.
답변은 한국어로. 수치는 실제로 확인한 것만 말한다.

## 현재 상태 (2026-12-08 확인)

- **공개 출시됨**: 12-08 Play API 로 production 트랙에 113 "113 (1.1.0)" 확인. 로그인 없이 스토어 페이지 열림(설치 버튼),
  Play 검색(hl=ko, gl=KR) "색상 반전"·"색상반전"·"색반전" 모두 4위. 사용자 목표는 "다른 사람 폰에서 검색하면 나오는 것" → 달성.
- 자동 테스트: `.tapflow/run-tests.sh` (Windows PC 에뮬레이터 + tapflow, 먼저 `tapflow start`). 12-08 전체 통과(플로우 9종·시스템 값 확인 5회·크래시 0).
- **12-08 등록정보 개선 → commit 200, Google 검토 중(관리형 게시 꺼짐 → 승인되면 자동 게시)**: `store/listing.md` 간단한/자세한 설명 재작성,
  스크린샷 `store/phone-1~6.png`(1080x1920, 실제 화면 + 제목·설명 + 확대 강조, 켜짐 화면은 안드로이드 반전 행렬 적용), 그래픽 `store/feature-1024x500.png` 교체.
  등록정보만 올릴 때: `gh workflow run play-listing.yml -R cjsdudwls1/Color-Inversion [-f dry_run=true] [-f images=false]` (트랙은 안 건드림).
  처음엔 validate 403(텍스트만 바꿔도) → 서비스 계정에 '앱 정보 관리' 권한이 없었음. (같은 내용을 다시 PUT 하면 validate 200 이라 권한이 있는 것처럼 보이니 주의.)
  **12-08 사용자 지시로 Play Console 에서 github-actions-publisher 의 색상 반전 권한에 '앱 정보 관리' 추가**(콘솔이 '정책 선언 관리'를 자동으로 같이 켬, 4→6개).
  프로덕션 출시 권한은 여전히 없음 → 프로덕션 버전 업데이트는 콘솔로 하거나 권한 추가 필요.
  Play Console app id 4976367569366826876. 이미지 재생성 도구: 사용자 PC `C:\Users\NT751\tools\store-gen` (README 참고).
- 아래는 12-04 까지의 기록.
- 버전 1.1.0 (versionCode 112) 이 Play **alpha(비공개 테스트)** 트랙에 `completed` 로 올라가 있음 (11-07 업로드).
- **12-04 브라우저 확인: 프로덕션 액세스 이미 부여됨** → 테스터 모집 불필요. 출시 전 점검 수정 → alpha 113.
  `play-production.yml`(수동 실행) dry run 은 validate 403 — 남은 원인: 앱 콘텐츠 "앱 수준 판매자 상태" 선언(사용자가 직접 저장해야 함, 자동 분류기가 막음). 국가 대한민국은 콘솔에서 지정함.
  사용자 선언 완료 후에도 API validate 403 → 원인: 서비스 계정(github-actions-publisher)의 이 앱 권한이 4개뿐(오픽은 13개)이라 프로덕션 출시 권한 없음.
  권한 확대는 사용자 결정 사항이라 하지 않고, **Play Console 화면에서 사용자 계정으로 출시**: production 113 + 출시 노트 + 등록정보 간단한/자세한 설명 갱신 → 12-04 검토 제출.
  다음 프로덕션 업데이트도 콘솔로 하거나, 사용자가 서비스 계정에 이 앱의 프로덕션 출시 권한을 주면 `play-production.yml` 사용 가능. 스토어 스크린샷은 1.1.0 화면(위젯·고정 알림)으로 실기기 캡처 필요.
- alpha 테스터 = Google 그룹 `color-inversion-testers@googlegroups.com`. 그룹 인원·opt-in 수는 API 로 안 보임(Play Console 에서만 확인 가능).
- 개인정보처리방침 https://cjsdudwls1.github.io/Color-Inversion/privacy.html (200, 원본 `site/`, `pages.yml` 로 배포).
- 실기기(삼성 갤럭시) 테스트 미완료. 에뮬레이터(API 33) 검증만 있음 — README "실기기 체크리스트".

## 남은 일 (선택)

출시는 끝났다. 테스터 모집·프로덕션 신청은 더 필요 없다.
1. **실기기 테스트**: README 체크리스트 7항목 + 위젯·고정 알림(1.1.0 추가분). 사용자 폰 + PC 의 adb 필요.
2. 12-08 올린 새 등록정보가 검토를 통과해 스토어에 보이는지 확인(로그인 없이 스토어 페이지에서 설명·스크린샷 확인).
3. 정책 위험: 핵심 기능이 ADB 권한(WRITE_SECURE_SETTINGS)을 요구한다. `store/listing.md` "앱 액세스" 문구로 설명해 둠.
   Play 에서 정책 메일이 오면 사유를 보고 대응.

## 빌드·배포 (CI)

- `.github/workflows/play-release.yml`: 기본 브랜치 `claude/modest-dijkstra-h8pkhw` 에 `app/**`, `gradle/**`, `tools/**`,
  `distribution/whatsnew/**` 등이 push 되면 서명 AAB → `tools/play_upload.py` 로 alpha 자동 업로드. `versionCode = 100 + run_number`.
  → **기본 브랜치에 앱 코드를 push 하면 바로 테스터에게 배포된다.**
- 출시 노트 `distribution/whatsnew/whatsnew-ko-KR` 는 업데이트마다 갱신.
- 업로드 함정(오픽 앱과 동일): r0adkll 쓰지 말 것, `changesNotSentForReview` 쓰지 말 것, validate/commit 500 은 재시도.
- 시크릿: KEYSTORE_BASE64, KEYSTORE_PASSWORD, KEY_ALIAS, KEY_PASSWORD, PLAY_SERVICE_ACCOUNT. 키·비밀번호는 절대 커밋 금지.
- Play 상태(트랙·테스터 그룹)를 읽기 전용으로 보려면: 임시 브랜치에 서비스 계정으로 edits.insert → tracks/testers GET → edit DELETE
  하는 워크플로를 올려 돌리고 브랜치 삭제 (12-04 에 이렇게 확인함).

## Git

- 기본 브랜치 `claude/modest-dijkstra-h8pkhw`. 커밋은 한국어 메시지.
