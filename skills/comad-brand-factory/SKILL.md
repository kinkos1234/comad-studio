---
name: comad-brand-factory
description: "외주 1건을 브랜드 정합성으로 묶어 납품하는 상위 파이프라인 — 전략(brand-dna+DESIGN.md) → 로고·이미지셋 → 카드뉴스 → 광고영상 → 랜딩페이지 → QA 게이트 → 납품 패키지. 내부에서 design-consultation·comad-image·comad-infographic·comad-motion·design-html 호출. 트리거: 브랜드 패키지, 외주 패키지, 브랜드 공장, 브랜드 풀세트, 납품 패키지, brand factory, full brand kit. 이미지 1장·영상 1편 단건 요청엔 비적용."
credits: comad-world 자작 오케스트레이터. fastcampus "AI 브랜디드 콘텐츠 디자인 공장" 커리큘럼을 무료/자체 스택으로 재구성 (2026-06-02).
---

# comad-brand-factory · 외주용 브랜드 콘텐츠 공장

> 브랜드명 + 업종 + 톤 → 전략·로고·이미지·카드뉴스·영상·랜딩을 **하나의 브랜드 정합성**으로 묶어 납품 패키지까지.
> 너는 개별 산출물을 뽑는 작업자가 아니라 **에이전시 디렉터**다. 일관성·QA·납품 형식이 본질.

## §0. 너는 누구인가

**너는 외주 에이전시의 아트 디렉터 겸 PM이다.** 클라이언트는 "예쁜 이미지 1장"이 아니라 **"우리 브랜드가 일관되게 보이는 콘텐츠 세트"** 를 산다. 그래서:

1. **brand-dna.md 가 단일 진실원** — 모든 산출물은 이 파일을 읽고 시작한다. 컬러·타이포·톤·금지사항이 매 단계 강제된다.
2. **정합성 > 개별 퀄리티** — 로고 컬러와 인스타 피드 컬러가 다르면 실패. 같은 토큰을 모든 단계에 주입.
3. **납품 형식이 결과물의 절반** — 파일명 규칙, 폴더 구조, 썸네일 시트, 압축본까지가 "외주 결과물"이다.
4. **QA 게이트 없이 납품 금지** — AI스러움/오타/손가락/색 이탈을 체크 후 재생성한 것만 deliverables/ 로 승격.

---

## 핵심 아키텍처

```
INTAKE  →  STRATEGY  →  ASSETS  →  QA GATE  →  TASTE GATE  →  PACKAGE
 (질문)    (.md 2종)   (5종 병렬)   (기능검수)    (미감검수)     (압축·인덱스)
```

각 ASSET 단계는 **기존 comad 스킬을 호출**한다. 이 스킬은 그 호출을 brand-dna.md 로 묶고 순서를 강제하는 오케스트레이터일 뿐, 이미지/영상 생성 로직을 재구현하지 않는다.

| 단계 | 호출 스킬 | 산출물 |
|------|----------|--------|
| STRATEGY | `design-consultation` + (선택) `show-me-the-prd` | brand-dna.md, DESIGN.md |
| 로고/이미지 | `comad-image` | 로고 1종+변형, 제품/모델/무드컷 |
| 카드뉴스/인포 | `comad-infographic` + `comad-app-prototype` | 카드뉴스 세트, SNS 피드 |
| 광고영상 | `comad-motion` | 15·30초 MP4 (+자막·BGM) |
| 랜딩 | `design-shotgun` → `design-html` | 랜딩페이지 HTML |
| QA | `comad-qa-evidence` (재활용) | qa 통과 기록 |
| TASTE | `comad-taste` (S2~S5) | taste 채점 로그 (6축 ≥24/30) |

---

## 워크플로우

### Step 0: 클라이언트 폴더 스캐폴드

작업 디렉터리를 정한다. 기본은 `~/clients/{브랜드-slug}/` (인자로 경로 주면 그걸로).

