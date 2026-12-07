# 여행 Agent 앱 (개인용 안드로이드)

사용자 김원중이 여행 중 쓰는 앱. 원칙: 결론·숫자 먼저, 확인 안 된 정보 단정 금지, LLM 없는 빠른 경로 우선, 할 수 없는 일 약속 금지, 결제·설치는 사용자가 직접.

## 구조
- `android/` 얇은 WebView 껍데기 (Java 8, API 23 SDK로 컴파일, targetSdk 30). 음성 인식·TTS·알람·외부 앱 열기·자동 업데이트(화면은 version.json build, 앱은 version.json apk → 받기·검증·설치 화면, 켜 둔 동안 30분마다 확인)를 `window.Android` 브리지로 제공.
- `web/` 실제 화면. `https://qkatlehdrnf.github.io/travel-agent/` 로 배포되고, 앱은 `version.json` 의 `build` 가 오르면 파일을 받아 즉시 다시 그린다. **화면 수정은 APK 재설치 없이 반영된다.**
- `web/app.js` 화면·라우터, `web/packs.js` 국가 팩(지도 앱·승강장 표기·권장 앱).
- 빈칸 Agent(`agent`→`applyOps`): 자유 입력은 규칙 파서가 아니라 LLM이 읽어 ops(trip·cities·add/update/delete_leg·add/delete_note·clear_plan)로 앱 데이터를 고친다. 빠른 모델(`prefs.model`, Haiku)이 먼저, `kind:"hard"` 이면 큰 모델(`prefs.bigModel`, Opus). 되돌리기 유지. 규칙 파서(`importText`)는 키 없음·실패 시 대체용.
- 데이터: OSM(Overpass/Nominatim), Wikimedia Commons, 선택적으로 Google Places·Anthropic API(키는 폰에만 저장).

## 앱 요청 처리 (`app-request` 라벨 이슈)
사용자가 앱의 "요청" 버튼으로 적은 내용이 이 저장소 이슈로 들어온다. 처리 순서:
1. 열린 `app-request` 이슈를 오래된 순으로 읽는다. 처리 시작 시 `in-progress` 라벨을 단다.
2. 대부분은 `web/` 만 고친다. 여행 데이터 형식: 스케줄(trip·legs·숙소·규칙)에 맞는 건 구조화하고, 안 맞는 건 `DB.notes` 자유 메모로 원문 보관(`importText`/`exportMd` 왕복 유지). 고친 뒤 `node --check web/app.js` 와 Playwright로 화면을 한 번 띄워 콘솔 오류가 없는지 확인한다.
3. `python3 scripts/bump.py "한 줄 설명"` 으로 build 를 올리고 main 에 push → Pages 워크플로가 배포 → 폰 앱이 다음 실행/복귀 때 자동 적용.
4. 네이티브 기능(새 권한 등)이 필요하면 `android/` 수정 + `python3 scripts/bump.py "설명" --apk` 후 `KEYSTORE=/mnt/project-files/travel-agent-app/keystore/release.jks ./build.sh` 에 `RELEASE=1` 을 붙여 빌드한다(`releases/travel-agent-<버전>.apk` 생성 + `web/version.json` 의 apk.sha256·size 기록). 둘 다 커밋해 main 에 push 하면 앱(0.1.2+)이 version.json 을 보고 와이파이에서 APK를 받아 sha256·패키지·버전을 검증한 뒤 설치 화면을 띄운다(마지막 '설치' 탭은 안드로이드가 사용자에게 받음). `/mnt/project-files/travel-agent-app/` 에도 복사해 둔다(같은 키로 서명해야 업데이트 설치가 됨). 키 파일이 없으면 APK 작업은 하지 말고 이슈에 이유를 남긴다. 화면(web/) 변경만으로 되는 방법을 먼저 찾는다.
5. 이슈에 무엇을 바꿨는지 한두 줄 댓글(첫 줄이 앱에 그대로 보임)을 남기고 닫는다. 애매하면 추측해서 크게 바꾸지 말고 질문 댓글을 남기고 열어 둔다.
6. 결제·예약 실행, 사용자 대신 외부로 메시지 보내기 같은 기능은 만들지 않는다(승인 후 사용자가 직접 하는 흐름만).

## 공통 요구사항 (김원중 개인 앱 공통)
- 설치: GitHub Releases APK(`release.yml` 이 version.json 의 새 apk 버전을 Releases 에 올림) + 웹 PWA(`sw.js`, `manifest.webmanifest`).
- 업데이트: 진행 띠·완료 팝업(`updateDonePopup`)·설정 맨 위 "지금 업데이트 확인"을 유지한다. 사용자 데이터(localStorage `ta.v1`)는 업데이트로 지우지 않는다.
- 사용성: 고정 버튼 위치 유지, 뒤로=방금 본 화면(`goBack`), 성공 후 자동 닫기는 `autoNext()`(설정에서 끔), 쓰기 칸은 `sheet()` 가 "크게" 버튼을 붙인다.
- README(한국어)의 참고 오픈소스·데이터 라이선스·근거 표를 기능이 바뀔 때 함께 고친다. 코드는 MIT, AGPL 등 맞지 않는 코드는 복사 금지.
- 요청 하나에 build 하나, 자동 테스트로 확인한 것과 실기기 미확인을 나눠 알린다.

## 로컬 빌드
`./build.sh` (apt: android-sdk-platform-23 aapt zipalign apksigner dalvik-exchange). 서명 키는 저장소에 없고 프로젝트 파일 `/mnt/project-files/travel-agent-app/keystore/release.jks` 에 있다.
