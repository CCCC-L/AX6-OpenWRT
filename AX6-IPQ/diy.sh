#!/bin/bash
# ============================================================
# AX6 精简版 diy.sh（空操作）
# - 主题 argon 直接用 feeds 自带的 luci-theme-argon（immortalwrt/luci，3.2.0 已内置 argon-config）
# - uu加速器 / openlist2 不打进固件，刷完按原来的方式手动装 ipk
# - 不再拉取 easytier / socat / passwall / frp 等任何第三方源
# 用法：覆盖 AX6-IPQ/diy.sh（build-AX6-NSS.yml 保持 fightroad 原样）
# ============================================================

# 如需以后再把 uu / openlist2 烘进固件，可参考（当前全部注释，不会执行）：
# function git_sparse_clone() {
#   branch="$1" repourl="$2" && shift 2
#   git clone --depth=1 -b "$branch" --single-branch --filter=blob:none --sparse "$repourl"
#   repodir=$(echo "$repourl" | awk -F '/' '{print $(NF)}')
#   cd "$repodir" || exit 1
#   git sparse-checkout init --no-cone
#   git sparse-checkout set "$@"
#   mv -f "$@" ../package/
#   cd .. && rm -rf "$repodir"
# }
# # openlist2
# git_sparse_clone main https://github.com/sbwml/luci-app-openlist2 openlist2
# git_sparse_clone main https://github.com/sbwml/luci-app-openlist2 luci-app-openlist2
# # uu加速器
# git_sparse_clone master https://github.com/coolsnowwolf/packages net/uugamebooster
# git clone --depth 1 https://github.com/kiddin9/luci-app-uugamebooster package/luci-app-uugamebooster
# sed -i 's#^include \.\./\.\./luci\.mk#include $(TOPDIR)/feeds/luci/luci.mk#' package/luci-app-uugamebooster/Makefile
# 并在 .config 里补回：
#   CONFIG_PACKAGE_uugamebooster=y / luci-app-uugamebooster=y / luci-i18n-uugamebooster-zh-cn=y
#   CONFIG_PACKAGE_openlist2=y / luci-app-openlist2=y / luci-i18n-openlist2-zh-cn=y

# ------------------------------------------------------------
# 默认 LAN IP：192.168.1.1 -> 192.168.2.1
# 改的是 base-files 里的 config_generate（首次启动生成 /etc/config/network 用）
# ------------------------------------------------------------
CONFIG_GEN="package/base-files/files/bin/config_generate"
if [ -f "$CONFIG_GEN" ]; then
  sed -i 's/192\.168\.1\.1/192.168.2.1/g' "$CONFIG_GEN"
  if grep -q '192\.168\.2\.1' "$CONFIG_GEN" && ! grep -q '192\.168\.1\.1' "$CONFIG_GEN"; then
    echo "lan ip: 192.168.1.1 -> 192.168.2.1 OK"
  else
    echo "ERROR: lan ip patch failed in $CONFIG_GEN" >&2
    exit 1
  fi
else
  echo "ERROR: $CONFIG_GEN not found" >&2
  exit 1
fi

echo "diy.sh done: no extra packages; lan ip -> 192.168.2.1 (argon from feeds; uu/openlist2 installed after flashing)"
