# KUN 裸机底座

这是部署私仓制包时引用的模块，不是本仓库管理的主机，不继承 `116` 的配置和
flake inputs。部署私仓固定本仓库源码修订、`nixpkgs` 和 disko，将 disko 模块与
`(import (dotfiles + "/modules/kun") { inherit disk; })`
一起导入。使用源码 input（`flake = false`）即可。

- `disk` 是目标机明确指定的 `/dev/disk/by-id/…`，没有默认盘。模块提供
  UEFI/GPT 与 ext4；装机端仍需独立核对实际磁盘、身份和获批擦除范围。
- 装机时单独注入目标机上的 `/etc/kun-deployment/root.hash`，只允许 root 读取。
  模块只声明路径，不读取哈希；源码和制品不包含明文、哈希或签名私钥。
- 主机名、硬件驱动、网卡地址、拓扑、业务服务和 `system.stateVersion` 由调用方
  声明。SSH 密码用于内网维护；不提供外网接入，也不声明任何真实现场。

新现场组装使用 `hardware.nix`，只提供裸机底座；由调用方决定维护账号、
登录来源与密码注入。不要把现场地址、密钥、密码或 KUN 服务配置放在这里。
旧实验仍可用 `default.nix`，但现场安装不导入它的 root 登录策略。