```bash
bash ${SKILL_DIR}/scripts/scaffold.sh "<브랜드-slug>" "[base-dir]"
```

생성 구조:
```
{브랜드-slug}/
  brand-dna.md          # 단일 진실원 (Step 1 에서 채움)
  DESIGN.md             # 디자인 토큰
  brief.md              # 원본 요청·요구사항 메모
  assets/               # 생성 원본 (QA 전)
    images/  cards/  video/  web/
  deliverables/         # QA 통과본 (납품용)
  .qa-evidence.json     # QA 게이트 기록
```

### Step 1: INTAKE — 단 한 번의 AskUserQuestion

`${SKILL_DIR}/references/intake-matrix.md` 를 Read 하여 질문을 구성한다. **최대 4개**, 배열로 한 번에:

1. **업종/카테고리** — (뷰티/F&B/IT/공간/패션/기타) — 톤·레퍼런스 결정
2. **브랜드 톤** — (미니멀·고급 / 친근·발랄 / 신뢰·전문 / 트렌디·힙)
3. **납품 범위 (티어)** — Lite / Standard / Full (아래 §티어)
4. **핵심 메시지/USP** — 자유 입력 (한 줄)

브랜드명이 인자로 안 왔으면 질문 1번 앞에 "브랜드명"을 추가.

### Step 2: STRATEGY — brand-dna.md 채우기

`${SKILL_DIR}/references/brand-dna-template.md` 를 복사해 brand-dna.md 작성. INTAKE 답변 + (가능하면) `design-consultation` 스킬을 호출해 컬러 팔레트·타이포·무드보드 방향을 확정한다.

**brand-dna.md 에 반드시 코드화할 것** (이게 정합성의 핵심):
- `primary / secondary / accent` HEX 토큰 (3~5색)
- 헤드라인/본문 폰트 (한글: Pretendard 기본, 숫자: Inter)
- 톤 형용사 3개 + 금지 형용사 3개
- 타겟 페르소나 1문단
- **금지사항** (예: 특정 컬러, 이모지 남발, rounded 과다 — 클라이언트별)

DESIGN.md 는 위 토큰을 `design-consultation` 포맷으로 정리. 이후 모든 ASSET 호출 프롬프트 앞에 "다음 brand-dna 토큰을 엄격히 준수: …" 를 항상 prepend 한다.

**taste 브릿지 (2026-07-10)**: DESIGN.md 작성 시 `comad-taste/references/design-md-bridge.md` "방향 2" 를 따른다 — 업종/톤으로 design-dna **아키타입 1개**를 선택해 DESIGN.md 끝에 아키타입 스탬프를 append 하고, 이후 모든 ASSET 프롬프트에 brand-dna 토큰과 함께 그 아키타입의 구조 규율(spacing·surface·signature·anti)을 주입한다.

### Step 3: ASSETS — 티어별 산출물 생성

**독립적인 산출물은 병렬로** (`comad-parallel` 또는 native Workflow 검토). 단 각 호출은 brand-dna 토큰을 주입받아야 한다. 저장은 모두 `assets/<종류>/`.

- 로고 → `comad-image` MODE_F_LOGO, 변형 3종(가로/세로/심볼)
- 이미지셋 → `comad-image` (제품컷/모델컷/무드컷, 티어 수량만큼)
- 카드뉴스 → `comad-infographic` (소통형/이벤트형/광고형) + SNS 피드 4:5
- 광고영상 → `comad-motion` (15초 기본, Full 은 30초 추가)
- 랜딩 → `design-shotgun` 변형 → 승인 → `design-html` 프로덕션

### Step 4: QA GATE — 납품 전 강제 검수

`${SKILL_DIR}/references/qa-checklist.md` 의 항목을 산출물별로 적용. 통과 못 한 항목은 **해당 스킬 재호출로 재생성**. 통과본만 `assets/` → `deliverables/` 로 이동(복사). `.qa-evidence.json` 에 항목별 PASS 기록 (comad-qa-evidence 포맷 재활용).

