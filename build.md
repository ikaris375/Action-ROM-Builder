# Acer One 8 T4-82L LineageOS build log

This file is the running engineering log for the T482L LineageOS 18.1 bring-up.
Update it whenever device configuration, vendor files, build workflows, or test
results change.

## Target and source baseline

- Device: Acer One 8 T4-82L, device codename `t482l`, MediaTek MT6761.
- ROM target: LineageOS 18.1 / Android 11 (`lineage-18.1`).
- Kernel target: Acer 4.9.190 tree, `acer_t482l_defconfig`, repo
  `ikaris375/acer-one-8-t482l-kernel-working`, path `kernel/acer/mt6761`.
- Stock vendor baseline: Android 10 / vendor API and VNDK level 29.
- Known stock boot format: v2 header, 2048-byte pages, base `0x40000000`,
  kernel offset `0x00080000`, ramdisk offset `0x11b00000`, DTB offset
  `0x07880000`. Boot and recovery partitions are each 32 MiB.

## Work log — 2026-12-08

1. Inspected the downloaded GitHub Actions log archive
   `logs_129554316551.zip`. Checkout and dependency installation succeeded;
   kernel compilation stopped in `mm/swap_state.c` while compiling the arm64
   atomic exchange in `arch/arm64/include/asm/cmpxchg.h`. GCC reported
   `-Werror=array-bounds` for `swapin_readahead_hits` (`atomic_t`). This is a
   legacy-kernel/GCC warning promoted by `mm/Makefile`'s directory-level
   `-Werror`; the many later warnings are not the first failure.
2. Updated the builder kernel workflow to pass
   `KCFLAGS=-Wno-error=array-bounds -Wno-error=maybe-uninitialized`. The
   specific array-bounds override is intended to neutralize this warning while
   preserving unrelated warning diagnostics. A new Actions run is still needed
   to confirm the fix.
3. Found the stock vendor image at `gpu-work/stock/vendor.img`. Its SHA-256 is
   `27bdd9a34296ece93d1e008a81ebae1abb1f0468b497f72e9295a80979123aa8`; its
   vendor build fingerprint is
   `Acer/Acer_One8-T4-82L/AcerOne8T482L:10/QP1A.190711.020/1637807355:user/release-keys`.
4. Initially extracted the image into a temporary local baseline at
   `lineageos-t482l/vendor/acer/t482l-stock-extracted-baseline/proprietary`
   (about 347 MiB). Generated a
   `t482l-vendor.mk` with 1,593 copy entries and a matching
   `proprietary-files.txt`. Stock build properties, precompiled SELinux policy,
   VINTF manifest duplicate, and preoptimized `.odex`/`.vdex`/`.art` files were
   excluded. This generated tree was retained as a comparison archive, not the
   selected vendor source.
5. Expanded `device/acer/t482l` with the stock VINTF manifest, a boot fstab
   extracted from the stock ramdisk, a captured DTB image, MTK platform flags,
   32 MiB boot/recovery sizes, VNDK 29 settings, and Lineage product metadata.
   These settings are an initial bring-up configuration, not yet validated by a
   complete Android build or device boot.
6. Updated the ROM workflow to accept a vendor-tree URL or a vendor tree
   present in the checked-out workspace. It now stops with a clear error when
   neither is provided.
7. Inspected `codebht/android_vendor_acer_T482L` on `lineage-20.0`. Its
   generated vendor makefile and Soong modules contain 1,293 files; comparison
   with the stock vendor image found 1,247 byte-identical files, 35 differing
   files, and 11 files absent from that image. This is a stronger starting
   point than the temporary broad copy list, but the branch still requires an
   Android 11 build and runtime validation.
8. The user-created `ikaris375/acer-t482l-vendor` repository was empty. Staged
   the upstream tree locally with `upstream` pointing to `codebht`, created a
   `lineage-18.1` branch for the user's fork, and added vendor-specific
   provenance/validation notes in that repository's `build.md`. Published
   vendor branch commit `9ac20ff` to the user's fork over authenticated SSH.
9. Updated the device tree and ROM workflow to use the vendor path
   `vendor/acer/AcerOne8T482L` and default to the user's vendor fork's
   `lineage-18.1` branch.
10. Added a second vendor-log commit and verified the fork's branch ref at
    `2683cbbf86c1d2678ae6770bf486b842f93660cc`. The vendor tree is now
    synchronized to the fork; no ROM or boot image has been built yet.
11. Merged the remote builder commits `22cc2c4` and `f37df73`, preserving the
    kernel workflow's source-change trigger and keeping this device/vendor
    setup on top. Published builder merge commit `02031ec` to `main`. The push
    started kernel CI run `47927946500`; checkout, dependencies, and source
    fetch have passed, with compilation still in progress at log update time.
