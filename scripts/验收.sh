#!/usr/bin/env bash
# 验收.sh —— 提测/提生产前的机器闸门
#
# 为什么存在：2026-09-17 glb_site 提生产漏掉需求。根因是"这个需求的全部改动"
# 在 git 里没有唯一容器，只能凭记忆拼，而记忆会被上下文压缩蒸发。
# 这个脚本不依赖任何人的记忆——它只读 spec.md 的 scope 块和 git 的实际状态。
#
# 用法：
#   bash workflow/scripts/验收.sh <requirement-slug> [--vs origin/newtest]
#   例：bash workflow/scripts/验收.sh ai-rss --vs origin/newtest
#
# 输出：中文 ✅/❌ 清单。只要有 ❌ 就退出码非 0。
#
# ★ 故意用 bash 不用 zsh：zsh 不做单词分割，for 循环会静默只跑一次（2026-09-18 踩过）。
# ★ 故意不把用户声明的 paths 交给 git pathspec：git pathspec 里 [lang] 是字符类，
#    'app/[lang]/x/*' 恒匹配 0 个文件、diff 恒为空，看着像"已对齐"（2026-09-18 真实误报）。
#    所以这里自己把 paths 转成正则，并且每条都做"分母检查"证明它真的命中过文件。

# 不用 set -u：macOS 自带 bash 3.2，空数组展开 ${a[@]} 在 set -u 下会直接报错
set -o pipefail

WORKSPACE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SLUG="${1:-}"
VS_BRANCH=""
[ "${2:-}" = "--vs" ] && VS_BRANCH="${3:-}"

if [ -z "$SLUG" ]; then
  echo "用法: bash workflow/scripts/验收.sh <requirement-slug> [--vs origin/newtest]"
  exit 2
fi

SPEC="$WORKSPACE_ROOT/workflow/docs/requirements/$SLUG/spec.md"
FAIL=0
ok()   { echo "✅ $1"; }
bad()  { echo "❌ $1"; FAIL=1; }
warn() { echo "⚠️  $1"; }
head2(){ echo; echo "── $1 ──"; }

echo "════════ 需求验收：$SLUG ════════"

# ---------- 0. spec.md 必须存在，且带 scope 块 ----------
head2 "0. 需求主文件"
if [ ! -f "$SPEC" ]; then
  bad "找不到 spec.md：$SPEC"
  echo "   ⇒ 按 CLAUDE.md 铁律10，一个需求必须有唯一容器。先补 spec.md 再提测/提生产。"
  exit 1
fi
ok "spec.md 存在：workflow/docs/requirements/$SLUG/spec.md"

