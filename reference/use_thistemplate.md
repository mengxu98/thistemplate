# Use thistemplate theme for pkgdown

This function automatically sets up the `thistemplate` theme for your
package's pkgdown site. It will:

1.  Create or update `_pkgdown.yml` with the necessary template
    configuration

2.  Add `thistemplate` to the `Config/Needs/website` field in
    DESCRIPTION

3.  Use the package's GitHub URL when available

## Usage

``` r
use_thistemplate()
```

## Value

Invisibly returns `TRUE` after updating the package configuration.