12. Inspected the ROM workflow's empty run (`47927942057`). GitHub's annotation
    identified the validation failure: `runner.temp` was referenced from the
    job-level `env`, where the `runner` context is unavailable. Moved
    `LINEAGE_DIR` to the individual steps' `env` blocks. This corrects workflow
    validation; it has not yet run a full Android source sync or ROM build.
13. Inspected the newer downloaded archive `logs_129577300897.zip`. This is
    the 4.9 kernel workflow, not the ROM workflow. Compilation stopped in
    `drivers/misc/mediatek/accdet/mt6357/accdet.c` because GCC promoted eight
    `strncat`/`stringop-overflow` warnings to errors. Added
    `-Wno-error=stringop-overflow` to the kernel build's existing targeted
    warning overrides; a rerun is needed to expose any later compiler issues.
14. The screenshot of ROM run `47928567542` confirms it used commit `c9c8176`,
    before the runner-context fix at `3a5dbc7`, so that run cannot validate the
    fix. The ROM workflow is currently manually dispatched; it still needs a
    new `workflow_dispatch` run to validate job creation and proceed to build.
15. Inspected the follow-up kernel archive `logs_129583648661.zip` from run
    `47930324518`. Dependency installation and kernel source fetch passed. The
    build progressed further than the previous run, then stopped because
    `IS_MTK_LP_SYS_HANDLE_VALID` in
    `drivers/misc/mediatek/base/power/spm/common/mtk_lp_sysfs.h:94` triggered
    `-Werror=misleading-indentation` while compiling `mtk_idle_sysfs.c`. No
    kernel image or boot image was produced. The next build attempt must either
    clarify the macro's conditional with braces in the kernel source or make
    this legacy warning non-fatal; choose the source fix if the kernel fork is
    available for editing.
16. Fixed `IS_MTK_LP_SYS_HANDLE_VALID` in the Acer 4.9 kernel fork. It now
    evaluates the argument once and returns `(Po != NULL) &&
    (Po->_current != NULL)`, preserving its behavior without the misleading
    indentation. Pushed kernel commit
    `f8c7739e1bcfb7d848a5bfa073e14ed19925cf6b`; the builder workflow is now
    pinned to that exact kernel revision for the next CI build.
17. Pushed builder commit `1283d55` to pin the kernel fetch to the fixed source
    SHA and trigger kernel run `47935782662`. At the user's request, stopped
    monitoring before completion. The last observed status was in progress;
    no success, failure, or artifact result has been confirmed yet.
18. The subsequently downloaded archive `logs_129598073713.zip` is from that
    kernel run and confirms the sysfs fix compiled past the previous failure.
    Compilation then stopped at
    `drivers/pinctrl/mediatek/pinctrl-mtk-common.h:367` because the declaration
    used `const const`, diagnosed as `-Werror=duplicate-decl-specifier`. Removed
    the duplicate qualifier and pushed kernel commit
    `ba7cd0ff6635e851edf81aa44bcf8af42bcb9343`. Updated the builder pin to this
    revision to trigger a rebuild with both source fixes.
19. Pushed builder commit `60c1f61`, pinning the kernel workflow to
    `ba7cd0ff6635e851edf81aa44bcf8af42bcb9343`. This started kernel run
    `47940214933`. At the user's request, monitoring was stopped before a final
    status or artifact result could be confirmed.
20. Inspected `logs_129609697637.zip`, the failed kernel run after both prior
    source fixes. Compilation reached the MediaTek Wi-Fi SDIO driver and failed
    on `-Werror=misleading-indentation` in the CCCR read loop of
    `drivers/misc/mediatek/connectivity/common/common_main/linux/hif_sdio.c`.
    Added braces around the read-error `if/else`, keeping the existing
    unconditional `cccr_value` reset outside the branches. Pushed kernel commit
    `a978ec1d8af27143312446bef9812c657578bd1d` and pinned the builder workflow
    to it to restart CI. Confirmed new kernel run `48057309629` is in progress
    on builder commit `adf2264`.
21. Inspected `logs_129916544980.zip`. The build compiled past the prior SDIO
    failure and stopped in WLAN `wlanCfgParse`: three calls cleared the
    `int8_t *apcArgv[WLAN_CFG_ARGV_MAX]` array with only `WLAN_CFG_ARGV_MAX`
    bytes. Changed those clears to `sizeof(apcArgv)`, so all pointer elements
    are reset. Pushed kernel commit
    `69fac52d0fd142df73f8397cebd2856954edadc5` and pinned the builder workflow
    to that revision to trigger the next kernel build. Confirmed run
    `48059986420` is in progress on builder commit `06fea55`.
