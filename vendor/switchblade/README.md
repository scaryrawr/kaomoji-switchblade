# Vendored Switchblade build support

This directory contains files from official Switchblade `v0.1.44`:

- `libs/plugin/`: the neutral plugin ABI, services, and view builders.
- `plugins/wasm/`: the guest WebAssembly runtime.
- `tools/build_plugin.blood`: the isolated plugin build helper.

Source: https://github.com/anomalyco/switchblade/tree/v0.1.44

The plugin package manifest and build helper use workspace-relative paths so the vendored
SDK can also be a member of this repository's `workspace.blood` for root `blood lint`.

Switchblade is distributed under the MIT License; see `LICENSE` in this directory.
These files are vendored so this extension can be rebuilt without a Switchblade checkout.
