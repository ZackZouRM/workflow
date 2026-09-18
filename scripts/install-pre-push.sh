#!/usr/bin/env bash
# 把「只报告不拦截」的 pre-push 钩子装进一个代码仓。
#
#   bash workflow/scripts/install-pre-push.sh workflow/glb_site
#   bash workflow/scripts/install-pre-push.sh           # 不给参数 = 列出可装的仓
#
# 钩子本体在 pre-push.hook，这里只做两件事：替换绝对路径占位符、写进 .git/hooks/。
# 已有 pre-push 会被备份成 pre-push.bak-<时间戳>，不直接覆盖。
set -e
WORKSPACE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
TARGET="${1:-}"

if [ -z "$TARGET" ]; then
  echo "用法: bash workflow/scripts/install-pre-push.sh <仓目录>"
  echo "本工作区里的 git 仓："
  cd "$WORKSPACE_ROOT" && ls -d workflow/*/.git workflow/*/*/.git 2>/dev/null | sed 's#/\.git$##' | sed 's/^/  /'
  exit 2
fi

cd "$WORKSPACE_ROOT"
GITDIR="$TARGET/.git"
[ -d "$GITDIR" ] || { echo "❌ $TARGET 不是 git 仓（没有 .git 目录）"; exit 1; }

HOOK="$GITDIR/hooks/pre-push"
mkdir -p "$GITDIR/hooks"
if [ -f "$HOOK" ]; then
  BAK="$HOOK.bak-$(date +%Y%m%d-%H%M%S)"
  cp "$HOOK" "$BAK"
  echo "⚠️  已有 pre-push，备份到 $BAK"
fi

sed "s#__WORKSPACE_ROOT__#$WORKSPACE_ROOT#" "$WORKSPACE_ROOT/workflow/scripts/pre-push.hook" > "$HOOK"
chmod +x "$HOOK"
echo "✅ 已安装：$HOOK"
echo "   行为：每次 git push 跑一遍 验收.sh 并打印结果，**永远放行**。"
echo "   卸载：rm $HOOK"