22. Inspected `logs_129923745950.zip`. The build passed the pointer-array fix
    and failed in `compat_priv()` with `-Werror=uninitialized` for
    `iwp.length` and `iwp.flags`: the function retested request flags after
    invoking a callback, which may change them before copyback. Captured the
    initial compat decision once, reused it for setup and copyback, and zero-
    initialized `iwp`. Pushed kernel commit
    `0a06e16ade5eafde7f11336a4553978969ec6f31` and pinned the builder to it to
    restart kernel CI. Confirmed run `48062428730` is in progress on builder
    commit `b107799`.
23. Inspected `logs_129930345970.zip`. The build passed the compat-wrapper fix
    and failed at `gl_cfg80211.c:3276` with `-Werror=memset-elt-size`. The
    `uint32_t arBugReport` array used `sizeof(struct _EVENT_BUG_REPORT_T)` as
    its element count, allocating four times the required bytes; downstream
    code correctly treats it as 32-bit words. Changed the declaration to
    divide the structure size by `sizeof(uint32_t)`, matching its clear, copy,
    and iteration lengths. Pushed kernel commit
    `b9bc1bbab2fb4a321305d266c74722ca0782b581` and pinned the builder to it to
    restart CI. Confirmed run `48064142936` is in progress on builder commit
    `f0db5b9`.
24. Inspected `logs_129934990614.zip`, the follow-up kernel failure. The build
    passed the WLAN array-size fix, then stopped in `statsParseUDPInfo()` at
    `stats.c:403` with `-Werror=misleading-indentation`: the DNS RX `if`
    controls only `GLUE_SET_INDEPENDENT_PKT`, while the indented
    `DBGLOG_LIMITED` call is unconditional. The compiler treats this as a fatal
    error because the legacy kernel build promotes warnings to errors. Repeated
    failures are distinct source/toolchain diagnostics revealed as compilation
    advances; each hosted runner starts clean and recompiles the tree.
25. Changed kernel CI `KCFLAGS` to `-Wno-error`: compiler warnings remain in
    the log but no longer stop the build, while hard compiler errors still do.
    This replaces the previous per-warning exceptions and lets CI reveal any
    non-warning errors without requiring a rebuild for each warning category.
    Pushed builder commit `af4d503`; confirmed kernel run `48066551152` is in
    progress.
26. The downloaded `logs_129941531770.zip` shows the broad override alone did
    not demote `array-bounds`: the warning is promoted again by the kernel's
    `mm/Makefile` directory flag. Kept broad `-Wno-error` and added the proven
    targeted `-Wno-error=array-bounds` exception. This keeps other warning
    classes non-fatal while handling the directory-level override. Pushed
    builder commit `db08206`; kernel run `48067888301` is in progress.
27. Inspected `logs_129945150286.zip` from that run. It passed the earlier
    array-bounds failure and stopped at `security/keys/keyring.c` because
    `security/Makefile` appends `-Werror` after `KCFLAGS`, re-promoting
    `maybe-uninitialized`. Updated `scripts/Makefile.lib` to append only the
    `-Wno-error*` options from `KCFLAGS` after per-directory C flags, so the
    requested warning demotion takes effect consistently. Pushed kernel commit
    `ff358b0f05d768145cbd46638b070b926361a967` and pinned the builder to it for
    another live CI run. Confirmed run `48069555383` is in progress on builder
    commit `c8e02d2`.

## Current status and next work

- The device tree is synchronized into the builder checkout at builder commit
  `02031ec`. The vendor tree
  is published on the user's fork at `lineage-18.1` (initial fork commit
  `9ac20ff`, current documentation commit `2683cbb`). Its proprietary content
  is not copied into the builder repo; the workflow fetches the vendor repo
  directly.
- No complete LineageOS 18.1 build has been run yet. No ROM ZIP is available.
- Kernel run `48067888301` failed because local `-Werror` flags came after the
  broad warning demotion. Kernel source commit
  `ff358b0f05d768145cbd46638b070b926361a967` reapplies the demotion options
  after those local flags; check the new run for hard errors and artifacts.
- Monitor kernel run `48069555383` to completion and record its artifacts or
  next hard error.
- Manually dispatch the corrected ROM workflow; the screenshot run predates
  the fix and does not exercise it.
- Obtain the exact stock scatter/super metadata; set and verify dynamic
  partition group names/sizes before generating OTA metadata.
- Verify DTB handling and boot-image contents against the stock v2 boot image.
- Validate vendor API 29 compatibility with Android 11, including VINTF,
  SELinux, init services, firmware, and blob dependencies.
- Build and test recovery/OTA installation. The expected `otapackage` ZIP is
  not automatically guaranteed to be TWRP-flashable: the recovery must support
  this device's dynamic partitions and the package metadata must match the
  actual partition layout. Test with the device-specific TWRP before treating
  the package as installable.
- Only call the ROM bootable or flashable after installing and testing it on the
  T482L, with a verified stock restore image available.