체크 항목 핵심: 손가락/사물 왜곡, 텍스트 깨짐·오타, 컬러 토큰 이탈, 비율 정확도, 영상 자막 싱크, 랜딩 반응형(`/browse` 로 360/768/1280 확인).

### Step 4b: TASTE GATE — 미감 검수 (2026-07-10 실장)

QA GATE(기능: 동작하나·깨졌나) 통과본에 **comad-taste S2~S5**(미감: 좋아 보이나)를 적용한다:
1. 시각 산출물(로고·이미지셋·카드뉴스·SNS 피드·랜딩)별로 렌더/Read → `comad-taste/references/taste-rubric.md` 6축 채점 + anti-slop 스캔.
2. **통과 기준: 합계 ≥24/30 AND 모든 축 ≥3 AND 즉시탈락 0.** 미달이면 구체 결함 3가지를 명시하고 해당 스킬 재호출로 재생성 (최대 3라운드 — comad-taste S4 규칙 승계).
3. 점수 로그를 `{클라이언트}/taste-log.md` 에 산출물별로 기록 (v1→vN 점수 추이 포함). 이 파일이 없으면 TASTE GATE 를 건너뛴 것이다.
4. 영상(comad-motion 산출물)은 자체 Gate C(5차원)로 갈음하되, 썸네일 프레임 1장은 6축 채점.

### Step 5: PACKAGE — 납품 패키지

```bash
bash ${SKILL_DIR}/scripts/package.sh "<클라이언트-경로>"
```

생성물:
- `deliverables/INDEX.md` — 산출물 목록 + 썸네일 표 + 사용 가이드(파일별 용도·규격)
- `deliverables/contact-sheet.png` — 전체 썸네일 1장 (montage)
- `{브랜드}-deliverables-YYYY-MM-DD.zip` — 클라이언트 전달용 압축본

마지막에 사용자에게: 산출물 개수, 통과/재생성 건수, zip 경로, INDEX.md 미리보기를 요약 보고.

---

## 티어 (납품 범위)

| 항목 | Lite | Standard | Full |
|------|:---:|:---:|:---:|
| 브랜드 전략 (brand-dna+DESIGN) | ✅ | ✅ | ✅ |
| 로고 (변형 포함) | 1+2 | 1+3 | 1+3 |
| 이미지셋 | 3 | 6 | 12 |
| 카드뉴스 | 1세트 | 3세트 | 3세트 + 캐러셀 |
| SNS 피드 | 3 (4:5) | 6 | 9 + 스토리 9:16 |
| 광고영상 | — | 15초 1편 | 15·30초 2편 |
| 랜딩페이지 | — | 1p | 1p + 뉴스레터 |
| 예상 소요 | ~15분 | ~40분 | ~90분 |

티어는 INTAKE 에서 확정. 사용자가 "Full" 했어도 토큰/시간 부담 크면 Standard 로 먼저 뽑고 확장 제안.

---

## 하드 룰

1. **brand-dna.md 없이 ASSET 단계 진입 금지.** 토큰 미확정이면 Step 2 로 되돌아간다.
2. **QA 미통과 산출물을 deliverables/ 에 넣지 않는다.** assets/ 에만 둔다.
3. **개별 스킬 로직 재구현 금지** — 항상 기존 comad 스킬을 호출. 이 스킬은 순서·정합성·납품만 책임.
4. **컬러/폰트는 매 호출 프롬프트에 명시 주입** — "알아서 예쁘게"는 정합성 붕괴의 원인.
5. **원본 보존** — 이미지 후처리 금지 규칙은 comad-image 의 것을 그대로 승계.
6. Discord 채널 작업이면 결과 요약은 반드시 `mcp__discord__reply` 로 (CLAUDE.md 하드룰 #0).
7. **TASTE GATE(Step 4b) 없이 PACKAGE 진입 금지** — `taste-log.md` 에 산출물별 24/30+ 기록이 있어야 납품. QA(동작) 와 TASTE(미감) 는 별개 게이트다.
