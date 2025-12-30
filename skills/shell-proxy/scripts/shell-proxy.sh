#!/bin/bash

# Shell 代理环境变量管理工具
#
# 背景:
#   代理客户端（如 Clash）会自动设置系统网络代理，但不会同步到 shell 环境变量。
#   每次手动修改 ~/.zshrc 很繁琐，此脚本可一键同步或切换代理状态。
#
# 平台: macOS
#
# 兼容性:
#   支持任何代理客户端（Clash、V2Ray、Surge 等），只要系统网络设置中启用了代理，
#   sync 命令会从系统设置读取实际代理地址与端口。
#
# 应用场景:
#   - 在终端中快速切换代理状态
#   - 同步系统网络代理设置到 shell 环境变量
#   - 解决部分 CLI 工具（如 git、curl、npm、brew）不走系统代理的问题

# 检查默认 shell 并设置对应的配置文件
if [[ "$SHELL" == *"zsh"* ]]; then
    SHELL_CONFIG="$HOME/.zshrc"
elif [[ "$SHELL" == *"bash"* ]]; then
    SHELL_CONFIG="$HOME/.bashrc"
    # 如果 .bashrc 不存在但 .bash_profile 存在，使用 .bash_profile
    if [[ ! -f "$SHELL_CONFIG" && -f "$HOME/.bash_profile" ]]; then
        SHELL_CONFIG="$HOME/.bash_profile"
    fi
else
    echo "不支持的 shell: $SHELL"
    exit 1
fi

# 如果配置文件不存在，创建并添加代理设置
if [[ ! -f "$SHELL_CONFIG" ]]; then
    echo "创建配置文件: $SHELL_CONFIG"
    cat > "$SHELL_CONFIG" << 'EOF'
# 代理设置
# export HTTP_PROXY=http://127.0.0.1:7897
# export HTTPS_PROXY=http://127.0.0.1:7897
# export http_proxy=http://127.0.0.1:7897
# export https_proxy=http://127.0.0.1:7897
# export ALL_PROXY=socks5://127.0.0.1:7897
# export all_proxy=socks5://127.0.0.1:7897
# export NO_PROXY=localhost,127.0.0.1,10.0.0.0/8,172.16.0.0/12,192.168.0.0/16,*.local,*.cn
# export no_proxy=localhost,127.0.0.1,10.0.0.0/8,172.16.0.0/12,192.168.0.0/16,*.local,*.cn
EOF
fi

# 获取当前网络服务
get_network_service() {
    networksetup -listallnetworkservices | grep -E "(Wi-Fi|Ethernet)" | head -1
}

# 确保配置文件中存在代理设置行（如果不存在则添加）
ensure_proxy_lines_exist() {
    local vars=("HTTP_PROXY" "HTTPS_PROXY" "http_proxy" "https_proxy" "ALL_PROXY" "all_proxy" "NO_PROXY" "no_proxy")
    for var in "${vars[@]}"; do
        if ! grep -q "export $var=" "$SHELL_CONFIG"; then
            # 根据变量类型添加默认值
            case "$var" in
                *PROXY|*proxy)
                    if [[ "$var" == *"ALL"* ]] || [[ "$var" == *"all"* ]]; then
                        echo "# export $var=socks5://127.0.0.1:7897" >> "$SHELL_CONFIG"
                    elif [[ "$var" == *"NO"* ]] || [[ "$var" == *"no"* ]]; then
                        echo "# export $var=localhost,127.0.0.1,10.0.0.0/8,172.16.0.0/12,192.168.0.0/16,*.local,*.cn" >> "$SHELL_CONFIG"
                    else
                        echo "# export $var=http://127.0.0.1:7897" >> "$SHELL_CONFIG"
                    fi
                    ;;
            esac
        fi
    done
}

