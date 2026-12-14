_: {
  flake.modules.nixos.proxmox-vm = {
    boot.initrd.availableKernelModules = [
      "ata_piix"
      "uhci_hcd"
      "virtio_pci"
      "virtio_scsi"
      "sd_mod"
      "sr_mod"
    ];
    services.qemuGuest.enable = true;
    # Return freed blocks to the Proxmox thin pool weekly. Without this,
    # space freed inside the guest (deletions, restic prunes, compactions)
    # stays allocated on the host's NVMe until trimmed manually.
    services.fstrim.enable = true;
  };
}
