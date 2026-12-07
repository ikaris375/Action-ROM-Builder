# Custom ROM Builder
Build Custom ROMs for your device using GitHub Actions!

-----

## How to use
```
For example, your username is: JohnSmith
```
#### 1. Click 'Fork' in the upper right corner of this repository
![image](https://user-images.githubusercontent.com/37921907/177914706-c92476c5-7e14-4fb3-be94-0c8a11dae874.png)
#### 2. After waiting for the automatic redirection, you will see your own username
![image](https://user-images.githubusercontent.com/37921907/177915106-5bde6fc9-303c-479e-b290-22b48efd1e4e.png)
-----

## Building the Custom ROM
#### 9. Click 'Actions-Build ArrowOS'
![image](https://user-images.githubusercontent.com/37921907/177915304-8731ed80-1d49-48c9-9848-70d0ac8f2720.png)
#### 10. Click 'Run workflow' and fill in according to the above 'parameter description'
![image](https://user-images.githubusercontent.com/37921907/177915346-71c29149-78fb-4a00-996f-5d84ffc9eb8c.png)
#### 11. After filling in, click 'Run workflow' to start running

-----

## Compilation results
Can be downloaded at [Release](../../releases)

File not being uploaded to Release? Please check the step 'Check the output directory before uploading' and check the file name

## Acer One 8 T4-82L (T482L) bring-up

This fork now includes a T482L LineageOS 18.1 device-tree draft under
`device/acer/t482l` and a local manifest for the Linux 4.9.190 kernel.

- Run **Build Acer T482L Linux 4.9 kernel** first. It builds `Image.gz` and a
  boot image and uploads both as a workflow artifact.
- **Build LineageOS 18.1 for Acer T482L** attempts the ROM build on
  `ubuntu-latest`. It syncs the 18.1 source, adds the device tree and kernel,
  then builds `lineage_t482l-userdebug`.
- The ROM workflow fetches the T482L vendor tree from
  `ikaris375/acer-t482l-vendor`. That vendor baseline is from Android 10 and its
  `lineage-18.1` branch still needs Android 11 build, VINTF and SELinux
  validation. The ROM workflow may also run out of disk on GitHub's standard
  hosted runner.

The bring-up log is maintained in [`build.md`](build.md). The proprietary
vendor tree lives in its own repository and is fetched by the workflow. An OTA
ZIP is not assumed to be TWRP-flashable until dynamic-partition metadata and
recovery compatibility have been checked on the device.
