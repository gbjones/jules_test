# Building a Custom Xubuntu ISO with Ollama and gptme

This guide will walk you through the process of creating a customized Xubuntu ISO that boots directly into a `gptme` shell with `ollama` and the Mistral model running in the background.

## 1. Set Up the Build Environment

First, you'll need to install the necessary tools on your Ubuntu-based host system. These packages will allow you to extract, modify, and repackage the Xubuntu ISO.

Open a terminal and run the following command:

```bash
sudo apt-get update
sudo apt-get install -y squashfs-tools xorriso p7zip-full isolinux
```

## 2. Download and Extract the Xubuntu ISO

Next, you'll need to download the Xubuntu minimal ISO and extract its contents.

1.  **Download the ISO:**

    ```bash
    wget https://cdimage.ubuntu.com/xubuntu/releases/noble/release/xubuntu-24.04.3-minimal-amd64.iso
    ```

2.  **Create directories for extraction:**

    ```bash
    mkdir -p extracted/casper
    ```

3.  **Extract the ISO contents:**

    ```bash
    7z x xubuntu-24.04.3-minimal-amd64.iso -oextracted
    ```

4.  **Extract the root filesystem:**

    ```bash
    sudo unsquashfs -d edit extracted/casper/minimal.live.squashfs
    ```

## 3. Customize the System via Chroot

Now, you'll enter the extracted filesystem (in the `edit` directory) to customize it.

1.  **Prepare and enter the chroot environment:**

    ```bash
    sudo cp /etc/resolv.conf edit/etc/
    sudo mount --bind /dev/ edit/dev
    sudo mount --bind /run/ edit/run
    sudo mount -t proc none edit/proc
    sudo mount -t sysfs none edit/sys
    sudo chroot edit
    ```

2.  **Inside the chroot: Install dependencies:**

    ```bash
    export HOME=/root
    export LC_ALL=C
    apt-get update
    apt-get install -y python3-pip git
    ```

3.  **Inside the chroot: Install Ollama:**

    ```bash
    curl -fsSL https://ollama.com/install.sh | sh
    systemctl enable ollama
    ```

4.  **Inside the chroot: Install gptme:**

    ```bash
    pip3 install gptme
    ```

5.  **Inside the chroot: Create a new user and set gptme as the shell:**

    ```bash
    useradd -m -s /usr/local/bin/gptme gptme-user
    ```

6.  **Inside the chroot: Create a one-time startup script for the user:**

    This script will run on the first login and pull the Mistral model.

    ```bash
    cat <<'EOF' > /home/gptme-user/.bash_profile
    #!/bin/bash
    if [ ! -f ~/.ollama_pulled ]; then
        echo "Pulling the Mistral model for the first time. This may take a while..."
        ollama pull mistral
        touch ~/.ollama_pulled
    fi
    EOF
    ```

7.  **Inside the chroot: Configure automatic login:**

    Create a systemd override for the `getty@tty1.service` to enable automatic login.

    ```bash
    mkdir -p /etc/systemd/system/getty@tty1.service.d
    cat <<'EOF' > /etc/systemd/system/getty@tty1.service.d/override.conf
    [Service]
    ExecStart=
    ExecStart=-/sbin/agetty --autologin gptme-user --noclear %I $TERM
    EOF
    ```

8.  **Inside the chroot: Disable the graphical login manager:**

    ```bash
    systemctl disable lightdm
    ```

## 4. Clean Up and Repackage the ISO

Finally, you'll exit the chroot, clean up, and repackage the customized filesystem into a new ISO.

1.  **Exit the chroot and unmount:**

    ```bash
    exit
    sudo umount edit/dev
    sudo umount edit/run
    sudo umount edit/proc
    sudo umount edit/sys
    ```

2.  **Regenerate the SquashFS:**

    ```bash
    sudo mksquashfs edit extracted/casper/minimal.live.squashfs -comp xz -b 1M
    ```

3.  **Create the new ISO image:**

    ```bash
    sudo xorriso -as mkisofs -iso-level 3 -o gptme-xubuntu.iso \
      -isohybrid-mbr /usr/lib/ISOLINUX/isohdpfx.bin \
      -c isolinux/boot.cat -b isolinux/isolinux.bin \
      -no-emul-boot -boot-load-size 4 -boot-info-table \
      -eltorito-alt-boot \
      -e boot/grub/efi.img -no-emul-boot -isohybrid-gpt-basdat \
      extracted
    ```
