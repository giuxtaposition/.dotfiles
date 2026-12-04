{...}: {
  imports = [./hardware-configuration.nix ../common.nix ../desktop.nix];

  networking.hostName = "Asuka";

  # Framework
  hardware.framework.amd-7040.preventWakeOnAC = true;

  # Hide the internal keyboard from libinput (niri). The kernel keeps the
  # device, so TTYs still work as an escape hatch.
  services.udev.extraRules = ''
    ACTION=="add|change", KERNEL=="event*", ATTRS{name}=="AT Translated Set 2 keyboard", ENV{LIBINPUT_IGNORE_DEVICE}="1"
  '';

  # Swap Ctrl and Caps Lock on the built-in keyboard only. Done in hwdb rather
  # than xkb because niri's xkb options apply to every keyboard, including the
  # external Aurora Sweep which maps those keys in firmware.
  services.udev.extraHwdb = ''
    evdev:atkbd:dmi:*
      KEYBOARD_KEY_3a=leftctrl
      KEYBOARD_KEY_1d=capslock
  '';

  # Firmware update: need to run `fwupdmgr update` from terminal
  # after reboot run `sudo fprintd-enroll -f <finger> $USER` per finger to enroll
  # fingers: {left,right}-{thumb,index,middle,ring,little}-finger (thumb has no -finger suffix)

  work.enable = true;
  docker.enable = true;
  fish.enable = true;
  amdgpu.enable = true;
  laptop.enable = true;
  steam.enable = true;

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  system.stateVersion = "25.05";
}
