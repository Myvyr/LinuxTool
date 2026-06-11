#!/bin/bash
## ============================================================
##  LinuxTool - 一键安装入口
##  Website : https://linux.uura.cn
##  CDN     : https://cdn.uura.cn/linuxtool
##  GitHub  : https://github.com/linuxtool/linuxtool
## ============================================================

set -u

LINUXTOOL_VERSION="1.0.0"
CDN_BASE="https://cdn.uura.cn/linuxtool"
PROJECT_OFFICIAL_URL="https://linux.uura.cn"

C_RED="\033[31m"
C_GRN="\033[32m"
C_YEL="\033[33m"
C_BLU="\033[34m"
C_CYN="\033[36m"
C_RST="\033[0m"

print_banner() {
    echo -e "${C_CYN}"
    cat <<'BANNER'
 _      _ _        _    ___        _   _  ___
| |    (_) |___  _| |_ |   \ _ _  | | | |/ __|
| |__  | | / / || | |_ | |) | '_| | |_| | (__
|____| |_|_\_\\_|  \__||___/|_|    \___/ \___|
BANNER
    echo -e "${C_RST}"
    echo -e "  ${C_GRN}LinuxTool${C_RST} - 让 Linux 运维更简单  v${LINUXTOOL_VERSION}"
    echo -e "  官网: ${C_BLU}${PROJECT_OFFICIAL_URL}${C_RST}"
    echo ""
}

check_root() {
    [ "$(id -u)" -eq 0 ] || { echo -e "${C_RED}[错误]${C_RST} 请用 root 运行: sudo bash $0"; exit 1; }
}

print_menu() {
    echo -e "${C_YEL}========== LinuxTool 工具箱 ==========${C_RST}"
    echo -e "  ${C_GRN}1)${C_RST} 一键换源 (apt/yum/dnf/pacman/zypper)"
    echo -e "  ${C_GRN}2)${C_RST} 开启 zram swap (内存压缩交换)"
    echo -e "  ${C_GRN}3)${C_RST} 自动挂载数据盘"
    echo -e "  ${C_GRN}4)${C_RST} 安装常用工具包 (curl/wget/htop/tmux...)"
    echo -e "  ${C_GRN}5)${C_RST} 系统信息一键展示"
    echo -e "  ${C_GRN}0)${C_RST} 退出"
    echo -e "${C_YEL}====================================${C_RST}"
}

run_sub_script() {
    local name="$1"
    local url="${CDN_BASE}/scripts/${name}.sh"
    local tmp
    tmp=$(mktemp /tmp/linuxtool-${name}.XXXXXX.sh)
    echo -e "${C_CYN}[下载]${C_RST} $url"
    if ! curl -fsSL --connect-timeout 10 --max-time 60 "$url" -o "$tmp"; then
        echo -e "${C_RED}[错误]${C_RST} 下载失败: $url"
        rm -f "$tmp"
        return 1
    fi
    chmod +x "$tmp"
    bash "$tmp"
    local rc=$?
    rm -f "$tmp"
    return $rc
}

main() {
    print_banner
    check_root

    while true; do
        print_menu
        read -rp "请选择 [0-5]: " choice
        case "$choice" in
            1) run_sub_script "change-source" ;;
            2) run_sub_script "enable-zram" ;;
            3) run_sub_script "mount-disk" ;;
            4) run_sub_script "install-tools" ;;
            5) run_sub_script "system-info" ;;
            0) echo -e "${C_GRN}Bye~${C_RST}"; exit 0 ;;
            *) echo -e "${C_RED}无效选择${C_RST}" ;;
        esac
        echo ""
        read -rp "按回车返回菜单,或 Ctrl+C 退出..." _
    done
}

main "$@"
