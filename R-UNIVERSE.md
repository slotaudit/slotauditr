# Publishing slotauditr on R-universe (steps for the owner)

DRAFT for review. Nothing here has been done: no repository was created and nothing was pushed.
Checked against https://docs.r-universe.dev/publish/set-up.html on 2026-12-19; read that page again before you start, the service changes.

R-universe builds binaries of the package from GitHub and serves it at `https://matzedoon.r-universe.dev`, so people can install it with one line and without CRAN.

## 1. Put the package on GitHub

Create the public repository `Matzedoon/slotauditr` and push the contents of this folder (`D:\slotaudit-oss\slotauditr`) to it. The `URL` and `BugReports` fields in `DESCRIPTION` already point there. The package must be in the repository root (otherwise add a `subdir` field below).

## 2. Create the registry repository

R-universe reads a list of packages from a repository named `<username>.r-universe.dev` on the same GitHub account, **all lowercase**. For the account `Matzedoon` that is:

```
https://github.com/Matzedoon/matzedoon.r-universe.dev
```

(Not `Matzedoon.r-universe.dev` with capitals: the docs say the name is lowercase, and the universe address `https://matzedoon.r-universe.dev` is case-insensitive.) Each GitHub user gets one universe.

Add one file to it, `packages.json`, in the root:

```json
[
  {
    "package": "slotauditr",
    "url": "https://github.com/Matzedoon/slotauditr"
  }
]
```

The same content, without the pretty-printing, is in `packages.json` next to this file: `[{"package":"slotauditr","url":"https://github.com/Matzedoon/slotauditr"}]`. `package` must equal the `Package:` field in `DESCRIPTION`; `url` must be a public Git URL. Optional fields are `subdir`, `branch` (a branch or tag, or `"*release"` for the latest GitHub release) and `metadata`.

## 3. Install the R-universe GitHub app

Install the R-universe app on the `Matzedoon` account (https://github.com/apps/r-universe). It asks only for read and write access to commit statuses. Choose "All repositories" so later packages need no second install.

## 4. Wait for the first build

R-universe creates a monorepo `https://github.com/r-universe/matzedoon` where the builds run (Actions tab). The package usually shows up within about an hour at `https://matzedoon.r-universe.dev` once it builds on all platforms. Check the build log there if it does not.

## 5. Tell people how to install

After it is live, copy the install lines from the universe page into the README (replace the GitHub-only line):

```r
install.packages("slotauditr", repos = c("https://matzedoon.r-universe.dev", "https://cloud.r-project.org"))
```

Until then the README installs with `remotes::install_github("Matzedoon/slotauditr")`.

## Before you publish

- Run `R CMD check` on a machine with R (the workflow in `.github/workflows/R-CMD-check.yaml` does this on GitHub after the first push). It has not been run: R is not installed on the machine this was built on.
- `roxygen2` was not available either: the `.Rd` files and `NAMESPACE` were written by hand to match the roxygen comments. Run `devtools::document()` once and look at the diff.
- The README is marked DRAFT for review.