REPO=$(sed -n 's/^[[:space:]]*repo:[[:space:]]*\([^ #]*\).*/\1/p'         "$SPEC" | head -1)
BRANCH=$(sed -n 's/^[[:space:]]*branch:[[:space:]]*\([^ #]*\).*/\1/p'     "$SPEC" | head -1)
BASELINE=$(sed -n 's/^[[:space:]]*baseline:[[:space:]]*\([^ #]*\).*/\1/p' "$SPEC" | head -1)
# paths: 取 scope.paths 下所有 - "xxx" 行
# ★ 不用 mapfile：macOS 自带 bash 3.2 没有这个内建命令（2026-09-18 实测报 command not found）
yaml_list() {  # $1 = 键名，取该键下所有 - "xxx" 行
  awk -v key="$1" '
    $0 ~ "^[[:space:]]*"key":"      {f=1;next}
    f && /^[[:space:]]*-[[:space:]]*/{gsub(/^[[:space:]]*-[[:space:]]*/,"");gsub(/[[:space:]]*#.*$/,"");gsub(/^"|"$/,"");print;next}
    f && !/^[[:space:]]*-/          {f=0}
  ' "$SPEC"
}
PATHS=()
while IFS= read -r line; do [ -n "$line" ] && PATHS+=("$line"); done < <(yaml_list paths)
# ★共用文件单列：locale 这类全站共用的 JSON 按"文件是否相同"比恒为不同（2026-09-18 实测双向差 712/1056 行），
#   只能按"我加的 key 在不在对面"比。它们算在声明范围内（第4节），但第5节走 key 级比对。
SHARED=()
while IFS= read -r line; do [ -n "$line" ] && SHARED+=("$line"); done < <(yaml_list shared_paths)

[ -n "$REPO" ]     && ok "repo = $REPO"         || bad "spec.md 的 scope 块缺 repo"
[ -n "$BRANCH" ]   && ok "branch = $BRANCH"     || bad "spec.md 的 scope 块缺 branch"
[ -n "$BASELINE" ] && ok "baseline = $BASELINE" || bad "spec.md 的 scope 块缺 baseline"
[ "${#PATHS[@]}" -gt 0 ] && ok "路径范围声明 ${#PATHS[@]} 条" || bad "spec.md 的 scope 块缺 paths（没有它就挡不住"不问就扩大范围")"
[ $FAIL -eq 1 ] && exit 1

REPO_DIR="$WORKSPACE_ROOT/workflow/$REPO"
[ -d "$REPO_DIR/.git" ] || { bad "代码仓不存在：$REPO_DIR"; exit 1; }
cd "$REPO_DIR" || exit 1

# ---------- 1. "最新"永远指远端 ----------
head2 "1. 拉取远端（"最新"指远端，不指本地）"
if git fetch --all --prune --quiet 2>/dev/null; then
  ok "git fetch --all --prune 成功"
else
  bad "git fetch 失败——后面所有关于"最新/基线"的结论都不算数"
fi

for ref in "$BASELINE" "origin/$BRANCH"; do
  if git rev-parse --verify --quiet "$ref" >/dev/null; then
    ok "$ref = $(git log -1 --format='%h  %ad  %s' --date=short "$ref" | cut -c1-90)"
  else
    bad "远端没有 $ref"
  fi
done

# ---------- 2. 一个需求一条分支 ----------
head2 "2. 分支唯一性（一个需求 = 一条分支）"
KEY=$(echo "$SLUG" | tr -d '-' )
CNT=$(git branch -r | grep -iE "${SLUG}|${KEY}" | grep -v 'HEAD' | wc -l | tr -d ' ')
if [ "$CNT" -le 1 ]; then
  ok "远端与本需求同名的分支 $CNT 条"
else
  bad "远端有 $CNT 条分支带本需求关键字——违反"一个需求一条分支"，内容会散落："
  git branch -r | grep -iE "${SLUG}|${KEY}" | grep -v 'HEAD' | sed 's/^/     /'
fi

# ---------- 3. 分母检查：每条 path 必须真的命中文件 ----------
head2 "3. 路径范围声明的分母检查（防"过滤器没命中"伪装成"没差异"）"
# glob → ERE：先把 ** 和 * 换成控制字符占位，再逐字符转义正则元字符，最后把占位还原。
# 不能先转义再还原——转义步骤不会碰 *，占位就找不回来了（2026-09-18 第一版就错在这）。
glob2ere() {
  local g="$1" tmp esc ch i out
  tmp=${g//\*\*/$'\002'}
  tmp=${tmp//\*/$'\001'}
  esc=""; i=0
  while [ $i -lt ${#tmp} ]; do
    ch=${tmp:$i:1}
    case "$ch" in
      []\[\(\)\{\}.^\$+?\|\\]) esc="$esc\\$ch" ;;
      *)                       esc="$esc$ch"   ;;
    esac
    i=$((i+1))
  done
  out=${esc//$'\002'/.*}
  out=${out//$'\001'/[^/]*}
  printf '^%s$' "$out"
}

REGEXES=()
SHARED_REGEXES=()
DENOM_OK=1
# ★不用命令替换回传正则：$(...) 是子 shell，里面的 DENOM_OK=0 会丢掉，
#   分母失败就会静默变成"通过"——正是这个脚本要防的那种病。改用全局 RX。
check_denom() {   # $1=glob $2=独占|共用 ；结果写进全局 RX
  local p="$1" n
  RX=$(glob2ere "$p")
  n=$(git ls-tree -r --name-only "origin/$BRANCH" | grep -cE "$RX" 2>/dev/null)
  [ -z "$n" ] && n=0
  if [ "$n" -gt 0 ]; then ok "[$2] $p → 命中 $n 个文件"
  else bad "[$2] $p → 命中 0 个文件！这条声明是死的，任何基于它的"无差异"结论都无效"; DENOM_OK=0; fi
}
for p in "${PATHS[@]}";  do [ -z "$p" ] && continue; check_denom "$p" 独占; REGEXES+=("$RX"); done
for p in "${SHARED[@]}"; do [ -z "$p" ] && continue; check_denom "$p" 共用; SHARED_REGEXES+=("$RX"); done

# ---------- 4. 范围外改动 ----------
head2 "4. 有没有改到声明范围之外的文件"
if [ "$DENOM_OK" -ne 1 ]; then
  bad "第 3 步分母没过——本节和第 5 节的结论一律作废，不输出。先修声明或修脚本。"
  echo
  echo "════════════════════════════════"
  echo "结论：❌ 有未通过项，见上面的 ❌。不要推、不要报"做完了"。"
  exit 1
fi
MB=$(git merge-base "$BASELINE" "origin/$BRANCH" 2>/dev/null)
if [ -z "$MB" ]; then
  bad "算不出 merge-base，跳过范围检查"
else
  echo "   （基于 merge-base $MB 比对，不用 git diff 直比——那会被"基线自己也在推进"污染）"
  OUT=$(mktemp); git diff --name-only "$MB" "origin/$BRANCH" > "$OUT"
  TOTAL=$(wc -l < "$OUT" | tr -d ' ')
  OUTSIDE=$(mktemp); cp "$OUT" "$OUTSIDE"
  for rx in "${REGEXES[@]}" "${SHARED_REGEXES[@]}"; do
    grep -vE "$rx" "$OUTSIDE" > "$OUTSIDE.tmp" 2>/dev/null; mv "$OUTSIDE.tmp" "$OUTSIDE"
  done
  NOUT=$(wc -l < "$OUTSIDE" | tr -d ' ')
  if [ "$NOUT" -eq 0 ]; then
    ok "本分支改了 $TOTAL 个文件，全部在声明范围内"
  else
    bad "改动了范围外的文件 $NOUT 个（共改 $TOTAL 个）—— 停下来问用户，别自己决定："
    sed 's/^/     /' "$OUTSIDE"
  fi
  rm -f "$OUT" "$OUTSIDE"
fi

# ---------- 5. 与测试分支对比（可选） ----------
if [ -n "$VS_BRANCH" ]; then
  head2 "5. 范围内 vs $VS_BRANCH（测试上有、我这条没有 = 提生产会漏）"
  if git rev-parse --verify --quiet "$VS_BRANCH" >/dev/null; then
    DIFFS=$(mktemp)
    git diff --name-only "origin/$BRANCH" "$VS_BRANCH" > "$DIFFS.all"
    : > "$DIFFS"
    for rx in "${REGEXES[@]}"; do grep -E "$rx" "$DIFFS.all" >> "$DIFFS" 2>/dev/null; done
    sort -u "$DIFFS" -o "$DIFFS"
    N=$(wc -l < "$DIFFS" | tr -d ' ')
    if [ "$N" -eq 0 ]; then
      ok "独占路径两边一致（分母已在第3步验证，这个"空"是真的空）"
    else
      warn "独占路径有 $N 个文件两边不同——逐个确认是"该带上生产的"还是"别人的需求"："
      sed 's/^/     /' "$DIFFS"
    fi

    # ---- 共用文件：按"我加的 key 在不在对面"比，不按文件比 ----
    if [ "${#SHARED_REGEXES[@]}" -gt 0 ]; then
      echo "   （共用文件按 key 比对：只问"我这条分支新增的行，对面有没有"）"
      SF=$(mktemp); : > "$SF"
      for rx in "${SHARED_REGEXES[@]}"; do
        git diff --name-only "$MB" "origin/$BRANCH" | grep -E "$rx" >> "$SF" 2>/dev/null
      done
      sort -u "$SF" -o "$SF"
      MISS=0; CHECKED=0
      VSFILE=$(mktemp)
      while IFS= read -r f; do
        [ -n "$f" ] || continue
        # ★先把对面那份落盘再 grep，不要 `git show | grep -q`：
        #   grep -q 命中后立刻退出 → git show 收到 SIGPIPE 退 141 → set -o pipefail 把整条管道判为失败
        #   ⇒ "命中"被读成"缺失"。2026-09-18 实测：154 行全部误报缺失，而手工核对全都在。
        git show "$VS_BRANCH:$f" > "$VSFILE" 2>/dev/null || : > "$VSFILE"
        while IFS= read -r addline; do
          key=$(printf '%s' "$addline" | sed -e 's/^+[[:space:]]*//' -e 's/[[:space:]]*$//')
          case "$key" in ''|'{'|'}'|'},'|'],'|']') continue ;; esac
          CHECKED=$((CHECKED+1))
          if ! grep -qF "$key" "$VSFILE"; then
            MISS=$((MISS+1)); echo "     ❗ $f 缺：$(printf '%s' "$key" | cut -c1-70)"
          fi
        done < <(git diff "$MB" "origin/$BRANCH" -- "$f" | grep '^+[^+]')
      done < "$SF"
      rm -f "$VSFILE"
      if [ "$CHECKED" -eq 0 ]; then
        warn "共用文件里没找到本分支新增的行——分母为 0，这个"一致"不算数"
      elif [ "$MISS" -eq 0 ]; then
        ok "共用文件：本分支新增的 $CHECKED 行，$VS_BRANCH 上全部存在"
      else
        bad "共用文件：本分支新增的 $CHECKED 行里，有 $MISS 行在 $VS_BRANCH 上缺失"
      fi
      rm -f "$SF"
    fi
    rm -f "$DIFFS" "$DIFFS.all"
  else
    bad "对比分支 $VS_BRANCH 不存在"
  fi
fi

# ---------- 6. 改动清单里还有多少"待做" ----------
head2 "6. spec.md 改动清单"
# ★只数表格行（以 | 开头），不数标题行——"### 2.2 待做 / 不做"这种标题会被误计（2026-09-18 踩到）
TODO=$(grep -c '^|.*待做' "$SPEC" 2>/dev/null || echo 0)
if [ "$TODO" -eq 0 ]; then
  ok "清单里没有"待做"条目"
else
  warn "清单里还有 $TODO 条"待做"——提生产前必须逐条说明：做了 / 不做及原因"
  grep -n '^|.*待做' "$SPEC" | cut -c1-120 | sed 's/^/     /'
fi

echo
echo "════════════════════════════════"
if [ $FAIL -eq 0 ]; then
  echo "结论：✅ 全部通过。"
else
  echo "结论：❌ 有未通过项，见上面的 ❌。不要推、不要报"做完了"。"
fi
exit $FAIL
