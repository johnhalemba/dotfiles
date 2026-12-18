# The Windows 11 VM (vm/.local/bin/win11-create, win11): libvirt + QEMU with UEFI Secure Boot
# and a software TPM, viewed over RDP.
{ pkgs, ... }:
{
  virtualisation.libvirtd = {
    enable = true;
    qemu.swtpm.enable = true; # TPM 2.0 for Windows 11 (OVMF with Secure Boot ships by default)
  };
  programs.virt-manager.enable = true;
  environment.systemPackages = with pkgs; [
    virt-viewer
    freerdp # sdl-freerdp3 / xfreerdp3, both found by win11
  ];
}
