## Resubmission

This is a resubmission. riot 1.2.2 was returned by the CRAN auto-check
service with one warning on `r-release-macos-x86_64`, now addressed in 1.2.3:

* **macOS x86_64 link-time WARN (fixed):** riot links the pre-built static
  VTK archives supplied by rvtk. The archives built for rvtk 0.3.0 targeted
  macOS 13.0 (`CMAKE_OSX_DEPLOYMENT_TARGET=13.0`), while CRAN's
  `r-release-macos-x86_64` flavor builds R with an 11.0 deployment target,
  producing ~1200 lines of
  `ld: warning: object file ... was built for newer macOS version (13.0) than
  being linked (11.0)`. rvtk 0.3.1 rebuilds the macOS x86_64 archive with an
  11.0 deployment target (the arm64 archive stays at 13.0, matching the arm64
  R build) and asserts the resulting `minos` before packaging. riot now
  requires `rvtk (>= 0.3.1)` so installs resolve the corrected archives.
* **Ubuntu 22.04 load failure (fixed):** the same rvtk 0.3.1 release rebuilds
  the Linux x86_64 and aarch64 pre-built archives on the Ubuntu 22.04
  baseline (GCC 11 / glibc 2.35) instead of Ubuntu 24.04 (GCC 13 / glibc
  2.39). The previous archives failed to load on Ubuntu 22.04 with an
  undefined libstdc++ internal symbol (`__try_use_facet`); this was reported
  for x86_64 after the 1.2.2 submission and is fixed by the baseline rebuild.

Carried forward from 1.2.2 (already fixed, still in this release):

* **musl compile error:** the bundled TinyXML-2 selected the non-standard
  `fseeko64`/`ftello64` LFS64 aliases on 64-bit Unix, which musl libc >= 1.2.4
  no longer provides. Those aliases are now used only under glibc
  (`__GLIBC__`); everywhere else (musl, BSD, Apple, 32-bit Unix) the code uses
  the standard `fseeko`/`ftello`. The fix was verified by compiling the
  bundled sources in a musl x86_64 container (alpine; the failing
  configuration) and a glibc x86_64 container (debian), and a musl compile
  gate was added to riot's CI to keep it fixed.
* **URL NOTE:** `https://med.inria.fr` times out in CRAN incoming checks. All
  references now point to
  `https://gitlab.inria.fr/visages/medinria-public`.
* The `clang-UBSAN` additional check only failed against the pre-fix rvtk VTK
  archives (the report predates the rvtk 0.3.0 archive rebuild by ~2 hours);
  CRAN's own pretest now reports `clang-san: OK`. As belt-and-braces, riot now
  guards against a null VTK points data array in both the reader and the
  writer instead of dereferencing it.

riot 1.2.1 was itself a bug-fix and dependency-bound update on the
modernised 1.2.0 (which was archived from CRAN):

* The S7 data model (classes `streamline` and `bundle`) has moved to the
  [fiber](https://CRAN.R-project.org/package=fiber) package (now a CRAN
  dependency) and riot re-exports it.
* `read_tractogram()` / `write_tractogram()` were renamed to
  `read_bundle()` / `write_bundle()`.