case "$1" in
    "enable"|"启用")
        sed -i '' 's/^# export HTTP_PROXY/export HTTP_PROXY/' "$SHELL_CONFIG"
        sed -i '' 's/^# export HTTPS_PROXY/export HTTPS_PROXY/' "$SHELL_CONFIG"
        sed -i '' 's/^# export http_proxy/export http_proxy/' "$SHELL_CONFIG"
        sed -i '' 's/^# export https_proxy/export https_proxy/' "$SHELL_CONFIG"
        sed -i '' 's/^# export ALL_PROXY/export ALL_PROXY/' "$SHELL_CONFIG"
        sed -i '' 's/^# export all_proxy/export all_proxy/' "$SHELL_CONFIG"
        sed -i '' 's/^# export NO_PROXY/export NO_PROXY/' "$SHELL_CONFIG"
        sed -i '' 's/^# export no_proxy/export no_proxy/' "$SHELL_CONFIG"
        echo "代理已启用"
        ;;
    "disable"|"禁用")
        sed -i '' 's/^export HTTP_PROXY/# export HTTP_PROXY/' "$SHELL_CONFIG"
        sed -i '' 's/^export HTTPS_PROXY/# export HTTPS_PROXY/' "$SHELL_CONFIG"
        sed -i '' 's/^export http_proxy/# export http_proxy/' "$SHELL_CONFIG"
        sed -i '' 's/^export https_proxy/# export https_proxy/' "$SHELL_CONFIG"
        sed -i '' 's/^export ALL_PROXY/# export ALL_PROXY/' "$SHELL_CONFIG"
        sed -i '' 's/^export all_proxy/# export all_proxy/' "$SHELL_CONFIG"
        sed -i '' 's/^export NO_PROXY/# export NO_PROXY/' "$SHELL_CONFIG"
        sed -i '' 's/^export no_proxy/# export no_proxy/' "$SHELL_CONFIG"
        echo "代理已禁用"
        ;;
    "status"|"状态")
        if command -v bat >/dev/null 2>&1; then
            grep -E "(HTTP_PROXY|HTTPS_PROXY|http_proxy|https_proxy|ALL_PROXY|all_proxy|NO_PROXY|no_proxy)" "$SHELL_CONFIG" | bat --style=grid --language=bash
        elif command -v boxes >/dev/null 2>&1; then
            grep -E "(HTTP_PROXY|HTTPS_PROXY|http_proxy|https_proxy|ALL_PROXY|all_proxy|NO_PROXY|no_proxy)" "$SHELL_CONFIG" | boxes -d stone
        else
            echo "当前代理设置："
            grep -E "(HTTP_PROXY|HTTPS_PROXY|http_proxy|https_proxy|ALL_PROXY|all_proxy|NO_PROXY|no_proxy)" "$SHELL_CONFIG"
        fi
        ;;
    "sync"|"同步")
        SERVICE=$(get_network_service)
        if [ -z "$SERVICE" ]; then
            echo "未找到网络服务"
            exit 1
        fi

        # 确保配置文件中存在代理设置行
        ensure_proxy_lines_exist

        # 获取系统代理设置
        HTTP_PROXY_INFO=$(networksetup -getwebproxy "$SERVICE")
        HTTPS_PROXY_INFO=$(networksetup -getsecurewebproxy "$SERVICE")

        HTTP_ENABLED=$(echo "$HTTP_PROXY_INFO" | grep "Enabled: Yes")
        HTTPS_ENABLED=$(echo "$HTTPS_PROXY_INFO" | grep "Enabled: Yes")

        if [ -n "$HTTP_ENABLED" ] || [ -n "$HTTPS_ENABLED" ]; then
            # 系统代理已启用，同步并启用 shell 代理
            HTTP_SERVER=$(echo "$HTTP_PROXY_INFO" | grep "Server:" | cut -d' ' -f2)
            HTTP_PORT=$(echo "$HTTP_PROXY_INFO" | grep "Port:" | cut -d' ' -f2)

            if [ -n "$HTTP_SERVER" ] && [ -n "$HTTP_PORT" ]; then
                PROXY_URL="http://$HTTP_SERVER:$HTTP_PORT"

                # 检查是否需要更新（去除可能存在的引号再比较）
                CURRENT_HTTP_PROXY=$(grep "^export HTTP_PROXY=" "$SHELL_CONFIG" 2>/dev/null | cut -d'=' -f2 | tr -d '"'"'")
                if [[ "$CURRENT_HTTP_PROXY" == "$PROXY_URL" ]]; then
                    echo "系统代理已启用，shell 环境变量配置已同步，无需修改"
                else
                    # 更新并启用 shell 配置文件中的代理设置（精确匹配 ^export 或 ^# export）
                    sed -i '' "s|^#* *export HTTP_PROXY=.*|export HTTP_PROXY=$PROXY_URL|" "$SHELL_CONFIG"
                    sed -i '' "s|^#* *export HTTPS_PROXY=.*|export HTTPS_PROXY=$PROXY_URL|" "$SHELL_CONFIG"
                    sed -i '' "s|^#* *export http_proxy=.*|export http_proxy=$PROXY_URL|" "$SHELL_CONFIG"
                    sed -i '' "s|^#* *export https_proxy=.*|export https_proxy=$PROXY_URL|" "$SHELL_CONFIG"
                    sed -i '' "s|^#* *export ALL_PROXY=.*|export ALL_PROXY=socks5://$HTTP_SERVER:$HTTP_PORT|" "$SHELL_CONFIG"
                    sed -i '' "s|^#* *export all_proxy=.*|export all_proxy=socks5://$HTTP_SERVER:$HTTP_PORT|" "$SHELL_CONFIG"
                    sed -i '' 's|^#* *export NO_PROXY=|export NO_PROXY=|' "$SHELL_CONFIG"
                    sed -i '' 's|^#* *export no_proxy=|export no_proxy=|' "$SHELL_CONFIG"

                    echo "已同步并启用代理: $PROXY_URL"
                fi
            else
                echo "无法获取系统代理服务器信息"
            fi
        else
            # 系统代理未启用，检查 shell 环境变量状态
            if grep -q "^export HTTP_PROXY" "$SHELL_CONFIG"; then
                # shell 环境变量已启用，需要禁用
                sed -i '' 's/^export HTTP_PROXY/# export HTTP_PROXY/' "$SHELL_CONFIG"
                sed -i '' 's/^export HTTPS_PROXY/# export HTTPS_PROXY/' "$SHELL_CONFIG"
                sed -i '' 's/^export http_proxy/# export http_proxy/' "$SHELL_CONFIG"
                sed -i '' 's/^export https_proxy/# export https_proxy/' "$SHELL_CONFIG"
                sed -i '' 's/^export ALL_PROXY/# export ALL_PROXY/' "$SHELL_CONFIG"
                sed -i '' 's/^export all_proxy/# export all_proxy/' "$SHELL_CONFIG"
                sed -i '' 's/^export NO_PROXY/# export NO_PROXY/' "$SHELL_CONFIG"
                sed -i '' 's/^export no_proxy/# export no_proxy/' "$SHELL_CONFIG"

                echo "系统代理未启用，已禁用 shell 环境变量"
            else
                # shell 环境变量已经是禁用状态
                echo "系统代理未启用，shell 环境变量已经是禁用状态，无需修改"
            fi
        fi
        ;;
    *)
        echo "用法: $0 {enable|disable|status|sync}"
        echo "  enable  - 启用代理"
        echo "  disable - 禁用代理"
        echo "  status  - 查看状态"
        echo "  sync    - 从系统网络设置同步代理配置"
        ;;
esac
