# Mac-OS-Tahoe-OpenCore-for-HP-Spectre-360x-13-Intel-i7-8550U
## Credits:
I don't know myself. Whatever's name comes in the folders are given credits. Thanks!
## Download

Download both files into the same folder:

- `Tahoe-upload.7z.001`
- `Tahoe-upload.7z.002`

Do not rename or move them apart from each other. Install 7-Zip, right-click
`Tahoe-upload.7z.001`, and choose **7-Zip → Extract Here**.

This reconstructs `Tahoe for opencore.zip`, which can then be extracted normally.
## Instructions for USB Preparation
1. In the Tahoe for opencore.7z, you open it and see 2 folders, com.apple.recovery.boot and EFI, copy both onto your USB.
## Instructions for doing everything else
### Partitioning
1.Right click the Start menu
2.Select Disk Management
3. Right click the Windows Partition (C:) and select shrink volume.
4.The partition size should be a **MINIMUM of 50 GB** (51,200mb)
5 While selecting the format, choose **exFAT**
### Booting the USB, and using the recovery menu
1. Shut down the laptop.
2.After shutting down, press the power button. Right after turning it on, keep pressing f9 until a menu appears.
3. Select the USB from that list. It may take a few moments before it stats showing thousands of lines of text.
4. In recovery, select **DISK Utility**
5. Format that partition as the **APFS** format, and click erase.
6. Once it says done, click ok, then close disk utility.
7. Select install MacOS Tahoe, from the list.
8. Agree to the terms and conditions.
9. It will have a very rough estimate of the time it will take to download Macos
10. after some time, your device will restart, pick the USB and then choose the option that has the name you gave the partition while formatting it to APFS.
11. You have successfully installed MacOS Tahoe!
