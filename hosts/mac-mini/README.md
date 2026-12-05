# Mac mini

这是 Mac mini 的声明式配置。nix-darwin 与 Home Manager 使用锁定的
26.05 输入，与 116 的 Linux 输入分开。Mac mini 接电时不会因空闲自动休眠
或关闭显示器，供 Eon 无人值守测试使用。手动锁屏、登录密码和屏幕保护程序
设置不变；不禁止手动睡眠，也不保证停电恢复。

## Eon 调试

- `lucca` 是独立的本地管理员（UID 502），保留现有 `ysun` 帐号。
  SSH 仅接受 Lucca 已核验的公钥；不接收密码或交互认证，也不允许转发。
  管理员账号不是对本机数据的安全隔离，不授予免密 sudo。
- 经确认，仅在这台 Mac 上将 `lucca` 加入 Nix `trusted-users`，
  让 Eon 构建可以选择自己的二进制缓存。Nix daemon 权限近似 root，
  不限于 Eon；这不是对 sudoers、SSH 或 116 的改动。
- Mac 允许 Eon flake 使用公开的 Eon Cachix 地址及其签名公钥，不把它加入默认缓存列表，也不关闭签名校验。仅当缓存已发布当前锁定版本的 Apple Silicon 产物时，才可跳过对应的本地编译。
- `ysun` 可免密作为 root 运行 sudo，供 116 管理这台 Mac。
  此规则对 Mac 上 `ysun` 的所有登录和进程生效，不限于 116。
  `lucca` 不继承此规则。
- 本地桌面登录/管理员密码由操作人单独录入，不进 Git、Nix store 或日志。
  测试窗口、键盘和录屏时切到独立桌面；辅助功能和录屏授权须按测试实际
  需要由本机操作人同意。不要设置管理员自动登录或授予远程 SSH Full Disk Access。
- 先从局域网验证，再建立单独可撤销的远程入口；本配置不改路由器、
  116 或 Tailscale 策略。关闭入口和移除公钥后，也须终止已经建立的会话；
  如需停用调试账号，先备份测试文件并显式撤销管理组成员身份。

## 操作与验收

用 Mac 本机的管理员终端在已经审查的干净 checkout 上先构建再激活：

```nushell
nix build --no-update-lock-file .#darwinConfigurations.macMini.system
sudo darwin-rebuild switch --flake .#macMini
```

使用同一锁定 checkout 以保留正常的系统代际及回滚能力，不要另外运行手写的 pmset。
激活后验证 `pmset -g custom`、`id lucca`、SSH 实际生效规则和原有
`ysun` 登录，再由 Lucca 用私钥试登。CLI 连接不等于 GUI 回归已通过。

## 本地 LLM 参考

`llm.nix` 保留原草稿的 llama.cpp b10964 和固定哈希的
Qwen3.8-27B-GSQ-RCO-IQ3_XXS 模型，单槽位、16K context，仅监听
`127.0.0.1:8080`。引擎是上游二进制，不是源码编译。现有 API 密钥
由运行环境提供，路径是 `/var/lib/local-llm/api-key`；仓库不含密钥。
保留既有服务定义不代表本次验收了模型、Metal 性能或公网集成。

## GitHub 下载

Mihomo 由 launchd 启动，只监听 `127.0.0.1:17890`。Nix daemon 的
GitHub 下载经过该代理；其他域名直连，Nix 官方缓存和 Cachix 不依赖本地代理。
不修改 macOS 系统代理、DNS 或 TUN，也不向局域网开放端口。命令行直接
下载 GitHub 文件时可用 `eon-net curl ...`，需要同样代理环境的命令可用
`eon-net <command>`。代理凭据由 Mac 的 SSH 主机密钥解密，由 sops-nix
渲染为仅 root 可读的运行时配置，不进 Nix store。Mac 重装更换主机密钥后，
需要更新对应 SOPS 收件人。
