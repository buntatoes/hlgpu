<p align="center"><img src="logo.png" alt="hlgpu logo" width="160"></p>

# hlgpu

[![License: BSD-3-Clause](https://img.shields.io/badge/License-BSD_3--Clause-green.svg)](LICENSE)

GPU compute runtime and SPIR-V kernel builder for the [H](https://github.com/hlangdev/h-lang) programming language.

`hlgpu` compiles directly with `hlc` and has no external build dependencies. At runtime it loads Vulkan dynamically (`libvulkan`, MoltenVK, or `vulkan-1.dll`) with no link-time Vulkan dependency.

## Overview

- **SPIR-V 1.3 kernel builder:** Emit `GLCompute` SPIR-V modules directly from H with `KernelBuilder`, supporting storage buffers, push constants, specialization constants, workgroup shared memory, subgroups, atomics, structured control flow, and `GLSL.std.450` math intrinsics.
- **Verification and disassembly:** Structural validation (`verify_spirv`) and pure-H disassembly (`disassemble_spirv`) for generated SPIR-V streams without external tools.
- **Dynamic Vulkan 1.1 compute runtime:** `@[nogc]` loader supporting Linux, FreeBSD, macOS, and Windows with multi-GPU enumeration, persistent host-visible mappings, `VkDeviceMemory` sub-allocation, pipeline caching, async fences, GPU timestamp queries, indirect dispatch, and external Vulkan context/buffer interop.
- **Built-in compute kernels:** Ready-to-use kernels for vector operations, activations, normalization, reductions, prefix sums, histograms, tiled transpose, matrix multiplication, and quantized GEMV.

## Installation

Requires the [H toolchain](https://github.com/hlangdev/h-lang) (`hlc` and `hlpkg`).

Pin `hlgpu` as a dependency with `hlpkg`:

```sh
hlpkg pin hlangdev/hlgpu
hlpkg sync --locked
```

Or declare it in `h.toml`:

```toml
[dependencies]
hlgpu = { github = "hlangdev/hlgpu" }
```

For local development against a sibling checkout:

```toml
[dependencies]
hlgpu = "../hlgpu"
```

## Build & Test

When a Vulkan compute driver is available, the test suite runs live GPU dispatches alongside offline SPIR-V verification. Without a Vulkan driver, offline verification tests still run and live GPU tests skip cleanly.

```sh
make build
make test
make bench
```

You can also invoke the test runner directly:

```sh
hlc test -I src tests/hlgpu_test.hln
```

## Example

```h
import "hlgpu"

def main() -> Void
  dev_opt = gpu_create_device()
  if dev_opt == nil
    return
  end
  dev = dev_opt
  defer dev.destroy()

  a: Array[F32] = [1.0.to_f32, 2.0.to_f32, 3.0.to_f32, 4.0.to_f32]
  b: Array[F32] = [10.0.to_f32, 20.0.to_f32, 30.0.to_f32, 40.0.to_f32]

  ba_opt = dev.create_buffer_f32(a.as_slice, false)
  bb_opt = dev.create_buffer_f32(b.as_slice, false)
  bo_opt = dev.create_storage_buffer(16, false)
  pipe_opt = dev.create_pipeline_from_builder(kernel_vec_add_f32_builder(64))
  if ba_opt == nil or bb_opt == nil or bo_opt == nil or pipe_opt == nil
    return
  end
  ba = ba_opt
  bb = bb_opt
  bo = bo_opt
  pipe = pipe_opt
  defer ba.destroy()
  defer bb.destroy()
  defer bo.destroy()
  defer pipe.destroy()

  pk = PushPacker.new()
  _ = pk.push_u32(4)
  bufs: Array[GpuBuffer] = [ba, bb, bo]
  _ = dev.dispatch(pipe, bufs.as_slice, pk.as_slice(), div_ceil_u32(4, 64))

  result = bo.download_f32(4)
end
```

## Documentation & Related Projects

- [CHANGELOG.md](CHANGELOG.md): Release history.
- [h-lang](https://github.com/hlangdev/h-lang): The H compiler and standard library.
- [hllibs](https://github.com/hlangdev/hllibs): Library collection for H.

## License

Licensed under the BSD 3-Clause License. See [LICENSE](LICENSE).
