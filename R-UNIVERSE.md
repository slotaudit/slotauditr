# Publishing slotauditr on R-universe (steps for the owner)

Checked against https://docs.r-universe.dev/publish/set-up.html on 2026-12-19; read that page again before you start, the service changes.

R-universe builds binaries of the package from GitHub and serves them at `https://slotaudit.r-universe.dev`, so people can install it with one line and without CRAN.

## 1. The package on GitHub

Done: https://github.com/slotaudit/slotauditr (the package is in the repository root). `R CMD check --as-cran` passes on macOS, Windows and three Ubuntu versions in this repository's Actions.

## 2. Create the registry repository

R-universe reads a list of packages from a repository named `<owner>.r-universe.dev` on the same GitHub account or organisation, **all lowercase**. For the organisation `slotaudit` that is:

```
https://github.com/slotaudit/slotaudit.r-universe.dev
```

Add one file to it, `packages.json`, in the root:

```json
[
  {
    "package": "slotauditr",
    "url": "https://github.com/slotaudit/slotauditr"
  }
]
```

The same content is in `packages.json` next to this file. `package` must equal the `Package:` field in `DESCRIPTION`; `url` must be a public Git URL. Optional fields are `subdir`, `branch` (a branch or tag, or `"*release"` for the latest GitHub release) and `metadata`.

## 3. Install the R-universe GitHub app

Install the R-universe app on the `slotaudit` organisation (https://github.com/apps/r-universe). It asks only for read and write access to commit statuses. Choose "All repositories" so later packages need no second install.

## 4. Wait for the first build

R-universe creates a monorepo `https://github.com/r-universe/slotaudit` where the builds run (Actions tab). The package usually shows up within about an hour at `https://slotaudit.r-universe.dev` once it builds on all platforms. Check the build log there if it does not.

## 5. Tell people how to install

After it is live, add the install line from the universe page to the README:

```r
install.packages("slotauditr", repos = c("https://slotaudit.r-universe.dev", "https://cloud.r-project.org"))
```

Until then the README installs with `remotes::install_github("slotaudit/slotauditr")`.

## Notes

- `roxygen2` was not available when the package was written: the `.Rd` files and `NAMESPACE` were written by hand to match the roxygen comments. Running `devtools::document()` once and reading the diff is worthwhile.
