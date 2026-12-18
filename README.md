# 介绍

> 本项目基于 [233boy/sing-box](https://github.com/233boy/sing-box) 修改：打包时自动移除原脚本的推广信息、关注链接与节点备注前缀，按 GPLv3 分发。

最好用的 sing-box 一键安装脚本 & 管理脚本

# 安装

```bash
bash <(wget -qO- https://github.com/seavey/sing-box/releases/latest/download/install.sh)
```

安装入口是 Release 资产，`releases/latest` 永远指向最新包。
不要使用 jsDelivr 的 `@main` 地址，CDN 缓存会拿到旧文件。

# 升级

```bash
sing-box update sh
```

从原版（`author=233boy`）迁移过来的机器，先执行一次：

```bash
sed -i 's|^author=233boy$|author=seavey|' /etc/sing-box/sh/src/init.sh
sing-box update sh
```

# 同步上游

```bash
git remote add upstream https://github.com/233boy/sing-box.git   # 只需一次
git fetch upstream
git merge upstream/main
git push
```

仓库内容保持上游原样，去推广由 `.github/workflows/release.yml` 在打包前调用 `debrand.sh` 完成，因此合并上游不会冲突。

# 去推广范围

| 位置 | 处理 |
| --- | --- |
| `src/core.sh` `footer_msg()` | 删除 `END` 分隔线与关注/文档/推广链接 |
| `src/core.sh` 分享链接 | `#233boy-tcp-1.2.3.4` → `#tcp-1.2.3.4` |
| `src/core.sh` 主菜单 | 去掉 `by 233boy` 与群组链接 |
| `src/core.sh` | 两处 `grep -i "^233boy.com$"` 校验改为 `"^$"`（保留 if 结构） |
| `src/help.sh` | 移除网站/频道/群组/Twitter |
| `src/caddy.sh` | 移除 Caddyfile 与 `*.conf.add` 里的链接 |
| 作者与仓库地址 | `author=233boy` → `author=seavey` |

自定义备注前缀：

```bash
REMARK_PREFIX=hk bash debrand.sh    # 变回 hk-tcp-1.2.3.4
```

# 特点

- 快速安装
- 无敌好用
- 零学习成本
- 自动化 TLS
- 简化所有流程
- 兼容 sing-box 命令
- 强大的快捷参数
- 支持所有常用协议
- 一键添加 VLESS-REALITY (默认)
- 一键添加 TUIC
- 一键添加 Trojan
- 一键添加 Hysteria2
- 一键添加 AnyTLS
- 一键添加 Shadowsocks 2022
- 一键添加 VMess-(TCP/HTTP/QUIC)
- 一键添加 VMess-(WS/H2/HTTPUpgrade)-TLS
- 一键添加 VLESS-(WS/H2/HTTPUpgrade)-TLS
- 一键添加 Trojan-(WS/H2/HTTPUpgrade)-TLS
- 一键启用 BBR
- 一键更改伪装网站
- 一键更改 (端口/UUID/密码/域名/路径/加密方式/SNI/等...)
- 还有更多...

# 设计理念

设计理念为：**高效率，超快速，极易用**

脚本基于作者的自身使用需求，以 **多配置同时运行** 为核心设计

并且专门优化了，添加、更改、查看、删除、这四项常用功能

你只需要一条命令即可完成 添加、更改、查看、删除、等操作

例如，添加一个配置仅需不到 1 秒！瞬间完成添加！其他操作亦是如此！

脚本的参数非常高效率并且超级易用，请掌握参数的使用

# 文档

安装及使用：https://github.com/seavey/sing-box

# 帮助

使用：`sing-box help`

```
sing-box script v1.20.1
Usage: sing-box [options]... [args]...

基本:
   v, version                                      显示当前版本
   ip                                              返回当前主机的 IP
   pbk                                             同等于 sing-box generate reality-keypair
   get-port                                        返回一个可用的端口
   ss2022                                          返回一个可用于 Shadowsocks 2022 的密码

一般:
   a, add [protocol] [args... | auto]              添加配置
   c, change [name] [option] [args... | auto]      更改配置
   d, del [name]                                   删除配置**
   i, info [name]                                  查看配置
   qr [name]                                       二维码信息
   url [name]                                      URL 信息
   log                                             查看日志
更改:
   full [name] [...]                               更改多个参数
   id [name] [uuid | auto]                         更改 UUID
   host [name] [domain]                            更改域名
   port [name] [port | auto]                       更改端口
   path [name] [path | auto]                       更改路径
   passwd [name] [password | auto]                 更改密码
   key [name] [Private key | auto] [Public key]    更改密钥
   method [name] [method | auto]                   更改加密方式
   sni [name] [ ip | domain]                       更改 serverName
   new [name] [...]                                更改协议
   web [name] [domain]                             更改伪装网站

进阶:
   dns [...]                                       设置 DNS
   dd, ddel [name...]                              删除多个配置**
   fix [name]                                      修复一个配置
   fix-all                                         修复全部配置
   fix-caddyfile                                   修复 Caddyfile
   fix-config.json                                 修复 config.json
   import                                          导入 sing-box/v2ray 脚本配置

管理:
   un, uninstall                                   卸载
   u, update [core | sh | caddy] [ver]             更新
   U, update.sh                                    更新脚本
   s, status                                       运行状态
   start, stop, restart [caddy]                    启动, 停止, 重启
   t, test                                         测试运行
   reinstall                                       重装脚本

测试:
   debug [name]                                    显示一些 debug 信息, 仅供参考
   gen [...]                                       同等于 add, 但只显示 JSON 内容, 不创建文件, 测试使用
   no-auto-tls [...]                               同等于 add, 但禁止自动配置 TLS, 可用于 *TLS 相关协议
其他:
   bbr                                             启用 BBR, 如果支持
   bin [...]                                       运行 sing-box 命令, 例如: sing-box bin help
   [...] [...]                                     兼容绝大多数的 sing-box 命令, 例如: sing-box generate uuid
   h, help                                         显示此帮助界面

谨慎使用 del, ddel, 此选项会直接删除配置; 无需确认
```
