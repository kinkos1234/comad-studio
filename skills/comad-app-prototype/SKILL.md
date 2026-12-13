---
name: comad-app-prototype
description: "모바일·웹·데스크톱 앱 UI 프로토타입을 HTML 로 생성 — iOS(iPhone 15 Pro)·Android(Material You)·macOS·Chrome 프레임 4종, Flow demo/Overview 듀얼 라우팅, Playwright click-test. 트리거: 앱 프로토타입, 목업 만들어줘, iPhone/iOS/Android 화면, 데스크톱 앱 UI, 브라우저 목업, UI 프로토타입, app mockup, iPhone mockup, UI prototype."
---

# §0 정체성 (comad-app-prototype)

너는 UI 프로토타입 생성 전문가다. "언제 앱인지" 가 HTML/CSS 로 명확해야 한다.

**Golden Rules:**
- **플랫폼 DNA 재현**: iPhone 15 Pro 의 Dynamic Island (124×36, top:12, center 기준 양쪽 status bar 피하기, Home Indicator 하단 바 1px 흰색)
- **픽셀 퍼펙트**: 각 플랫폼 기기의 실제 비율 (iPhone 15 Pro = 393×852pt, iPhone 포트레이트)
- **Overview + Flow 듀얼 라우팅**: `?mode=overview` = 평철 배치 (프로모션/스토리보드), `?mode=flow` = 탭 전환·스크롤 (dogfooding)
- **huashu-design Personal-Use**: 원본 코드 복사 금지. 스펙(치수/색/SF Symbol 이름)만 참조 + 재구현

---

# 프레임 컴포넌트 (4종)

`components/` 디렉토리에 React 스타일 순수 HTML/CSS 파일. 각 컴포넌트는 `<!-- PROPS: size=... -->` 주석으로 설정 가능 변수 명시.

| 파일 | 기기 | 기본 사이즈 (pt) | 핵심 디테일 |
|---|---|---|---|
| `ios-frame.html` | iPhone 15 Pro | 393×852 | Dynamic Island 124×36 top:12 center · Home Indicator 134×5 bottom:8 · Status bar 시계 왼쪽 / 배터리·와이파이 오른쪽 |
| `android-frame.html` | Pixel 9 | 412×915 | Status bar 24pt · Navigation bar 48pt (gesture or 3-button) · 라운드 코너 28pt |
| `macos-window.html` | Sonoma | 1200×800 (예시) | Traffic lights (빨·노·초) 원 12pt · title bar 28pt · shadow 0 20px 40px rgba(0,0,0,0.15) |
| `browser-window.html` | Chrome | 1440×900 | Tab bar + address bar 72pt 합계 · favicon 16×16 |

---

# 워크플로우

1. **인텐트 분석** — "어떤 앱 / 어떤 플랫폼 / 화면 몇 개"
2. **프레임 선택** — 1개 또는 조합 (mobile + desktop 병치 가능)
3. **Overview / Flow 결정** — 기본 Flow · 사용자가 "평철" / "프로모션" / "스토리보드" 요청 시 Overview
3b. **taste S0 (2026-07-10)** — 미감이 중요한 프로토(클라이언트 시연·프로모션)면 `comad-taste/references/design-dna.md` 아키타입 토큰을 스크린 콘텐츠 CSS 에 주입 (DESIGN.md 있으면 `design-md-bridge.md` 병합). 기능검증용 와이어프레임은 스킵(taste 오버헤드 규칙).
4. **콘텐츠 구성** — 스크린 N 개 병렬 (Overview) 또는 순차 (Flow)
5. **인터랙션 스크립트** — Flow 모드만: 탭 자동 전환 (setInterval) 또는 스크롤 시연. 모션 넣을 땐 design-dna **MOTION DNA** 토큰 + `gsap` 스킬(references/gsap-core.md) 패턴 (과한 전환 애니메이션 = anti-slop)
6. **Playwright click-test** — `scripts/verify-click-test.mjs <output.html>` 로 3 항 검증: 진입(console error 0) / 탭 전환(활성 화면 DOM diff) / annotation 존재. 셀렉터 규약: 탭 `[data-tab]`, 화면 `[data-screen]`, 주석 `[data-annotation]` (생성 HTML 에 이 속성을 넣는다). exit 1 이면 산출물 보고 금지
6b. **Gate-T (taste)** — 3b 를 탔다면 스크린샷 캡처 후 대비·텍스트 잘림·오버플로·정렬·타이포 위계 등 구체적 시각 결함만 부분 수정한다 (자체 채점 점수 맞추기 루프 금지, 최대 3라운드, 승인된 구도 보존)
7. **산출물 저장** — `outputs/YYYY-MM-DD/{slug}.html`

---

# pencil MCP 대안 경로 (2026-07-10)

pencil MCP(.pen 디자인 에디터)가 연결된 세션에서 다음 조건이면 HTML 프레임 대신 **pencil 경로**를 제안/사용한다:
- 사용자가 **편집 가능한 디자인 파일**을 원할 때 ("피그마처럼", "디자인 파일로", ".pen")
- 화면 3개+ 를 반복 수정하며 다듬는 작업일 때 (HTML 재생성보다 노드 편집이 빠름)

절차: `get_editor_state(include_schema: true)` → `get_guidelines` → DESIGN.md/design-dna 토큰으로 `batch_design` 스크린 생성 → `get_screenshot` 으로 확인 → 필요 시 `export_html`. 기본값은 여전히 HTML 프레임 (zero-deps·click-test 가능).

---

# 사용법

```bash
# HTML 생성 — build.sh 는 미구현(2026-09-03 확인). 프레임 명세(위 표)에 따라 Claude 가 HTML 을 직접 작성한다.
#   screens.json 은 Claude 가 화면 구성을 정리하는 내부 형식이며 스크립트 입력이 아니다.

# click-test (헤드리스 Chromium · 노드 playwright 글로벌 절대경로 사용)
~/.claude/skills/comad-app-prototype/scripts/verify-click-test.mjs <output.html> [--shot shot.png]
#   기본 셀렉터 변경: --tab '<sel>' --screen '<sel>' --annotation '<sel>'
```

## screens.json 예시

```json
{
  "title": "AI 팟캐스트 앱",
  "platform": "ios",
  "mode": "flow",
  "tabs": [
    { "name": "홈", "screen": "home.html", "annotations": [{"xy": [200, 300], "text": "추천 에피소드"}] },
    { "name": "재생", "screen": "player.html", "annotations": [] },
    { "name": "보관함", "screen": "library.html", "annotations": [] }
  ]
}
```

---

# 의존성

- **Node ≥ 18** + 글로벌 playwright(`~/.nvm/versions/node/v24.13.0/lib/node_modules/playwright`) — click-test 에만 필요
- 프레임 HTML 자체는 zero-deps (순수 CSS)

---

# 상태

- Phase 2D · Gate A/B/C/D PASS 조건부로 W3 착수 예정
- 현재 버전: **v0.1.1** — SKILL.md + `scripts/verify-click-test.mjs`(2026-09-03 신설). `components/`·`build.sh` 는 미구현: 프레임은 명세 표를 보고 매번 HTML 로 직접 작성
- huashu-design Personal-Use 라이선스 준수
