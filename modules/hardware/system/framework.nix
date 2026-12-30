{ config, lib, ... }:

{
  config = lib.mkIf (config.systemSettings.profile == "framework") {
    # MT7922 (mt7921e) throughput collapses to ~1/5 of the link rate with
    # Wi-Fi power save on, and TX drops to 20 MHz while RX stays at 80 MHz.
    networking.networkmanager.wifi.powersave = false;

    # Crash investigation: random freezes followed by a reset logged as
    # "data fabric sync flood" (x86/amd reset reason 0x08000800).
    # PSR (Panel Self Refresh) is a common culprit on 7040/DCN 3.1.4.
    services.fwupd.enable = true;
    hardware.rasdaemon.enable = true;

    boot = {
      kernelModules = [ "kvm-amd" ];
      # sg_display=0: scan out from the VRAM carve-out instead of system RAM;
      # added after a grey half-screen flicker persisted with PSR disabled.
      kernelParams = [ "amdgpu.dcdebugmask=0x10" "amdgpu.sg_display=0" ];
      loader.systemd-boot.memtest86.enable = true;
      initrd = {
        availableKernelModules =
          [ "nvme" "xhci_pci" "thunderbolt" "usb_storage" "usbhid" "sd_mod" ];
      };
    };

    hardware = {
      cpu.amd.updateMicrocode =
        lib.mkDefault config.hardware.enableRedistributableFirmware;
    };

    services.udev.extraRules = ''
      # Ethernet expansion card support
      ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="0bda", ATTR{idProduct}=="8156", ATTR{power/autosuspend}="20"
    '';

  };
}
