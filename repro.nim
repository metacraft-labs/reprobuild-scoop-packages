import repro_project_dsl
import repro_dsl_stdlib/foreign_env

## Scoop realizations for package interfaces owned elsewhere.
##
## Every contribution pins the fingerprint of the interface it realizes, so
## a change to that interface fails here rather than silently provisioning
## against a shape that moved. The fingerprints below were recomputed
## against the current interfaces (reprobuild f1c24c41, reprobuild-packages
## 841891bc); all nine had gone stale since the previous recomputation.
##
## ## What `preferredVersion` means here, and why it is a floor
##
## Scoop buckets carry one version — whatever the bucket's maintainers last
## merged — and it moves. A contribution that pinned an exact version would
## break on the next bucket update, so these declare the floor the package
## interface needs and let the bucket supply whatever is at or above it.
## That is the trade this realization exists to offer: it is the fast path,
## not the reproducible one. The from-source realizations in
## `reprobuild-packages/packages/source/` are the reproducible ones, and
## they pin exact versions and digests.

provisioningFor "bash":
  interfaceFingerprint "2df0cc8d7d9f6c4c315a70285271073e6b76ef48d4658b8bc5ad3a44d5ce72ff"
  contributor "github:metacraft-labs/reprobuild-scoop-packages"
  scoopApp bucket = "main", app = "git", preferredVersion = ">=2",
    executablePath = "bin/bash.exe",
    requiresExecutionProfileChecksum = false

provisioningFor "busybox":
  interfaceFingerprint "405d24965128e720003d633e1e635a2f8f4a290c8b64968511166c8ceb6c0432"
  contributor "github:metacraft-labs/reprobuild-scoop-packages"
  scoopApp bucket = "main", app = "busybox", preferredVersion = ">=5300",
    executablePath = "busybox.exe",
    requiresExecutionProfileChecksum = false

provisioningFor "cmake":
  interfaceFingerprint "46e387d9a093ed42f24c20b5c4d647ca6af7d429604aa7012befa6c83267bd35"
  contributor "github:metacraft-labs/reprobuild-scoop-packages"
  scoopApp bucket = "main", app = "cmake", preferredVersion = ">=3.20",
    executablePath = "bin/cmake.exe",
    requiresExecutionProfileChecksum = false

provisioningFor "llvm":
  interfaceFingerprint "6d5d82b5ae0c070ca59169c28d6c0f21e08c0cc4039653d272a7dc0dc5fe0cbd"
  contributor "github:metacraft-labs/reprobuild-scoop-packages"
  scoopApp bucket = "main", app = "llvm", preferredVersion = ">=21",
    executablePath = "bin/llvm-config.exe",
    requiresExecutionProfileChecksum = false

## Agent Harbor's pinned CLI tool tier.
##
## Five of its eight entries have a `main`-bucket manifest, and all five
## install flat with the command at the app root — `just` and `taplo` and
## `prek` from a zip whose only member is the exe, `jq` and `shfmt` as a
## bare renamed download. So `executablePath` is just the file name in each
## case, with no `bin/` and no extract directory.
##
## The three without a manifest are `cargo-nextest`, `cargo-sort` and
## `addlicense`. Scoop's `main` bucket carries none of them, and the
## `extras` bucket carries none either, so there is no fast path to
## contribute: those three have the from-source realization and the
## upstream release binary, and nothing here. That is a gap in the bucket,
## not in this catalog, and adding a contribution that named a manifest
## which does not exist would turn a missing fast path into a resolution
## failure.

provisioningFor "just":
  interfaceFingerprint "5b32e1533f04e26a88cb37c996cafbe3b158278dc61c354c436df050538da7c5"
  contributor "github:metacraft-labs/reprobuild-scoop-packages"
  scoopApp bucket = "main", app = "just", preferredVersion = ">=1.51",
    executablePath = "just.exe",
    requiresExecutionProfileChecksum = false

provisioningFor "jq":
  interfaceFingerprint "8e0baf4cbd6c8efee6319b6a7e18a8fd1ff01f7ee85da09f188b8a8b4a1f91f5"
  contributor "github:metacraft-labs/reprobuild-scoop-packages"
  scoopApp bucket = "main", app = "jq", preferredVersion = ">=1.7",
    executablePath = "jq.exe",
    requiresExecutionProfileChecksum = false

provisioningFor "shfmt":
  interfaceFingerprint "45c5883f9beb1642679157e6a47c5070b4fc9ffaa00f6a2da9310f2609cf0c65"
  contributor "github:metacraft-labs/reprobuild-scoop-packages"
  scoopApp bucket = "main", app = "shfmt", preferredVersion = ">=3.12",
    executablePath = "shfmt.exe",
    requiresExecutionProfileChecksum = false

provisioningFor "taplo":
  interfaceFingerprint "dfc56e974883b57ed42d120d10a2b9a6fc1911c8aac28e60f4329712f855d571"
  contributor "github:metacraft-labs/reprobuild-scoop-packages"
  scoopApp bucket = "main", app = "taplo", preferredVersion = ">=0.10",
    executablePath = "taplo.exe",
    requiresExecutionProfileChecksum = false

provisioningFor "prek":
  interfaceFingerprint "95c1c76e688d2ee33f02a9754245be950fb87984a622edb286a57f9324e37b2d"
  contributor "github:metacraft-labs/reprobuild-scoop-packages"
  scoopApp bucket = "main", app = "prek", preferredVersion = ">=0.3",
    executablePath = "prek.exe",
    requiresExecutionProfileChecksum = false

package reprobuildScoopPackages:
  devEnv:
    # Reuse the workspace toolchain until native provisioning replaces the flake.
    when not defined(windows):
      useFlakeDevShell("..")
    task "test",
      command = "nim c -r --nimcache:build/nimcache-scoop-catalog --out:build/test-scoop-catalog tests/test_scoop_catalog.nim",
      description = "Validate the Scoop contribution catalog"
