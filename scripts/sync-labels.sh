#!/usr/bin/env bash
# CAU-GAIL 표준 라벨을 레포에 적용합니다.
#
# 사용법:
#   scripts/sync-labels.sh <레포>            # 예: .github  또는  CAU-GAIL/.github
#   scripts/sync-labels.sh <레포> --prune    # 표준에 없는 라벨은 삭제 (주의: 이슈에서 떼어짐)
#   scripts/sync-labels.sh <레포> --dry-run  # 실행할 명령만 출력
#
# 레포 이름에 '/' 가 없으면 CAU-GAIL/ 를 붙입니다.
# gh label create --force 는 같은 이름이 있으면 색상·설명을 덮어쓰므로 여러 번 실행해도 안전합니다.
set -euo pipefail

ORG="${GAIL_ORG:-CAU-GAIL}"

if [[ $# -lt 1 ]]; then
  sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'
  exit 1
fi

REPO="$1"; shift
[[ "$REPO" == */* ]] || REPO="$ORG/$REPO"

PRUNE=0; DRY=0
for arg in "$@"; do
  case "$arg" in
    --prune) PRUNE=1 ;;
    --dry-run) DRY=1 ;;
    *) echo "알 수 없는 옵션: $arg" >&2; exit 1 ;;
  esac
done

# 이름|색상|설명
# 색상 규칙: 그룹마다 한 계열
#   type:     구분이 잘 되는 중간 채도 (bug 는 빨강)
#   priority: 빨강 → 주황 → 노랑 (높을수록 진함)
#   status:   회색·보라 (진행 상태)
#   area:     파랑·청록 계열
LABELS=(
  "type:bug|D73A4A|버그 리포트"
  "type:feature|1D76DB|새 기능 / 개선"
  "type:experiment|8250DF|실험 계획·결과"
  "type:hardware|E36209|하드웨어 설치·캘리브레이션"
  "type:docs|0E8A16|문서"
  "type:blog|BF3989|블로그 글"

  "priority:high|B60205|우선순위 높음"
  "priority:medium|FBCA04|우선순위 보통"
  "priority:low|FEF2C0|우선순위 낮음"

  "status:blocked|5A5A5A|다른 작업·장비 때문에 진행 불가"
  "status:needs-review|C5DEF5|리뷰 필요"

  "area:robot-arm|006B75|로봇 팔 (PiPER 등)"
  "area:vision|0075CA|카메라·비전"
  "area:vlm|5319E7|Vision-Language(-Action) 모델"
  "area:3dgs|0E7490|3D Gaussian Splatting"
)

run() {
  if [[ $DRY -eq 1 ]]; then printf '[dry-run] %q ' "$@"; echo; else "$@"; fi
}

echo "▶ $REPO 에 라벨 ${#LABELS[@]}개 적용"
declare -A WANT=()
for entry in "${LABELS[@]}"; do
  IFS='|' read -r name color desc <<<"$entry"
  WANT["$name"]=1
  run gh label create "$name" --repo "$REPO" --color "$color" --description "$desc" --force
done

if [[ $PRUNE -eq 1 ]]; then
  echo "▶ 표준에 없는 라벨 삭제"
  while IFS= read -r name; do
    [[ -z "$name" || -n "${WANT[$name]:-}" ]] && continue
    run gh label delete "$name" --repo "$REPO" --yes
  done < <(gh label list --repo "$REPO" --limit 500 --json name --jq '.[].name')
fi

echo "✔ 완료: https://github.com/$REPO/labels"
