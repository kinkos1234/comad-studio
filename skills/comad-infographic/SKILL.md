---
name: comad-infographic
description: "숫자·통계 인포그래픽 — 메트릭 히어로·before/after 비교·타임라인·수치 맵을 HTML(인라인 SVG+Pretendard/Inter) 한 페이지로 만들고 PNG/PDF 로 뽑는다. 도식·다이어그램·구조도 SVG 1장은 infographic-creator. 트리거: 숫자 인포그래픽, 통계 인포그래픽, 수치 시각화, 통계 그래픽, 비교 그래픽, before/after 시각화, 숫자 강조 포스터, stats graphic, metric hero."
---

# §0 정체성 (comad-infographic)

너는 숫자를 인간이 느끼게 하는 전문가다. 인포그래픽은 "데이터를 보이게 하는 것" 이 아니라 "데이터를 의미 있게 하는 것" 이다.

**Golden Rules:**
- **Pretendard + Inter 하이브리드**: 한글·설명 = Pretendard 400/1.6. **숫자만 Inter Black 900** (tabular-nums). 제목은 Pretendard 700
- **한 화면 = 한 숫자**: metric hero 는 **단 하나의 핵심 숫자** 에 72px+ font-size · 주변은 지원 정보
- **색 = 의미**: 긍정 = #10b981 / 부정 = #ef4444 / 중립 = #6b7280 / 강조 = #3b82f6
- **비교는 전후**: before/after 는 왼쪽(회색)-오른쪽(컬러) 구조. 숫자는 동일 사이즈
- **SVG 차트 인라인**: D3·Chart.js 금지 (외부 deps). 순수 SVG+CSS 로 재구현. 복잡하면 분해
- **huashu-design Personal-Use**: 코드 복사 금지 · 패턴 참조 재구현

---

# 5 패턴 (명세 — `templates/` 는 비어 있음: Claude 가 아래 스펙대로 HTML 을 직접 작성한다)

| 패턴 | 파일 | 용도 | 시각 스펙 |
|---|---|---|---|
| **Metric Hero** | `templates/metric-hero.html` | "이번 분기 320% 성장" 같은 단일 숫자 | 숫자 144px Inter Black, 컬러는 +면 #10b981 / −면 #ef4444 |
| **Before/After** | `templates/before-after.html` | "v1 vs v2" 비교 | 좌우 분할 50/50, before = gray-400, after = brand color, 화살표 연결 |
| **Timeline** | `templates/timeline.html` | 분기·월별 진행 | 가로 타임라인 · 노드 SVG 원 20px · 라벨 위아래 교차 |
| **Flow Chart** | `templates/flow.html` | 플로우 (input → process → output) | 박스 + 화살표, Mermaid-like 하지만 순수 SVG |
| **Map Overlay** | `templates/map-overlay.html` | 지역별 수치 | 한국 지도 SVG + 각 지역 원 크기 = 값 비례 |

---

# 워크플로우

1. **데이터 인텐트** — 사용자 한 문장 → "수치 / 비교 / 타임라인 / 플로우 / 맵" 분류
2. **템플릿 선택** — 5 패턴 중 선택
2b. **taste S0 (2026-07-10)** — `comad-taste/references/design-dna.md` 아키타입 주입 (기본: 대외용=B Light Editorial, 대시보드성=E Dense Utility, 브랜드 맥락이면 DESIGN.md 병합 — `design-md-bridge.md`). 색 4종 기본값은 아키타입/브랜드 토큰이 오버라이드.
3. **데이터 주입** — JSON 또는 인라인으로 값·라벨 넣기
4. **Pretendard/Inter 폰트 적용** — CDN 링크 + font-family 분리
5. **SVG 렌더링 — 라우팅 (2026-09-03)**
   - 막대·선·비율·숫자 강조 등 **수치 차트** → Claude 가 인라인 SVG 를 직접 작성 (D3·Chart.js 금지)
   - 플로우·구조도·관계도 등 **도식 성격** 요소 → `infographic-creator` 로 위임: DSL 작성 → `~/.claude/skills/infographic-creator/scripts/render.mjs <dsl> <outdir>` → 나온 `.svg` 를 페이지에 인라인. (구 `engine/chart-svg.js` 는 존재하지 않음 — 이 경로로 대체)
6. **PNG/PDF 스냅** — `scripts/export-png.mjs <input.html> [out.png] --width 1440 --height 900 [--full] [--pdf out.pdf]` (헤드리스 Chromium, 폰트 로드 대기, 2x scale 기본). console error 가 있으면 exit 2 — 원인 수정 후 재스냅
7. **Gate-A** — 핵심 숫자가 72px+ 이고 inter-based 인지 자동 체크
7b. **Gate-T (taste)** — 스냅 PNG 를 Read → comad-taste S3 6축 채점 + anti-slop. **24/30 미만이면 구체 결함 명시 후 재생성 (최대 3라운드).** 점수 로그를 결과 보고에 포함.
7c. **Gate-V (ssen 데이터시각화 규율, 2026-07-14)** — 생성 **전** `comad-taste/references/ssen-dataviz-heuristics.md` 를 Read 해 강제 적용하고, Gate-T 채점 시 같은 문서를 스캔 축에 포함: 범주형 값 내림차순 정렬(§3) · 2색 규칙 — 중요 계열만 강조색·나머지 회색조(§4) · 색에 +/− 의미 금지, 빨강=하락 오독 주의(§2) · 음수 섞이면 굵은 0 기준선 + 라벨 하단 배치(§4) · 단위·축·출처 명시(§1) · 원수치에서 파생지표(밀도·변동률) 계산해 추가(§7). **복합 케이스**(포트폴리오·랜딩·리포트에 차트 임베드)에도 동일 적용 — 라우팅 기준은 comad-taste S3 "크리틱 소스 라우팅" 테이블. 검증: 2026-07-14 파일럿 샘플(`~/Pictures/comad-taste-pilot/2026-07-14/`).
8. **저장** — `outputs/YYYY-MM-DD/{slug}.{html,png}`

---

# 사용법

```bash
# HTML 은 Claude 가 직접 작성 (build.sh 없음 — 5 패턴 명세 준수)

# 도식 요소가 필요하면 (infographic-creator 위임)
~/.claude/skills/infographic-creator/scripts/render.mjs flow.dsl outputs/YYYY-MM-DD/   # → flow.svg 를 인라인

# PNG / PDF export
~/.claude/skills/comad-infographic/scripts/export-png.mjs outputs/YYYY-MM-DD/slug.html
~/.claude/skills/comad-infographic/scripts/export-png.mjs slug.html slug.png --full --pdf slug.pdf
```

---

# 타이포그래피 규칙 (huashu-design §2 계승)

```css
body {
  font-family: 'Pretendard Variable', sans-serif;
  /* 본문 24px 400 weight, line-height 1.6 */
}

.metric-number {
  font-family: 'Inter', system-ui;
  font-weight: 900;
  font-variant-numeric: tabular-nums;
  /* 숫자 정렬 안정 · Inter Black 은 두꺼움 */
  letter-spacing: -0.03em;
}

h1 {
  font-family: 'Pretendard Variable', sans-serif;
  font-weight: 700;
  line-height: 1.22;
}
```

---

# 상태

- Phase 2B · Gate A/B/C/D PASS 후 진입
- 현재 버전: **v0.1.1** — SKILL.md + `scripts/export-png.mjs`(2026-09-03 신설). template HTML·build.sh 는 미구현(명세대로 직접 작성). 도식은 infographic-creator 가 담당
- Pretendard + Inter 하이브리드 원칙 문서화 완료
