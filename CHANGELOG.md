# Changelog

All notable changes to `hlgpu` are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2026-12-15

### Added

- **SPIR-V 1.3 compute kernel builder (`src/kernel.hln`)**: `KernelBuilder` for emitting `GLCompute` SPIR-V 1.3 modules directly in H, supporting storage buffers, push constants, workgroup shared memory, structured `if`/`else` and loop control flow, control barriers, buffer atomics, and `GLSL.std.450` math intrinsics.
- **SPIR-V structural verifier (`src/kernel.hln`)**: `verify_spirv` and `spirv_to_bytes` for validating SPIR-V headers, instruction bounds, entry points, execution modes, storage buffer bindings, push constants, workgroup memory, and barriers.
- **Dynamic Vulkan 1.1 compute runtime (`src/vk_compute.hln`)**: `@[nogc]` FFI layer loading `libvulkan` or MoltenVK at runtime via `dlopen`/`dlsym` on FreeBSD, Linux, and macOS with no link-time Vulkan dependency.
- **High-level compute API (`src/device.hln`)**: `GpuDevice`, `GpuDeviceInfo`, `GpuBuffer`, `ComputePipeline`, `ComputeEncoder`, `PushPacker`, and `div_ceil_u32` supporting host-visible and device-local buffers with automatic staging transfers, multi-pass command recording with explicit compute memory barriers, and fence synchronization.
- **Built-in compute kernels (`src/kernels.hln`)**: `vec_add_f32`, `saxpy_f32`, `relu_f32`, `gelu_f32`, tiled shared-memory `matmul_f32`, and workgroup tree `reduce_sum_f32`.
- **Test suite (`tests/hlgpu_test.hln`)**: 4 test suites (2,621 assertions) covering offline SPIR-V verification, malformed stream rejection, custom shared-memory and atomic kernel generation, and live Vulkan GPU compute execution across all built-in kernels and multi-pass reductions.
- **Standalone package configuration**: `h.toml` package manifest and `Makefile` (`build`, `test`, `clean`) with zero external dependencies.
