# SCTMES NixOS Host Dotfiles

## Repo Scope

This repository manages SCTMES host configurations: the headless NixOS host
`116` and the Apple Silicon Mac mini (`darwinConfigurations.macMini`).

KUN's [bare-metal base](modules/kun/README.md) is a source module for the private
deployment repository, not a managed host. Keep it independent of the managed
hosts, and keep site data, credentials and workload topology out of it.

Treat changes here as operational infrastructure changes, not personal workstation tweaks.

## Critical Non-Obvious Behaviors

### Headless Host Assumption

Host `116` is headless.
Do not assume a desktop session, local browser, clipboard integration, or any GUI recovery path.
Prefer SSH, TUI tools, systemd inspection, logs, and file-based configuration changes.

### Documentation Language

Repository-facing documentation should be written in Chinese because the
current audience is Chinese-speaking. Keep commands, paths, service names,
package names, product names, badges, established English technical terms, and
other technical identifiers in their original form when a literal Chinese
translation would be awkward or misleading.

`AGENTS.md` is the exception: keep this file in English so agent instructions
remain unambiguous for coding agents.

### Nushell-First Workflow

The repo's shell workflow is Nushell-first.
Prefer Nushell syntax when writing or updating repo commands, examples, and helper scripts.

When executing Nushell snippets through Codex tools, do not rely on the tool's shell selection alone.
Invoke Nushell explicitly as `nu -c '...'`, otherwise the command may still be interpreted by `/bin/sh`.

### Proxy Configuration Is Declarative

This repo intentionally does not hardcode a universal install-time proxy.
The install path accepts a site-local LAN proxy as a runtime argument to
`scripts/install-116.nu`, but steady-state Nix proxy and cache behavior is
declared through `hosts/116/proxy.nix` and the upstream `nixNetwork` module.

If network access looks broken during install or rebuild work, inspect:

- `hosts/116/proxy.nix`
- `scripts/install-116.nu`
- `docs/116/README.md`

Do not reintroduce long-lived mutable proxy files for steady-state Nix behavior.

## Key Constraints

- Secrets must go through `sops-nix`. Do not commit plaintext secrets, tokens, private keys, subscription URLs, or generated secret material.
- Scope changes surgically to the intended host. Keep 116 on NixOS and Mac mini on nix-darwin.
- Prefer updating the declarative source of truth under `hosts/116/`, `homes/ysun/`, `scripts/`, `docs/`, `secrets/hosts/116.yaml`, and per-user SOPS files instead of applying long-lived manual fixes on the machine.
- Preserve the headless operating model. Do not add GUI-only dependencies, desktop services, or steps that require local display access unless explicitly requested.
- Host `116` is a multi-user SSH development server. Shared runtime needed by all SSH users belongs in system-level host modules under `hosts/116/`, not in one user's Home Manager profile or ad hoc shell startup workaround.
- A global npm registry default is acceptable for the mainland China network path, but do not add noisy or unsupported npm config such as `NPM_CONFIG_DISTURL`.
- Keep Codex runtime selection, configuration and skills upstream-owned. `116` inherits the community standalone CLI from upstream's locked `llm-agents.nix` packages and configuration/skills from Codex Base by updating the `upstream` input. Do not reintroduce a downstream headless `maint-refresh-codex`.
- Renovate and automatic merging are disabled. Update inputs explicitly through reviewed PRs; CI never deploys host `116`.
- Yazelix Nova `edge` remains a downstream-only experiment for `ysun`: install `yazelix-no-rio` and use `yzx enter`; do not expose it to other users or upstream profiles.
- Use upstream's gate-free `maint-switch`: build the locked checkout first, then activate. It does not pull or update inputs, and no longer accepts `--no-pull`. Kernel/NVIDIA changes require boot activation and a separately coordinated reboot.
- Preserve upstream cache priorities (USTC 10, official NixOS 40, headless Numtide 60); downstream Yazelix also uses priority 60. Keep signature verification enabled. Cache misses may build locally and are not a CI rejection policy.
- Proactively discuss whether suitable third-party Nix binary caches should be introduced to minimize local compilation. Evaluate package/architecture coverage, cache provenance, signing-key trust, compatibility with pinned inputs, availability, and priority before proposing a cache. Keep signature verification enabled; discuss and obtain authorization before introducing new trust or changing security-sensitive configuration.
- Diagnose network failures by fetch path: Nix substituters, GitHub release/direct fetches, npm registry or node-gyp, Cargo registries, and runtime proxies are separate paths and should not be collapsed into one generic proxy fix.
- Long-term upstream direction: prefer a lighter reusable/headless flake boundary so headless downstream hosts do not see desktop-only upstream inputs in routine maintenance.
- `scripts/install-116.nu` is the canonical install entrypoint. Keep examples aligned with `nu ./scripts/install-116.nu root@192.168.0.116 --proxy http://<lan-proxy>:<port>`.
- For 116, use `nixos-rebuild` for maintenance and `nixos-anywhere` through `scripts/install-116.nu` for install. For Mac mini, use its locked nix-darwin configuration and the runbook in `hosts/mac-mini/README.md`.
- Rebuild examples should target this flake explicitly, typically `sudo nixos-rebuild switch --flake .#116`.
- Treat the system SSD as disposable during reinstall and `/data1` as the preserved data volume. Do not suggest workflows that rely on the old system SSD state surviving reinstall.
- Changes are verified by the operator after rebuild or reinstall. If you cannot run a rebuild in the current environment, say so clearly instead of claiming full verification.
- Match the existing repo style: minimal Nix modules, minimal Nushell scripts, no speculative abstractions, no adjacent cleanup.
- Use Conventional Commits for commit subjects: `<type>: <summary>`. Common types here are `feat`, `fix`, `chore`, `docs`, and `refactor`. Keep the summary short and consistent with the existing lowercase style.

## Documentation

Reference existing docs instead of duplicating them:

- `README.md` for the repository entry point
- `CONTRIBUTING.md` for change ownership and rebuild ownership
- `docs/README.md` for documentation entry points
- `docs/116/README.md` for host 116 usage, install, maintenance, storage, and GitHub token enrollment
