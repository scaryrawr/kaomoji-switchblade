# Vendored Switchblade build support

This directory contains unmodified files from official Switchblade `v0.1.20`:

- `libs/plugin/`: the neutral plugin ABI, services, and view builders.
- `plugins/wasm/`: the guest WebAssembly runtime.
- `tools/build_plugin.blood`: the isolated plugin build helper.

Source: https://github.com/anomalyco/switchblade/tree/v0.1.20

Switchblade is distributed under the MIT License; see `LICENSE` in this directory.
These files are vendored so this extension can be rebuilt without a Switchblade checkout.
