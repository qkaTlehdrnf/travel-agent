# 여행 Agent

여행 중에 "지금 뭘 해야 하지?"를 가장 빨리 답해 주는 개인용 안드로이드 앱입니다.
홈의 "지금" 카드와 원탭 버튼(맛집·관광지·길찾기·화장실)이 중심이고, 채팅은 보조입니다.
자주 묻는 것은 AI 없이 정해진 계산과 공개 지도 데이터로 바로 답하고, 버튼에 없는 질문만 (키가 있으면) 외부 AI로 넘깁니다.

원칙: 결론·숫자 먼저, 확인 안 된 정보는 단정하지 않음, 할 수 없는 일은 약속하지 않음, 결제·설치는 사용자가 직접.

## 설치

| 방법 | 어떻게 |
|---|---|
| 안드로이드 앱 (권장) | [Releases 최신 버전](https://github.com/qkatlehdrnf/travel-agent/releases/latest)에서 `travel-agent-<버전>.apk` 를 폰으로 받아 열기. 처음 한 번 "이 출처 허용"을 켜야 합니다. |
| 웹 (PWA) | 폰 Chrome에서 <https://qkatlehdrnf.github.io/travel-agent/> 열기 → 메뉴 → "홈 화면에 추가". 한 번 열어 두면 오프라인에서도 마지막 상태로 열립니다. |

음성 인식·하차 알람·외부 지도 앱 열기·파일 저장은 안드로이드 앱에서만 됩니다.

## 업데이트 방식

- **화면(web/) 업데이트**: 재설치 없이 앱 안에서 바뀐 파일만 받습니다. 앱은 실행·복귀 때와 켜 둔 동안 30분마다 `web/version.json` 의 `build` 를 확인하고, 오르면 받아서 바로 다시 그립니다.
- **진행 표시**: 확인·적용 중에는 화면 위에 띠로 보여 주고, 적용되면 "업데이트 완료" 팝업(이전 → 새 버전, 바뀐 점)이 뜹니다.
- **지금 확인**: 설정 맨 위 "지금 업데이트 확인" 버튼. 현재 앱 버전·화면 build·마지막 확인 시각이 같이 보입니다.
- **앱(APK) 업데이트**: 네이티브 기능이 바뀔 때만 필요합니다. 앱이 와이파이에서 새 APK를 받아 sha256·패키지·버전을 검증한 뒤 설치 화면을 띄웁니다(마지막 "설치" 탭은 안드로이드가 사용자에게 받음).
- **데이터 보존**: 여행 계획·이동 구간·저장 장소·설정은 폰 저장소에 있어 업데이트해도 그대로입니다. 설정 → 백업으로 파일로 내보낼 수도 있습니다.
- **오프라인**: 앱은 마지막으로 받은 화면 → 그것도 없으면 APK에 내장된 화면을 씁니다. 웹(PWA)은 서비스 워커가 마지막으로 받은 파일을 씁니다.

## 앱 구성

| 화면 | 하는 일 |
|---|---|
| 홈 | 지금 카드(다음 구간·승강장·환승), 원탭 버튼, 위치 기반 추천 |
| 이동 | 구간별 시간·승강장(현지 표기)·환승·클래스, 하차 알람, 표지판 사진, 환승역 입체 경로 |
| 할 일 | 새 앱 버전 설치, 반영된 요청, 미리 조사 결과 |
| 저장 | 저장한 장소 태그, Google My Maps용 KML 내보내기 |
| 상단 고정 | 다음 일정 시각·남은 시간, 요청, 설정 |
| 하단 고정 | 화장실 버튼, "버튼에 없는 건 여기에 말하기" 입력줄(마이크 / X+보내기), 탭 |
| 빈칸 Agent | 입력줄·계획 넣기 칸에 원하는 걸 적으면(계획 전체, "체크인 16시로 바꿔" 등) 앱 일정·메모를 그대로 고침. 빠른 모델(기본 Claude Haiku)이 먼저 판단·처리하고, 길거나 어렵다고 판단하면 큰 모델(기본 Claude Opus)로 넘김. 고친 내용 목록과 되돌리기 표시. AI 키(설정 또는 계획 넣기 화면)가 필요하고, 없거나 실패하면 규칙 변환 |

사용성 규칙: 자주 쓰는 버튼은 항상 같은 자리에 고정, 뒤로 가기는 방금 본 화면으로, 성공한 작업은 1초쯤 결과를 보여 주고 자동으로 닫힘(설정에서 끌 수 있음), 쓰기 칸은 "크게" 버튼으로 키울 수 있음, 텍스트/md 계획은 형식이 달라도 알아서 구조화.

## 파일 구조

```
android/            얇은 WebView 껍데기 (Java 8). 음성·TTS·알람·외부 앱 열기·자동 업데이트 브리지(window.Android)
web/                실제 화면 (빌드 없는 HTML/CSS/JS, GitHub Pages로 배포)
  index.html
  app.js            화면·라우터·빠른 경로(LLM 없음)·업데이트 표시
  packs.js          국가 팩: 나라별 지도 앱, 승강장 표기, 권장 앱  ← 데이터 추가는 여기
  version.json      화면 build, 파일 목록, 최신 APK 정보 (scripts/bump.py 가 갱신)
  sw.js, manifest.webmanifest, icon.svg   웹(PWA) 설치·오프라인
  lib/              Leaflet 1.9.4
releases/           서명된 APK (앱이 여기서 받아 감, 릴리스 워크플로가 Releases에 올림)
scripts/bump.py     build(·APK 버전) 올리기
build.sh            APK 빌드 (apt: android-sdk-platform-23 aapt zipalign apksigner dalvik-exchange)
.github/workflows/  pages.yml(화면 배포), release.yml(APK 릴리스)
```

## 고쳐 달라고 하기 · 기여

- 앱의 "요청" 버튼에 적으면 이 저장소에 `app-request` 이슈로 올라가고, Claude가 반영한 뒤 앱이 자동으로 받습니다. 처리 순서는 [CLAUDE.md](CLAUDE.md)에 있습니다.
- **나라 추가**: `web/packs.js` 에 지도 앱 딥링크, 승강장 단어(현지어·그 나라식 영어), 권장 앱을 넣으면 됩니다. 확실하지 않은 값은 `confirmed:false` 로 두면 화면에 "미확인"으로 표시됩니다.
- 화면을 고친 뒤: `node --check web/app.js` → `python3 scripts/bump.py "한 줄 설명"` → main 에 push.
- 앱 껍데기를 고친 뒤: `python3 scripts/bump.py "설명" --apk` → `RELEASE=1 KEYSTORE=<키 경로> ./build.sh` → `releases/` 와 `web/version.json` 커밋 → push. 같은 키로 서명해야 업데이트 설치가 됩니다(키는 저장소에 없음).

## 참고한 것 (오픈소스 · 대표 앱)

| 대상 | 라이선스 | 참고한 점 | 사용 방식 |
|---|---|---|---|
| [Leaflet](https://leafletjs.com) | BSD-2-Clause | 가벼운 지도 표시 | `web/lib/` 에 그대로 포함 |
| [Organic Maps](https://github.com/organicmaps/organicmaps) | Apache-2.0 | OSM 기반 오프라인 우선 설계 | 아이디어만 |
| [OsmAnd](https://github.com/osmandapp/OsmAnd) | GPL-3.0 등 | 대중교통·POI 분류 | 아이디어만 (코드 복사 안 함) |
| [Capacitor](https://capacitorjs.com) | MIT | 웹 코드를 그대로 감싸는 앱 구조 | 같은 방식을 직접 만든 얇은 WebView로 (Gradle을 쓸 수 없는 빌드 환경 때문) |
| Google 지도·네이버 지도·고덕지도 | 상용 | 길찾기·검색 | 앱 코드 없이 딥링크로 열기만 |
| TripIt·Wanderlog | 상용 | 예약 모아 보기, 일정 카드 | 기능 아이디어만. 이름·화면 디자인은 독자적으로 |

## 데이터 출처와 라이선스

| 데이터 | 라이선스·조건 | 쓰는 곳 |
|---|---|---|
| OpenStreetMap (Overpass, Nominatim) | ODbL, 출처 표시 · [Nominatim 사용 정책](https://operations.osmfoundation.org/policies/nominatim/) (초당 1회 이하) | 주변 맛집·관광지·화장실, 주소↔좌표 |
| Wikimedia Commons | 파일마다 CC BY / CC BY-SA 등 | 승강장·표지판 사진 미리보기 (작성자·라이선스 함께 표시) |
| Google Places API (선택, 사용자 키) | Google Maps Platform 약관: 콘텐츠 미리 받아 저장 금지 | 평점·리뷰 수·영업 중. 사진은 캐시하지 않음 |
| Anthropic·OpenAI·Gemini API (선택, 사용자 키) | 각 서비스 약관 | 버튼에 없는 질문, 예약 메일·계획 변환 |

## 핵심 기능의 근거

| 원리 | 근거 | 앱에 적용한 방식 |
|---|---|---|
| 1초 안에 답이 와야 생각이 끊기지 않는다 | Nielsen, 응답 시간 3단계(0.1초/1초/10초) [1] | 자주 묻는 질문은 AI 없이 키워드 라우터 + 공개 지도 데이터 + 미리 조사 캐시로 답함. AI는 마지막 단계 |
| 한 손 사용 시 엄지는 화면 아래쪽에 닿는다 | Hoober, 모바일 기기 쥐는 방식 관찰 [2] | 탭·입력줄·화장실 버튼을 아래쪽에 고정 |
| 목표가 크고 가까울수록 빨리 누른다 | Fitts의 법칙 [3] | 원탭 버튼을 크게, 자주 쓰는 동작은 화면 이동 없이 |
| 시스템 상태를 항상 보여 준다 | Nielsen, 사용성 휴리스틱 1번 [4] | 업데이트 진행 띠·완료 팝업, 데이터 출처·확인 시각 표시 |
| 기억보다 다시 보기 | Nielsen, 휴리스틱 6번 [4] | 다음 일정 상단 상시 표시, 뒤로 가기는 방금 본 화면으로 |
| 쉬운 일은 작은 모델, 어려운 일만 큰 모델 | 모델 연쇄·라우팅으로 품질 유지하며 비용·지연 감소 (FrugalGPT [7], RouteLLM [8]) | 빈칸 Agent가 Haiku로 먼저 판단하고 스스로 "어려움"이라 답할 때만 Opus 호출 |
| 사진 콘텐츠는 재사용 허락된 출처만 저장 | Google Maps Platform 약관 [5], Commons 라이선스 [6] | 오프라인 표지판 사진은 Commons에서만 받음 |

참고 문헌
1. J. Nielsen, "Response Times: The 3 Important Limits", Nielsen Norman Group, 1993. <https://www.nngroup.com/articles/response-times-3-important-limits/>
2. S. Hoober, "How Do Users Really Hold Mobile Devices?", UXmatters, 2013. <https://www.uxmatters.com/mt/archives/2013/02/how-do-users-really-hold-mobile-devices.php>
3. P. M. Fitts, "The information capacity of the human motor system in controlling the amplitude of movement", J. Exp. Psychology 47(6), 1954.
4. J. Nielsen, "10 Usability Heuristics for User Interface Design", Nielsen Norman Group, 1994. <https://www.nngroup.com/articles/ten-usability-heuristics/>
5. Google Maps Platform Terms of Service. <https://cloud.google.com/maps-platform/terms>
6. Wikimedia Commons, Licensing. <https://commons.wikimedia.org/wiki/Commons:Licensing>
7. L. Chen, M. Zaharia, J. Zou, "FrugalGPT: How to Use Large Language Models While Reducing Cost and Improving Performance", arXiv:2305.05176, 2023.
8. I. Ong et al., "RouteLLM: Learning to Route LLMs with Preference Data", arXiv:2406.18665, 2024.

## 라이선스

앱 코드는 [MIT](LICENSE). 포함된 Leaflet은 BSD-2-Clause, 지도 데이터는 © OpenStreetMap 기여자(ODbL).
