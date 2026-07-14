A very experimental external-builder for nix that uses vfkit to build linux packages on darwin.

Requires the `external-builders` (nix 2.32+) experimental feature to be enabled in `/etc/nix/nix.conf`:

```
extra-experimental-features = external-builders
```

To test building with the external-builder:

```bash
nix build \
  --external-builders '[{"program":"<path to builder>","args":[],"systems":["aarch64-linux", "x86_64-darwin"]}]' \
  <package to build>
```

or set `external-builders` in `/etc/nix/nix.conf`:

```
extra-experimental-features = external-builders
external-builders = [{"program":"<path to builder>","args":[],"systems":["aarch64-linux", "x86_64-darwin"]}]
```
