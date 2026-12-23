# Changelog

## riot (development version)

#### Dependencies

- `cli`, `fs` and `rlang` are no longer hard Imports. `cli` is now an
  optional dependency: when installed, messages are styled as before;
  otherwise the package falls back to base R
  [`stop()`](https://rdrr.io/r/base/stop.html),
  [`warning()`](https://rdrr.io/r/base/warning.html), and
  [`message()`](https://rdrr.io/r/base/message.html) calls. `fs` and
  `rlang` calls were replaced with base R equivalents
  ([`path.expand()`](https://rdrr.io/r/base/path.expand.html),
  [`normalizePath()`](https://rdrr.io/r/base/normalizePath.html),
  [`tools::file_ext()`](https://rdrr.io/r/tools/fileutils.html),
  [`tools::file_path_sans_ext()`](https://rdrr.io/r/tools/fileutils.html),
  [`list.files()`](https://rdrr.io/r/base/list.files.html),
  [`substitute()`](https://rdrr.io/r/base/substitute.html)/[`deparse1()`](https://rdrr.io/r/base/deparse.html)),
  so they are now only Suggested for their convenience in examples and
  tests.

## riot 1.2.3

CRAN release: 2026-12-18

#### Dependencies

- Bumped `rvtk (>= 0.3.0)` to `rvtk (>= 0.3.1)`. rvtk 0.3.1 rebuilds the
  pre-built Linux x86_64 (and aarch64) static VTK archives on an Ubuntu
  22.04 baseline (GCC 11 / glibc 2.35) and the macOS x86_64 archive with
  an 11.0 deployment target, fixing load failures on Ubuntu 22.04
  (undefined `__try_use_facet` symbols) and a link-time warning on
  CRAN’s `r-release-macos-x86_64` flavor. The stricter minimum
  guarantees riot installs against the corrected archives.

## riot 1.2.2

CRAN release: 2026-12-11

#### Bug fixes

- Fixed a compile error on musl-based systems (CRAN’s `musl` additional
  check): the bundled TinyXML-2 used the non-standard
  `fseeko64`/`ftello64` LFS64 aliases on 64-bit Unix, which musl libc
  \>= 1.2.4 no longer defines. They are now used only on glibc 64-bit
  Unix; other Unix-like systems (musl, BSD, Apple, 32-bit Unix) fall
  back to the standard `fseeko`/`ftello`.

#### Documentation

- Replaced the `https://med.inria.fr` URL (which times out in CRAN
  incoming checks) with the reachable
  `https://gitlab.inria.fr/visages/medinria-public` in the
  documentation, README and vignette.

## riot 1.2.1

#### Bug fixes

- [`write_bundle()`](https://tractoverse.github.io/riot/reference/write_bundle.md)
  no longer crashes when the argument expression is not a plain symbol
  (e.g. `write_bundle(1:5, file)`): the class-check abort and the
  success message interpolated the captured argument with
  [`rlang::as_name()`](https://rlang.r-lib.org/reference/as_name.html),
  which only accepts symbols. They now use
  [`rlang::as_label()`](https://rlang.r-lib.org/reference/as_label.html),
  which handles calls and expressions too.

#### Dependencies

- Bumped `rvtk (>= 0.2.0)` to `rvtk (>= 0.3.0)`. rvtk 0.3.0 adds
  automatic selection of the libc++-built Linux archive when the build
  compiler targets libc++ (as CRAN’s `r-devel-linux-x86_64-fedora-clang`
  flavor does). The stricter minimum keeps that flavor from linking the
  GCC/libstdc++ archive, which corrupted reads and segfaulted in riot’s
  tests and vignettes.

## riot 1.2.0

CRAN release: 2026-11-26

#### New features

- **[`read_bundle()`](https://tractoverse.github.io/riot/reference/read_bundle.md)
  gains a `bundle_data` argument.** An optional named list can now be
  passed to
  [`read_bundle()`](https://tractoverse.github.io/riot/reference/read_bundle.md)
  and will be stored in the `@bundle_data` slot of the returned `bundle`
  object. This makes it easy to attach bundle-level metadata
  (e.g. subject ID, hemisphere, affine transform) at import time without
  a separate assignment step. When the file contains a single streamline
  the argument is ignored with a warning.

#### Documentation

- Added two vignettes:
  [riot](https://tractoverse.github.io/riot/news/vignettes/riot.qmd)
  (user-facing: reading, transforming, and writing bundles) and
  [riot-api](https://tractoverse.github.io/riot/news/vignettes/riot-api.qmd)
  (developer-facing: public API, internal flat-list contract, C++ layer,
  and how to add a new format). Built with **Quarto**
  (`VignetteBuilder: quarto`).

#### Internal changes

- **C++ source files renamed: `fascicle*` → `bundle*`.**
  `src/fascicleReaders.{cpp,h}` and `src/fascicleWriters.{cpp,h}` have
  been renamed to `src/bundleReaders.{cpp,h}` and
  `src/bundleWriters.{cpp,h}` to align with the `bundle` terminology
  used throughout the package API. The include guards have been updated
  accordingly (`_BUNDLEREADERS_H`, `_BUNDLEWRITERS_H`). No functional
  change.

#### Performance improvements

- **TRK reader is now dramatically faster** (up to ~20× on real-world
  data). Two bottlenecks were removed:

  - *I/O layer:* the old `read_trk()` called
    [`readBin()`](https://rdrr.io/r/base/readBin.html) twice per
    streamline (once for `num_points`, once for the point block),
    causing 2 × N sequential file reads. A new C++ function `ReadTRK()`
    replaces the R loop: it reads the entire file body in a single
    `fread()` call, then makes two fast in-memory passes — one to count
    total points and pre-allocate output vectors, and one to parse
    coordinates and scalars using direct `memcpy`-based reads with
    optional byte-swapping.

  - *Bundle assembly:*
    [`flat_list_to_bundle()`](https://tractoverse.github.io/riot/reference/flat_list_to_bundle.md)
    previously evaluated `sid == i` inside a loop over all streamlines,
    making the conversion O(streamlines × points). It now calls
    `split(seq_along(sid), sid)` once (a C-level operation, O(points))
    to compute per-streamline index vectors up front. This fix also
    benefits the VTK/VTP/FDS readers, which share the same conversion
    function.

#### Bug fixes

- **Windows `R CMD check` fix: `quarto` CLI `TMPDIR` error.** The
  `R-CMD-check` workflow now sets `QUARTO_PATH=nonexistent` on Windows
  before running the check. The `quarto` R package calls
  `system2("quarto", "-V", env = paste0("TMPDIR=", …))`, which on
  Windows passes the env assignment as a positional argument to the CLI
  rather than setting it as an environment variable, causing
  `ERROR: Unknown command "TMPDIR=…"`. Setting `QUARTO_PATH` to a
  nonexistent value makes `find_quarto()` return `NULL` immediately, so
  `system2` is never called.

- **Windows `R CMD check` fix: VTK symbols undefined / linker
  failures.** `configure`, `configure.win`, `cleanup`, `cleanup.win`,
  and `src/Makevars.in` have been removed. They are replaced by a static
  `src/Makevars` that uses POSIX backtick syntax (per *Writing R
  Extensions*) to call `tools/configure.R` directly at compile time:

  ``` makefile
  PKG_CPPFLAGS = `"$(R_HOME)/bin/Rscript" ../tools/configure.R --cppflags`
  PKG_LIBS     = `"$(R_HOME)/bin/Rscript" ../tools/configure.R --libs`
  ```

  `tools/configure.R` calls
  [`rvtk::CppFlags()`](https://astamm.github.io/rvtk/reference/CppFlags.html)
  or `rvtk::LdFlagsFile(path = "vtk_libs.rsp")` (no `modules` argument).
  `LdFlagsFile()` writes the complete list of static VTK libraries to
  `src/vtk_libs.rsp` and returns `@vtk_libs.rsp`, which the linker reads
  directly — avoiding Windows command-line length limits. The `modules`
  argument was dropped because `rvtk:::filter_libs()` matches module
  names directly against `.a` filenames: on Windows the files are named
  `libvtkIOLegacy-9.5.a` but the module names were `"VTK_IOLegacy"`
  (uppercase prefix + underscore), so none matched and the `.rsp` file
  contained no VTK libraries. On macOS/Linux with system VTK
  (e.g. homebrew), `filter_libs` is not called, so `modules` was a no-op
  there anyway.

- **macOS `R CMD check` fix: `_NSEventTrackingRunLoopMode` not found.**
  `tools/configure.R` calls
  [`rvtk::LdFlagsFile()`](https://astamm.github.io/rvtk/reference/LdFlagsFile.html)
  with an explicit `modules` argument, linking only the VTK I/O and
  Common modules that riot actually uses. Previously, when `rvtk` fell
  back to its pre-built static bundle (the case for the CRAN binary on
  macOS CI), `-Wl,-all_load` forced every symbol from every `.a` —
  including rendering modules that reference
  `_NSEventTrackingRunLoopMode` from `AppKit.framework` — into
  `riot.so`, causing `dlopen()` to fail at check time.

### API rename: `read_bundle()` and `write_bundle()`

- **Breaking change**: `read_tractogram()` and `write_tractogram()` are
  renamed to
  [`read_bundle()`](https://tractoverse.github.io/riot/reference/read_bundle.md)
  and
  [`write_bundle()`](https://tractoverse.github.io/riot/reference/write_bundle.md)
  for consistency with the `bundle` data model.

### DIPY dependency declaration modernised

- The optional DIPY Python dependency is now declared via
  `reticulate::py_require("dipy")` (reticulate ≥ 1.41) instead of the
  previous manual `py_module_available()` check. Reticulate will
  automatically provision DIPY in an ephemeral virtual environment when
  one of the DIPY-backed formats (`.trx`, `.fib`, `.dpy`) is first used.

### S7 data model: `streamline` and `bundle` classes moved to `{fiber}`

- **Breaking change**: the `maf_df` tibble (with columns `X`, `Y`, `Z`,
  `PointId`, `StreamlineId`) is replaced by two **S7** classes now
  defined in the [`fiber`](https://tractoverse.github.io/fiber/)
  package:
  - `streamline` — stores three typed slots accessed with `@`:
    - `@points`: an $`n \times 3`$ numeric matrix with columns `"X"`,
      `"Y"`, `"Z"` for the ordered coordinates of the $`n`$ points along
      the tract. `PointId` is implicit in row order and is no longer
      stored.
    - `@point_data`: a named list of numeric vectors of length $`n`$,
      holding per-point scalar attributes (e.g. fractional anisotropy at
      each point).
    - `@streamline_data`: a named list of numeric scalars (length-1
      vectors) holding per-streamline attributes (e.g. a tract-level
      weight or mean FA).
  - `bundle` — stores two typed slots:
    - `@streamlines`: a list of `streamline` objects. `StreamlineId` is
      implicit in list position and is no longer stored.
    - `@bundle_data`: a named list of bundle-level metadata (e.g. the
      affine transform used during tracking).
- **riot** no longer depends on **S7** directly; the S7 classes,
  constructors, predicates, and methods (`streamline()`,
  `is_streamline()`, `bundle()`, `is_bundle()`,
  [`format()`](https://rdrr.io/r/base/format.html),
  [`print()`](https://rdrr.io/r/base/print.html),
  [`length()`](https://rdrr.io/r/base/length.html), `[[`, `[`, …) are
  all provided by **fiber** and re-exported from there.
- **riot** now imports **fiber** instead of **S7**.
- [`read_bundle()`](https://tractoverse.github.io/riot/reference/read_bundle.md)
  returns a `streamline` when the file contains exactly one tract, and a
  `bundle` otherwise.
- [`write_bundle()`](https://tractoverse.github.io/riot/reference/write_bundle.md)
  accepts both `streamline` and `bundle` objects.
- The `readr` package is no longer a dependency.

### C++ layer: elimination of intermediate CSV files

- **Breaking change** (internal): the C++ reader functions (`ReadVTK`,
  `ReadVTP`, `ReadFDS`) no longer write a temporary CSV file. They now
  return a `cpp11::writable::list` directly to R, eliminating all
  temporary file I/O and the associated string-reference issues.
- The C++ writer functions (`WriteVTK`, `WriteVTP`, `WriteFDS`) no
  longer read from a temporary CSV. They now accept a `cpp11::list`
  directly from R.
- The helper `WriteCSV` (vtkPolyData → CSV) and `ReadCSV` (CSV →
  vtkPolyData) are replaced by `PolyDataToList` and `ListToPolyData`
  respectively, operating entirely in memory.

### VTK bindings delegated to `rvtk`

- VTK discovery, compilation flags, and pre-built static library
  distribution are now handled entirely by the
  [`rvtk`](https://CRAN.R-project.org/package=rvtk) package (now on
  CRAN). `rvtk` supplies pre-compiled VTK headers and libraries so that
  no manual VTK installation is required on most platforms: it honours a
  user-supplied `VTK_DIR` environment variable first, then tries
  Homebrew (macOS), `pkg-config` (macOS/Linux), and well-known system
  prefixes; on Windows it checks `VTK_DIR`, Rtools45 pacman, and common
  MSYS2 prefixes; if no suitable system VTK is found it downloads
  pre-built static libraries automatically from the `rvtk` GitHub
  releases.
- `rvtk` is listed as an `Imports` dependency; downstream packages no
  longer need to locate VTK themselves.

## riot 1.1.0

CRAN release: 2023-01-06

- Update VTK to `v9.2.4`;
- Avoid some prototype checks for `vtkzlib` when using LLVM Clang
  compiler.

## riot 1.0.0

CRAN release: 2022-05-10

In this first major release, we:

- Added support to read
  [MRtrix](https://mrtrix.readthedocs.io/en/latest/getting_started/image_data.html)
  `.tck/.tsf` file formats
  ([\#5](https://github.com/tractoverse/riot/issues/5)).
- Added support to read
  [TrackVis](https://trackvis.org/docs/?subsect=fileformat) `.trk` file
  formats ([\#5](https://github.com/tractoverse/riot/issues/5)).
- Use only one core to compile VTK for compliance with CRAN policy
  (thanks to Prof. B. Ripley).
- Added tilde expansion on file paths.

We make it the first major release as we consider that the most popular
tractography formats are now supported by **riot**. We chose by design
to support only VTK and medInria file formats for writing.

## riot 0.0.1

CRAN release: 2022-05-05

- Added a `NEWS.md` file to track changes to the package.
- Supports for reading from and writing to `.vtk`, `.vtp` and `.fds`
  file formats.