* VTK support is now delegated to the
  [rvtk](https://CRAN.R-project.org/package=rvtk) package (now on CRAN),
  which supplies pre-compiled VTK libraries at install time; riot no longer
  bundles VTK sources. riot required rvtk (>= 0.3.0), the first release whose
  `configure` detects a clang + libc++ compiler (as used by CRAN's
  `r-devel-linux-x86_64-fedora-clang` flavor) and selects the matching
  libc++-built Linux archive instead of the GCC/libstdc++ one. riot links an
  explicit subset of VTK modules (the I/O and Common modules riot actually
  uses) via `rvtk::LdFlagsFile(modules = ...)`, which keeps the link small and
  the resulting package portable.
* Two new vignettes document the user-facing API and the internal design.

## Test environments

**Local:**
* macOS (arm64), R 4.6.2

**Continuous integration via GitHub Actions (`R-CMD-check.yaml`):**
* macOS latest, R release, Homebrew VTK
* Windows latest, R release
* Ubuntu latest, R devel
* Ubuntu latest, R release
* Ubuntu latest, R oldrel-1
* Ubuntu latest, R release, VTK built from source

**rvtk-CI matrix (`rvtk-check.yaml`)** — riot is the canonical downstream
consumer of the `rvtk` development version (`astamm/rvtk@main`). This
workflow checks riot against the rvtk module-availability and pre-built
archive contract on the same platform × VTK-supply matrix as rvtk's own
`riot-check` workflow (system / prebuilt-static / prebuilt-shared /
built-shared on macOS, Windows, Linux devel/release/oldrel-1, plus a
clang + libc++ leg that asserts riot links the libc++-built archive). It
round-trips riot's real shipped VTK files (`UF_left.vtk` / `UF_left.vtp`),
so a regression in rvtk's archives or flags fails riot's CI before it can
reach CRAN users. The rvtk 0.3.1 archives this release depends on are built
and audited at the corrected baselines (Ubuntu 22.04 for Linux x86_64/aarch64,
11.0 deployment target for macOS x86_64) by rvtk's own `prebuilt-audit`
workflow.

"Installed size" notes are expected: the package links pre-compiled static
VTK libraries supplied by `rvtk` at install time; these are not
re-distributed with the tarball.

## R CMD check results

* Local: `R CMD check --as-cran` — 0 errors, 0 warnings, 0 notes (one HTML
  note is an artifact of Tidy not being available locally and does not occur
  on CRAN or CI).
* GitHub Actions `R-CMD-check`: 0 errors, 0 warnings across the matrix above
  (`--no-manual`, `--compact-vignettes=gs+qpdf`).
* R-hub Windows (R-devel): 0 errors, 0 warnings, 0 notes.
* R-hub sanitizer legs (`clang-asan`, `clang-ubsan`) were run on the merged
  UB fix but stalled in R-hub's linux-container queue; the fix was instead
  verified locally with UBSan (see below).

## Additional checks (CRAN auto-check on the 1.2.1 submission)

* `clang-UBSAN`: the SEGV in `vtkPoints::InsertNextPoint` was caused by a
  null internal data array in the pre-0.3.0 rvtk VTK archives, which were
  rebuilt (Dec 3 2026) with the vtkPoints constructor fully initializing its
  data array. The log predates that rebuild. CRAN's own pretest on 1.2.1
  reports `clang-san: OK`, and riot additionally guards against a null points
  array in both reader and writer.
* `musl`: compile failure on `fseeko64`/`ftello64` in the bundled TinyXML-2,
  fixed in 1.2.2 (see Resubmission note above).
* `r-release-macos-*` WARNs on 1.2.0 were stale logs (pre-fix darwin
  archives with a newer macOS deployment target); the archives were rebuilt
  with target 13.0 for rvtk 0.3.0, and rvtk 0.3.1 further rebuilds the
  x86_64 archive at 11.0 to match CRAN's `r-release-macos-x86_64` builder
  exactly (see Resubmission note above).

## Notes for CRAN reviewers

* The only vendored/bundled third-party source is TinyXML-2 (zlib license,
  license header retained, modified to avoid `printf`/`stdout` per the
  *Writing R Extensions* manual, and to fold in two upstream defensive fixes:
  a null-pointer guard in `XMLDocument::DeleteNode()` and a null-`format`
  guard in the `TIXML_VSCPRINTF` shim; provenance recorded in
  `inst/brand/NOTICE`). VTK is linked (not vendored) via the
  `rvtk` package under its BSD-3-Clause license. Provenance records are in
  `LICENSE.md` and `inst/brand/NOTICE`.
* The rvtk dependency passes all CRAN check flavors: rvtk 0.3.1 (the
  required version, `rvtk (>= 0.3.1)`) passes all CRAN flavors, including
  `r-devel-linux-x86_64-fedora-clang`; the v9.7.2 pre-built archives are
  built and audited on the exact baselines CRAN's linux/macOS flavors link
  against (refer to rvtk 0.3.1's own CRAN submission notes). Early win-builder
  /R-hub runs against rvtk 0.1.3 were affected by issues in that older
  release (not by riot); the current R-hub Windows leg passes with the
  `local::.` workaround in place.
* A null-pointer issue in the VTK reader (string point-data arrays) found by
  the clang-asan/clang-ubsan legs was fixed. The fix was verified locally on
  macOS (arm64): building the pre-fix snapshot with `-fsanitize=undefined`
  reproduces the exact failure (`runtime error: member call on null pointer
  of type 'vtkAbstractArray'` at `bundleReaders.cpp:221`), while the
  post-fix snapshot (PR #20) passes the same string-array reproducer and the
  full test suite (128/128) under UBSan with no reports.
* CRAN's `r-devel-linux-x86_64-fedora-clang` flavor compiles packages with
  clang, which targets libc++, while the pre-built VTK static archives rvtk
  supplied before 0.3.0 were built with GCC/libstdc++. To remove that ABI risk,
  rvtk now ships a clang/libc++-built variant of the Linux x86_64 archive and
  its `configure` selects it automatically when the build compiler targets
  libc++. riot's CI runs dedicated legs that install rvtk and riot with a
  clang + libc++ toolchain — `rvtk-check` against the rvtk development line
  and the `R-CMD-check` matrix against the released CRAN package — and assert
  the libc++ archive is the one that was linked.
* DIPY-backed formats (`.trx`, `.fib`, `.dpy`) require an optional Python
  environment with the `dipy` package, provisioned automatically by
  `reticulate` on first use; they are covered by tests only when such an
  environment is available.
