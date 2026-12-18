#!/bin/bash
#
# 去除 233boy/sing-box 脚本中的推广信息、关注链接与节点备注前缀
#
# 用法:
#   bash debrand.sh                            # 在已安装的服务器上执行 (默认 /etc/sing-box/sh)
#   bash debrand.sh /etc/sing-box/sh           # 指定脚本目录
#   AUTHOR=seavey BUMP_VER=1 bash debrand.sh . # 在源码仓库里执行 (CI 用)
#
# 环境变量:
#   AUTHOR         重写脚本作者(即仓库地址), 留空则保持原样
#   BUMP_VER=1     is_sh_ver 补丁号 +1, 避免与上游 tag 冲突
#   REMARK_PREFIX  节点备注前缀, 默认留空 (即 233boy-tcp-1.2.3.4 -> tcp-1.2.3.4)
#   NO_BACKUP=1    不生成备份
#
# 注意: 执行 `sing-box update sh` 更新脚本后推广信息会回来, 重新执行本脚本即可.

set -eu

SH_DIR="${1:-/etc/sing-box/sh}"
AUTHOR="${AUTHOR:-}"
REMARK_PREFIX="${REMARK_PREFIX:-}"
BUMP_VER="${BUMP_VER:-}"
NO_BACKUP="${NO_BACKUP:-}"

[[ -d $SH_DIR/src ]] || {
    echo "错误: 找不到目录 $SH_DIR/src" >&2
    exit 1
}

# 仅在改动线上环境时做权限校验与备份
if [[ $SH_DIR == /etc/sing-box/sh ]]; then
    [[ $(id -u) -eq 0 ]] || {
        echo "错误: 请使用 root 用户执行." >&2
        exit 1
    }
    if [[ ! $NO_BACKUP ]]; then
        bak="$SH_DIR/.debrand-backup.$(date +%Y%m%d-%H%M%S)"
        cp -a "$SH_DIR/src" "$bak"
        echo "已备份原脚本: $bak"
    fi
fi

# 1) 有结构依赖的行, 只替换其中的链接, 不能整行删除
sed -i -E \
    -e 's/\^233boy\.com\$/^$/g' \
    -e 's|echo "# see https://233boy\.com/\$is_core/caddy-auto-tls/"|echo "#"|' \
    "$SH_DIR"/src/*.sh

# 1.1) 首次安装提示所在的 if 块需要整体删除, 否则会留下空的 if 体
awk '
    /if \[\[ \$is_new_install \]\]; then/ {
        first = $0
        getline second
        getline third
        if (second ~ /首次安装/) next
        print first
        print second
        print third
        next
    }
    { print }
' "$SH_DIR/src/core.sh" >"$SH_DIR/src/core.sh.debrand.$$"
cat "$SH_DIR/src/core.sh.debrand.$$" >"$SH_DIR/src/core.sh"
rm -f "$SH_DIR/src/core.sh.debrand.$$"

# 2) 整行删除: 关注/推广/网站/频道/群组/二维码外链等
patterns=(
    '------------- END -------------'
    't.me/tg2333'
    't.me/tg233boy'
    'twitter.com/ai233boy'
    '233boy.com'
    '233boy.github.io'
    'g${c}e${n}t${m}j${s}m${b}s.com'
    '####### 要点'
    'unset c n m s b'
    '如果无法正常显示或识别'
    '${link}'
    'github.com/${is_sh_repo}/issues'
)

grep_args=()
for p in "${patterns[@]}"; do
    grep_args+=(-e "$p")
done

for f in "$SH_DIR"/src/*.sh; do
    tmp="$f.debrand.$$"
    grep -v -F "${grep_args[@]}" "$f" >"$tmp" || true
    cat "$tmp" >"$f"
    rm -f "$tmp"
done

# 3) 节点备注: 233boy-<协议>-<地址> -> <协议>-<地址>
if [[ $REMARK_PREFIX ]]; then
    sed -i "s|233boy-|${REMARK_PREFIX}-|g" "$SH_DIR/src/core.sh"
else
    sed -i "s|233boy-||g" "$SH_DIR/src/core.sh"
fi

# 4) 主菜单与帮助里的 "by 233boy"
sed -i -E 's/ script \$is_sh_ver by \$author/ script \$is_sh_ver/' \
    "$SH_DIR/src/core.sh" "$SH_DIR/src/help.sh"

# 5) 作者名/仓库地址 (仅源码仓库模式)
if [[ $AUTHOR ]]; then
    for f in "$SH_DIR/install.sh" "$SH_DIR/src/init.sh"; do
        [[ -f $f ]] && sed -i -E \
            -e "s|^author=.*$|author=$AUTHOR|" \
            -e "s|^# github=.*$|# github=https://github.com/$AUTHOR/sing-box|" "$f"
    done
    sed -i "s|is_socks_user=233boy|is_socks_user=$AUTHOR|" "$SH_DIR/src/core.sh"
fi

# 6) 本地安装(install.sh -l)时, 去掉安装横幅里的作者名
[[ -f $SH_DIR/install.sh ]] && sed -i -E 's/script by \$author/script/' "$SH_DIR/install.sh"

# 7) 版本号补丁位 +1, 避免和上游已存在的 tag 冲突
if [[ $BUMP_VER ]]; then
    ver=$(sed -n -E 's|^is_sh_ver=(.*)$|\1|p' "$SH_DIR/sing-box.sh")
    IFS=. read -r major minor patch <<<"${ver#v}"
    patch=${patch:-0}
    sed -i -E "s|^is_sh_ver=.*$|is_sh_ver=v${major}.${minor}.$((patch + 1))|" "$SH_DIR/sing-box.sh"
fi

# 8) 语法自检
for f in "$SH_DIR"/src/*.sh; do
    bash -n "$f" || {
        echo "语法检查失败: $f" >&2
        exit 1
    }
done

leftover=$(grep -rn -F -e '233boy' -e 'getjms' "$SH_DIR/src" || true)
if [[ $leftover ]]; then
    echo
    echo "以下为仍保留的 233boy 字样 (仅注释或功能性路径, 不会输出到终端):"
    echo "$leftover"
fi

echo
echo "完成. 重新打开 sing-box 菜单即可看到效果."
