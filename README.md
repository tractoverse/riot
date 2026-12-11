

<!-- README.md is generated from README.qmd. Please edit that file -->

# riot <a href="https://tractoverse.github.io/riot/"><img src="man/figures/logo.png" align="right" height="139" alt="riot website" /></a>

<!-- badges: start -->

[![R-CMD-check](https://github.com/tractoverse/riot/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/tractoverse/riot/actions/workflows/R-CMD-check.yaml)
[![Codecov test
coverage](https://codecov.io/gh/tractoverse/riot/graph/badge.svg)](https://app.codecov.io/gh/tractoverse/riot)
[![pkgdown](https://github.com/tractoverse/riot/actions/workflows/pkgdown.yaml/badge.svg)](https://github.com/tractoverse/riot/actions/workflows/pkgdown.yaml)
[![CRAN
status](https://www.r-pkg.org/badges/version/riot)](https://CRAN.R-project.org/package=riot)
<!-- badges: end -->

## Overview

The [**riot**](https://tractoverse.github.io/riot/) (R Input/Output for
Tractography) package provides an R interface for importing and
exporting tractography data to and from `R`. Currently supported
importing formats are:

- native [VTK](https://vtk.org) `.vtk` and `.vtp` files;
- [medInria](https://gitlab.inria.fr/visages/medinria-public) `.fds`
  files;
- [MRtrix](https://mrtrix.readthedocs.io/en/latest/getting_started/image_data.html)
  `.tck/.tsf` files;
- [TrackVis](https://trackvis.org/docs/?subsect=fileformat) `.trk`
  files; and,
- [TrackVis](https://trackvis.org/docs/?subsect=fileformat) `.trx`,
  [DIPY](https://docs.dipy.org/) `.dpy`, and `.fib` files through the
  ‘DIPY’ Python library.

The package reads tractography data into S7 objects defined by the
[{fiber}](https://tractoverse.github.io/fiber/) package:

- `streamline` — a single fibre tract stored in three typed slots:
  `@points` (an $n \times 3$ matrix with columns `X`, `Y`, `Z`),
  `@point_data` (a named list of per-point numeric vectors,
  e.g. diffusion metrics sampled at every point), and `@streamline_data`
  (a named list of per-streamline scalar attributes).
- `bundle` — an ordered collection of `streamline` objects in
  `@streamlines`, plus optional bundle-level metadata in `@bundle_data`.

`read_bundle()` returns a `streamline` when the file contains a single
tract and a `bundle` otherwise. The optional `bundle_data` argument lets
you attach a named list of bundle-level metadata (e.g. subject ID,
hemisphere, or affine transform) directly at import time: the list is
stored in the `@bundle_data` slot of the returned `bundle`.

The package also allows to write bundles back into the following
exporting formats:

- native [VTK](https://vtk.org) `.vtk` and `.vtp` files; or,
- [medInria](https://gitlab.inria.fr/visages/medinria-public) `.fds`
  files;
- `.trk`, `.tck`, `.trx`, `.fib`, and `.dpy` files through the ‘DIPY’
  Python library (requires a reference image).

A guided tour of the package is available in the `vignette("riot")`
vignette, and the internal design is described in the developer-oriented
`vignette("riot-api")` vignette.

## Installation

You can install the released version of
[**riot**](https://tractoverse.github.io/riot/) from
[CRAN](https://cran.r-project.org) with:

``` r
install.packages("riot")
```

Alternatively you can install the development version of
[**riot**](https://tractoverse.github.io/riot/) from
[GitHub](https://github.com/) with:

``` r
# install.packages("remotes")
remotes::install_github("tractoverse/riot")
```

## Example

``` r
library(riot)
```

### Native [VTK](https://vtk.org) `.vtk` and `.vtp` files

``` r
uf_left_vtk <- read_bundle(system.file(
  "extdata",
  "UF_left.vtk",
  package = "riot"
))
uf_left_vtk
#> 
#> ── Object of class `fiber::bundle()` with 2042 streamlines and [9–33] points per streamline. ──
#> 
#> • Point attributes: none
#> • Streamline attributes: none
#> • Bundle attributes: none
#> 
```

``` r
uf_left_vtp <- read_bundle(system.file(
  "extdata",
  "UF_left.vtp",
  package = "riot"
))
uf_left_vtp
#> 
#> ── Object of class `fiber::bundle()` with 2042 streamlines and [9–33] points per streamline. ──
#> 
#> • Point attributes: none
#> • Streamline attributes: none
#> • Bundle attributes: none
#> 
```

### [medInria](https://gitlab.inria.fr/visages/medinria-public) `.fds` files

``` r
uf_left_fds <- read_bundle(system.file(
  "extdata",
  "UF_left.fds",
  package = "riot"
))
uf_left_fds
#> 
#> ── Object of class `fiber::bundle()` with 2042 streamlines and [9–33] points per streamline. ──
#> 
#> • Point attributes: none
#> • Streamline attributes: none
#> • Bundle attributes: none
#> 
```

### [MRtrix](https://mrtrix.readthedocs.io/en/latest/getting_started/image_data.html) `.tck/.tsf` files

``` r
af_left_tck <- read_bundle(system.file(
  "extdata",
  "AF_left.tck",
  package = "riot"
))
af_left_tck
#> 
#> ── Object of class `fiber::bundle()` with 5000 streamlines and [8–54] points per streamline. ──
#> 
#> • Point attributes: none
#> • Streamline attributes: none
#> • Bundle attributes: none
#> 
```

### [TrackVis](https://trackvis.org/docs/?subsect=fileformat) `.trk` files

``` r
cc_mid_trk <- read_bundle(system.file(
  "extdata",
  "CCMid.trk",
  package = "riot"
))
cc_mid_trk
#> 
#> ── Object of class `fiber::bundle()` with 525 streamlines and [29–270] points per streamline. ──
#> 
#> • Point attributes: none
#> • Streamline attributes: none
#> • Bundle attributes: none
#> 
```

### Attaching bundle-level metadata with `bundle_data`

``` r
uf_left_meta <- read_bundle(
  system.file("extdata", "UF_left.vtk", package = "riot"),
  bundle_data = list(subject = "sub-01", hemisphere = "left")
)
uf_left_meta@bundle_data
#> $subject
#> [1] "sub-01"
#> 
#> $hemisphere
#> [1] "left"
```

## Dependencies

### fiber

**riot** relies on the [**fiber**](https://tractoverse.github.io/fiber/)
package for the S7 classes `streamline` and `bundle` that represent
tractography data in R, as well as the constructors, predicates, and
geometry methods that operate on them. **riot** does not depend on
**S7** directly.

### VTK

Since version 1.2.0, **riot** delegates all VTK linkage to the
[**rvtk**](https://github.com/astamm/rvtk) infrastructure package. **VTK
is not a system requirement**: neither for **riot** nor for **rvtk**. At
install time, **rvtk** searches for a pre-installed VTK in the following
order:

1.  `VTK_DIR` environment variable (highest priority).
2.  [Homebrew](https://brew.sh) — macOS only (`brew install vtk`).
3.  `pkg-config` — macOS and Linux.
4.  Well-known system prefix paths (`/usr`, `/usr/local`) — Linux.
5.  Rtools42+ pacman package for the active MSYS2 environment
    (e.g. `mingw-w64-ucrt-x86_64-vtk` for UCRT64) — Windows.

If no pre-installed VTK is found, **rvtk** automatically downloads a
pre-compiled static or shared VTK build from its [GitHub
releases](https://github.com/astamm/rvtk/releases), so no manual VTK
installation is ever required.

### TinyXML-2

**riot** bundles [TinyXML-2](https://github.com/leethomason/tinyxml2).
`tinyxml2.cpp` has been modified in three ways:

- the use of `stdout` and `printf` was avoided, as per *Writing R
  Extensions* manual recommendations, because `R` has its own
  input/output mechanism for writing to the console;
- the `fseeko64`/`ftello64` pair is only selected on Linux systems that
  provide those LFS64 aliases — i.e. under glibc — since they were
  removed in musl libc \>= 1.2.4; all other platforms (including musl)
  fall back to the standard `fseeko`/`ftello`;
- two upstream defensive fixes are folded in: a null-pointer guard in
  `XMLDocument::DeleteNode()` and a null-`format` guard in the
  `TIXML_VSCPRINTF` shim (see `inst/brand/NOTICE` for the upstream
  commit references).

## Acknowledgements

The authors would like to thank Tim Schäfer, the author of the
[**freesurferformats**](https://CRAN.R-project.org/package=freesurferformats)
package, for his helpful code to read
[MRtrix](https://mrtrix.readthedocs.io/en/latest/getting_started/image_data.html)
and [TrackVis](https://trackvis.org/docs/?subsect=fileformat)
tractography file formats.
