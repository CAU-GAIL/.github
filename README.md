# CAU-GAIL/.github

조직 전체에 공통으로 적용되는 설정 레포입니다.

| 경로 | 내용 |
|---|---|
| `.github/ISSUE_TEMPLATE/` | 이슈 폼 (버그 · 기능 제안 · 실험 · 하드웨어 셋업 · 블로그 글). 빈 이슈는 비활성화 |
| `.github/pull_request_template.md` | PR 템플릿 |
| `profile/README.md` | 조직 프로필 페이지 (https://github.com/CAU-GAIL) |
| `CONTRIBUTING.md` | 브랜치 · 커밋 · PR 규칙 |
| `scripts/sync-labels.sh` | 표준 라벨 동기화 스크립트 |

> 이슈/PR 템플릿은 **자기 `.github/ISSUE_TEMPLATE/` 폴더가 없는 레포**에 자동 적용됩니다.
> 레포에 자체 템플릿을 하나라도 두면 이 공통 템플릿은 그 레포에서 쓰이지 않습니다.

## 라벨

| 그룹 | 라벨 | 색 |
|---|---|---|
| type | `type:bug` `type:feature` `type:experiment` `type:hardware` `type:docs` `type:blog` | 서로 구분되는 색 (bug = 빨강) |
| priority | `priority:high` `priority:medium` `priority:low` | 빨강 → 노랑 → 연노랑 |
| status | `status:blocked` `status:needs-review` | 회색 / 연파랑 |
| area | `area:robot-arm` `area:vision` `area:vlm` `area:3dgs` | 파랑·청록 계열 |

이슈 폼은 `type:*` 라벨을 자동으로 붙입니다. **라벨이 그 레포에 존재해야** 붙으므로, 새 레포를 만들면 먼저 라벨을 동기화하세요.

### 다른 레포에 적용하기

필요한 것: `gh` CLI 로그인 (해당 레포 write 권한 이상).

```bash
git clone https://github.com/CAU-GAIL/.github.git cau-gail-dotgithub
cd cau-gail-dotgithub

# 1) 미리 보기 (아무것도 바꾸지 않음)
scripts/sync-labels.sh my-repo --dry-run

# 2) 적용 (CAU-GAIL/my-repo). 이미 있는 같은 이름 라벨은 색·설명만 갱신
scripts/sync-labels.sh my-repo

# 3) (선택) GitHub 기본 라벨(bug, enhancement ...) 등 표준에 없는 라벨 삭제
#    삭제된 라벨은 기존 이슈/PR 에서도 떼어지니 주의
scripts/sync-labels.sh my-repo --prune
```

조직의 모든 레포에 한 번에 적용:

```bash
gh repo list CAU-GAIL --limit 200 --json name --jq '.[].name' \
  | while read -r r; do scripts/sync-labels.sh "$r"; done
```

라벨을 추가·변경하려면 `scripts/sync-labels.sh` 의 `LABELS` 배열을 고친 뒤 PR 을 올리고, 합친 다음 위 명령으로 다시 동기화합니다.

> 새 레포의 기본 라벨을 바꾸고 싶다면 조직 설정 → Repository → Repository labels 에서 관리자가 설정할 수 있습니다 (이 레포에서는 조직 설정을 바꾸지 않았습니다).
