# 이커머스 제품컷 라이팅·구도 프리셋 (카테고리별)

> 출처: deep-research 2026-06-02 (high · 3-0 검증, 물리 기반 라이팅 도크트린). draph.art 제품촬영 가이드 + Shopify/Skylum/Pixelz 교차확인.
> comad-image MODE_C_OBJECT(제품) 으로 상세페이지용 제품컷 생성 시, 카테고리 감지 후 아래 프리셋을 프롬프트에 주입한다.
> `comad-brand-factory/references/ecommerce-detailpage-playbook.md` §C 와 동기화.

## 카테고리 → 라이팅/구도 프리셋

### 패션 — 면/니트 (soft)
- Lighting: soft diffused light, large softbox, low contrast
- Angle: side light 30–45° to reveal fabric weave/texture
- Prompt 힌트: "soft diffused studio light, 45-degree side lighting revealing cotton weave texture, gentle shadows"

### 패션 — 가죽/스티치 (hard+soft mix)
- Lighting: slightly harder key from side + soft fill front
- Angle: raking side light for grain & stitching
- Prompt 힌트: "directional side key light emphasizing leather grain and stitching, soft frontal fill, rich shadow detail"

### 전자·디지털 (반사 제어 핵심)
- Lighting: **NO direct/on-camera flash** — bounce off wall/ceiling for soft wraparound
- Angle: smartphone at 45° user-POV; close-ups of buttons/ports to show functionality
- Prompt 힌트: "bounced soft light off white surfaces, no harsh reflections on glossy screen, 45-degree hero angle, macro close-up of ports and buttons"

### 뷰티 — 투명 용기 (역광)
- Lighting: **backlighting** to glow the contents / liquid texture
- Prompt 힌트: "backlit translucent bottle, internal glow showing liquid texture, subtle rim/halo light, clean gradient background"

### 뷰티 — 불투명 제품 (표면 광택)
- Lighting: controlled surface highlight, gradient reflection on smooth surface
- Prompt 힌트: "soft elongated highlight on glossy opaque surface, premium reflection, dark-to-light gradient backdrop"

### 뷰티 — 색조 (립스틱·아이섀도)
- **발색 스와치 컷 필수**: 실제 발색/발림을 별도 컷으로. 색 정확도가 구매 오인 방지의 핵심.
- Prompt 힌트: "color swatch swipe on neutral surface showing true pigmentation and texture, accurate color reproduction, macro"

## 공통 가드
- comad-image 후처리 금지·SHA1 검증 규칙 그대로 승계 (재인코딩 시 색 정확도 훼손 → 뷰티에선 치명적).
- ⚖️ 효능을 암시하는 가짜 인증마크/before-after/수치 그래픽을 **이미지 안에 합성 생성 금지** — 화장품법·식품표시광고법 실증 의무 위반. (playbook §E)
- 상세페이지는 광고로 간주됨 — 실제 보유 인증·데이터만 시각화.
