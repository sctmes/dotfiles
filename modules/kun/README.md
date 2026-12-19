# KUN 裸机底座

[`sctmes/kun-deployment`](https://github.com/sctmes/kun-deployment) 制包时按提交引用这个模块。
它不是本仓库管理的主机，不继承 `116` 的配置或 flake inputs。组装方锁定源码
（`flake = false`）、`nixpkgs` 和 disko，再将 disko 模块与
`(import (dotfiles + "/modules/kun/hardware.nix") { inherit disk; })` 一起导入。

- `disk` 必须是显式指定的 `/dev/disk/by-id/…`。底座提供 UEFI/GPT 与 ext4。
- 主机名、硬件驱动、现场网络、维护账号、登录策略与凭据注入由组装方决定。
- KUN 服务和业务拓扑由 `sctmes/kun` 维护，不放在底座里。
