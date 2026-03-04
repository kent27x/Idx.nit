{ pkgs, ... }:

{
  channel = "stable-24.11";

  packages = [
    pkgs.qemu_full       # full QEMU package
    pkgs.cloudflared
    pkgs.git
    pkgs.wget
    pkgs.python3
    pkgs.htop
  ];

  idx.workspace.onStart = {
    qemu = ''
      set -e

      # Create qemu folder if missing
      mkdir -p $HOME/qemu

      # Download Windows 11 ISO if missing
      if [ ! -f $HOME/qemu/windows11.iso ]; then
        echo "Downloading Windows 11 ISO..."
        wget -O $HOME/qemu/windows11.iso https://github.com/kmille36/idx-windows-gui/releases/download/1.0/automic11.iso
      fi

      # Download VirtIO drivers ISO if missing
      if [ ! -f $HOME/qemu/virtio-win.iso ]; then
        echo "Downloading VirtIO drivers ISO..."
        wget -O $HOME/qemu/virtio-win.iso https://github.com/kmille36/idx-windows-gui/releases/download/1.0/virtio-win-0.1.271.iso
      fi

      # Create QCOW2 disk if missing
      if [ ! -f $HOME/qemu/windows.qcow2 ]; then
        echo "Creating virtual disk..."
        qemu-img create -f qcow2 $HOME/qemu/windows.qcow2 11G
      fi

      # Start QEMU VM with RDP port forwarding
      echo "Starting Windows 11 VM with RDP..."
      nohup qemu-system-x86_64 \
        -enable-kvm \
        -cpu host \
        -smp 4,sockets=1,cores=4,threads=1 \
        -m 11264 \
        -drive file="$HOME/qemu/windows.qcow2",format=qcow2,if=virtio \
        -cdrom "$HOME/qemu/windows11.iso" \
        -drive file="$HOME/qemu/virtio-win.iso",media=cdrom,if=ide \
        -vga virtio \
        -device virtio-balloon-pci \
        -net nic -net user,hostfwd=tcp::3389-:3389 \
        > /tmp/qemu.log 2>&1 &

      echo "VM started. Connect via RDP on port 3389 after enabling Remote Desktop in Windows."
    '';
  };
}
