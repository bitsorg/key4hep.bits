package: defaults-key4hep
version: v1
# key4hep group overlay — compose with:  --defaults key4hep[::gcc15::opt]
# Inherits the shared build env + package_family from stacks.bits. The release
# comes from the command line (--set release=LCG_110); `main` is only the default.
variables:
  # Also declared in stacks.bits' defaults-release.sh, and needed here as well:
  # the provider overrides below are expanded on the FIRST defaults pass, before
  # stacks.bits is on BITS_PATH, and an unresolved %(...)s there is fatal. This
  # overlay comes later in the chain, so these are the values that take effect —
  # keep them in step with the base.
  #   release        where this publishes: the CVMFS {release} path segment
  #   lcg_branch     the recipe pool, the release's unless set
  #   stacks_branch  the policy layer, trunk unless set
  # All export: false, so a --set of them stays out of env. That makes `release`
  # hash-neutral — except for lcg-view, whose version_from: release makes the
  # release its version. `lcg_branch` and `stacks_branch` do move hashes, each
  # through the text it selects: recipes for one, this base's env: and
  # package_family for the other.
  release:
    value: main
    export: false
  lcg_branch:
    value: "%(release)s"
    export: false
  stacks_branch:
    value: main
    export: false

requires:
  - stacks.bits

overrides:
  # Recipe pool and policy layer, each at the branch its own variable names.
  lcg.bits:
    tag: "%(lcg_branch)s"
  stacks.bits:
    tag: "%(stacks_branch)s"
  # Key4hep's versions (lcgcmake's key4hep toolchain) of packages other stacks share:
  # set here so the externals build and SHiP keep the pool's.
  marlin:
    version: "01.19.07"
    tag: "v01-19-07"
  conddbmysql:
    version: "0.10"
    tag: "CondDBMySQL_ILC-0-10"
  genfit:
    version: "2.3.0"
    sources:
      - https://lcgpackages.web.cern.ch/tarFiles/sources/GenFit-2.3.0.tar.gz

# The key4hep CVMFS namespace and layout are in cvmfs.yaml.
---
