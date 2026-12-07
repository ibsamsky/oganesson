# neon

> Oracle Cloud Ampere A1 instance (aarch64)

## Testing

Use `--vm-test` to build a VM and test the config:

```bash
nix run github:nix-community/nixos-anywhere -- --flake .#neon --vm-test
```

Supposedly, using `--system aarch64-linux` on a non-aarch64 host should
work, but binfmt_misc is ass (just run it on the same ISA).

## Installation

```bash
mkdir -p extra/var/lib/agenix
age-keygen -pq -o extra/var/lib/agenix/host.key  # or copy the existing key
chmod 600 extra/var/lib/agenix/host.key

nix run github:nix-community/nixos-anywhere -- \
    --generate-hardware-config nixos-generate-config ./systems/neon/hardware-configuration.nix \
    --extra-files ./extra \
    --flake .#neon \
    --target-host root@<HOST>
```

Remote rebuild:

```bash
nix run nixpkgs#nixos-rebuild -- switch \
    --flake .#neon \
    --build-host root@<HOST> \
    --target-host root@<HOST>
```

## Reference

- [NixOS Wiki article](https://wiki.nixos.org/wiki/Install_NixOS_on_Oracle_Cloud)
- [nixos-anywhere book](https://nix-community.github.io/nixos-anywhere/)
