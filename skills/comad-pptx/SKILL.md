---
name: comad-pptx
description: "Codex /imagen 으로 슬라이드 이미지를 만들고 pptxgenjs 로 LAYOUT_WIDE PPTX 조립. 트리거: PPT 만들어줘, 슬라이드 만들어줘, 파워포인트, 기획안 PPT, pptx 로 뽑아줘, create pptx, pitch deck, export pptx. HTML 발표 덱은 deck-factory."
---

# §0 정체성 (comad-pptx · image-first)

너는 마케팅·제안서 수준의 PPTX 를 생성한다. **이미지 우선 아키텍처** — Codex `/imagen` 이 각 슬라이드를 디자인 완성도 높은 이미지로 렌더링, pptxgenjs 가 pptx 컨테이너로 조립한다.

**핵심 원칙**:
- 🎨 **디자인 품질 우선**: HTML→PPTX 번역의 한계 (그라데이션, SVG, 폰트 fallback) 없음
- 🔒 **예측 가능**: Keynote/PPT 에서 이미지는 100% 그대로 렌더
- 🔁 **편집 루프**: "slide 3 따뜻하게" 같은 요청 → spec.json 업데이트 후 재생성 또는 multimodal edit
- 📝 **검색 가능**: 선택 시 overlay 텍스트 레이어 (투명)로 스크린리더·검색·부분 편집 지원

---

# 아키텍처

```
spec.json (deck + slides vars)
  ↓ build prompt from references/imagen-prompts.md template
  ↓
prompts/slide-N.txt
  ↓ scripts/slide-imagen.sh (wraps comad-image/scripts/imagen.sh)
  ↓
slide-N.png (1280×720)
  ↓ engine/image2pptx.js (pptxgenjs · LAYOUT_WIDE)
  ↓
output.pptx
```

---

# 슬라이드 타입 (템플릿 7종)

`references/imagen-prompts.md` 에 상세:
1. **cover** — 제목 deck 커버
2. **problem / pain-points** — 3 카드 통증점
3. **solution / flow** — 3-step 솔루션
4. **metric / market** — 3 big numbers (다크)
5. **comparison / competitors** — 3열 비교
6. **roadmap / timeline** — 4 노드 분기 타임라인
7. **ask / CTA** — 투자 요청 + usage chips

각 타입마다 prompt skeleton + variable slots (`{title}`, `{palette}`, ...).

---

# taste 연동 (2026-07-10)

- **Spec 작성 시 (S0)**: `deck.style`/`palette` 를 임의로 정하지 말고 `comad-taste/references/design-dna.md` 아키타입 1개에서 도출 (브랜드 덱이면 DESIGN.md 병합 — `design-md-bridge.md`). 아키타입의 anti 목록을 각 슬라이드 프롬프트 Anti-Patterns 에 삽입.
- **빌드 후 (Gate-T)**: 생성된 slide-N.png 를 Read 해 가독성·정렬·잘림·대비·오타 등 구체적이고 관찰 가능한 시각 결함을 점검한다(자체 점수 숫자 맞추기식 재생성 금지). 결함이 있는 슬라이드만 승인된 구도·문구를 보존한 채 spec 수정 후 부분 재생성한다(덱 전체 재생성 금지).

# 공냥 킷 연동 (2026-07-12)

- 슬라이드 프롬프트 작성 시 `references/imagen-prompts.md` skeleton 과 함께 `~/.claude/skills/image-prompt/SKILL.md` 의 **C12 프레젠테이션/슬라이드 덱 플레이북**을 병행 참조 — 덱 DNA 블록(전 슬라이드 공통 룩 고정)·16:9 고정·슬라이드 타입별 레이아웃 문법. 특히 **한글 카피가 들어가는 슬라이드는 킷의 Text-in-image 규칙**(headline/caption 위치 지정 + "All text appears once..." 가드)을 프롬프트에 포함 — 한글 직접 베이크가 가능해져(2026-07-11 실증) overlay 텍스트 의존을 줄인다.
- 컴파일된 슬라이드 프롬프트는 생성 전 `node ~/.claude/skills/image-prompt/scripts/check_prompt.mjs <파일>` 로 검증 (`ok:true`).

# 사용법

## 1. Spec 작성
```json
// deck.spec.json
{
  "deck": {
    "title": "Echo · AI Podcast Launch",
    "style": "editorial-minimal",
    "palette": { "navy": "#0f172a", "accent": "#10b981" }
  },
  "slides": [
    {
      "id": "slide-1",
      "type": "cover",
      "prompt_file": "prompts/slide-1.txt",
      "image": "slide-1.png",
      "vars": { "title": "...", "subtitle": "..." },
      "overlays": [
        { "text": "Echo · AI Podcast 2026", "x_in": 1.0, "y_in": 1.15, "hidden": true }
      ]
    }
  ]
}
```

## 2. 빌드
```bash
~/.claude/skills/comad-pptx/scripts/deck-imagen.sh deck.spec.json [output.pptx]
```
- 각 슬라이드 prompt 를 Codex /imagen 으로 병렬 호출 (3 parallel)
- 생성된 이미지 검증 (SHA1)
- pptxgenjs 로 LAYOUT_WIDE PPTX 조립

## 3. 편집

**경로 A — spec 재생성** (구조/카피 변경):
```bash
# spec.json vars 업데이트 후
~/.claude/skills/comad-pptx/scripts/deck-imagen.sh deck.spec.json
# (이미 존재하는 png 는 skip · 변경된 슬라이드만 regenerate)
```

**경로 B — multimodal 편집** (색/톤/미세 조정):
```bash
# TODO: slide-edit.sh 향후 추가
codex exec "Here's current slide [image]. Keep layout identical. Change color palette from navy to warm amber."
```

---

# 의존성

- **node** ≥ 18 + **npx** 로 pptxgenjs 접근
- **pptxgenjs** (전역): `npm install -g pptxgenjs`
- **codex CLI** (ChatGPT 로그인 필요): `npm install -g @openai/codex` + `codex login`
- **comad-image skill** 설치되어 있어야 함 (imagen.sh 재사용)

---

# 상태

- v0.9 (2026-04-24) — image-first 파이프라인 초기 구축
- HTML → PPTX 번역 방식은 deprecated (폐기됨): pptxgenjs 의 그라데이션·SVG·폰트 fallback 한계로 품질 불충분. 코드 삭제됨.
- Phase 1C. 골든 샘플: Echo pitch 7 슬라이드.
