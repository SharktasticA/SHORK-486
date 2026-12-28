# SHORK 486, 586, DISC & DISKETTE

**SHORK 486** is a free and open-source operating system for 486 and 586/Pentium (P5) era vintage personal computers! It is a 32-bit Linux distribution aiming to be lean yet functional, giving such retro hardware the best chance possible to run modern, updated software. A "default" SHORK 486 system aims to work with at least 16MiB of system memory and take up no more than ~150MiB on your disk. Despite those constraints, this experience includes [Linux kernel 7.4](KERNEL.md), a BusyBox userspace with many typical Linux commands, custom SHORK Utilities such as SHORKDIR (TUI file browser) and SHORKFETCH (*fetch utility), a terminal multiplexer, a C compiler, Lua intepreter, Python 3.4-syntax interpreter and dialog for shell TUI widgets, a text web browser, FTP, NTP, SCP/SSH, Telnet and TFTP clients and servers, Git source control client, ed, Mg, nano and vi editors, a spreadsheet editor, over 20 terminal games (minesweeper-clone, nbsdgames, NetHack and tetris-clone), FAT12/16/32, exFAT, ext2/3/4 and NTFS filesystem support and tools, PATA and SCSI CD-ROM and DVD-ROM support, SCSI tape drive support, ISA, PCI and PCMCIA Ethernet, support for most major national keyboard layouts, and a cute ASCII shark welcome screen!

A build configurator is available to alter the SHORK 486 Operating System to your liking. For example, you can select the "mini" variant that requires just 8MiB RAM and ~8MiB disk space, whilst still including most typical commands as before, some custom SHORK Utilities, and the ed and vi editors. You can also configure SHORK 486 for symmetric multiprocessing support, multi-user support and serial console use, and pick and choose specific software and other features to include. Versions of SHORK 486 that can be optimised specifically for 5x86/K5/Pentium (**SHORK 586**), burned to a CD (**SHORK DISC**) or small enough to fit on a 1.44MB floppy diskette (**SHORK DISKETTE**) are also available. **Suggestions, feedback, and observations/opinions on performance wanted!**

<p align="center"><img alt="A photo of SHORK 486 running on an IBM ThinkPad 365ED" src="photos/20260721_365ed_shorkfetch_1.jpg" width="100%"></p>

The SHORK project includes patching the Linux kernel to keep supporting 486/586 era hardware into the future so that SHORK 486 will not be left with an old kernel. Where possible, SHORK 486 tries not to be opinionated about what is included and how it is set up. Current software and feature selection and configuration are based on their suitability to run on the target hardware. In fact, SHORK 486's development is currently in a "discovery" phase, figuring out what exactly can run within these restraints and informing the software list to take forward and support. Suggestions for what to include are always welcome, though! After this, an "optimisation" phase will come to try patching the Linux kernel, BusyBox and bundled software to run as well as possible on said hardware. Don't expect miracles, but SHORK may already surprise you!

<table>
    <tr>
        <td>
            <a href="GALLERY.md">Photos & screenshots</a>
        </td>
        <td>
            <a href="HARDWARE.md">Hardware supported by SHORK</a>
        </td>
        <td>
            <a href="DRIVERS.md">Drivers provided by SHORK</a>
        </td>
        <td>
            <a href="RUNNING.md">Running SHORK</a>
        </td>
    </tr>
    <tr>
        <td>
            <a href="KERNEL.md">Linux kernel patching</a>
        </td>
        <td>
            <a href="CONTRIBUTING.md">Contributing</a>
        </td>
        <td>
            <a href="TODO.md">Planned & under consideration</a>
        </td>
    </tr>
</table>



## Introduction

### Origin & inspirations

I have long wanted my own viable, modern yet lightweight operating system for my early-'90s IBM ThinkPads to allow me to use them with their excellent keyboards as SSH terminals and as writing pads with modern file transfer and source control features. In December 2025, [Action Retro](https://www.youtube.com/@ActionRetro) posted a [video on FLOPPINUX](https://www.youtube.com/watch?v=SiHZbnFrHOY), something that turned out to be a very accessible means for me to learn how to make a working Linux system. SHORK 486 began as an automated build script based on [FLOPPINUX](https://github.com/w84death/floppinux)'s build instructions, but adapted for producing fixed disk images instead of diskette images. After that, more Linux kernel and BusyBox features were enabled, and other software was compiled to help fulfil my dream. Other inspirations from similar efforts include [Gray386linux](https://github.com/marmolak/gray386linux) and [Ocawesome101's blog post](https://ocawesome101.github.io/486-linux.html) on running Linux on a 486SX.

### Architecture

The SHORK 486 Operating System is not GNU/Linux as you may be accustomed to. Its init system and primary userland are provided by BusyBox, a single-binary application well known for embedded usage. As needed, some other utilities (such as those from util-linux) are permitted to plug any 'holes' in BusyBox's suite or provide more capabilities when system resources allow. The system is compiled with musl instead of glibc, allowing smaller binaries that also use fewer resources. Software is also statically compiled to eliminate dependency woes and increase predictability. Architecturally, the closest well-known Linux distribution to SHORK 486 is perhaps Alpine Linux.

### Goals

Besides being something fun to try on old PCs, the SHORK project was founded on the belief that old PCs can still be useful to the right people, retrocomputing and gaming usage aside. SHORK 486 can be useful for lightweight desktop usage, SSH terminal usage, distraction-free typewriting ("writerdecks"), embedded applications, demonstrative use in academia/education, and as a technical demonstration of what old PCs and modern software targeted at them can actually still do! If SHORK can save just one more PC from the landfills, it has done its job.

### What's special

The SHORK 486 Operating System is a modern and maintained Linux distribution that can run on a processor architecture from 1989. Depending on configuration, it only requires between 7 and 24MiB system memory whilst still packing a lot of functionality for its size. For various reasons, making such a distribution is increasingly difficult in the 2020s. System requirements keep rising, and even the otherwise excellent Core/Micro Core/Tiny Core family requires at least 26-46MB RAM, putting them out of range for many early 486 systems. As of Linux kernel 7.1 and beyond, support for 486 processors and various ISA and PCMCIA networking hardware has been dropped, and 32-bit x86 support in general is currently being dropped by most mainstream distributions. Given the situation, SHORK 486 will try to fill this niche of a ready-to-go Linux distribution for such PCs by sticking with a minimal-where-possible philosophy, offering customisability and restoring dropped vintage hardware support on newer Linux kernels.

### Versions

The SHORK 486 Operating System is available in four versions: SHORK 486, SHORK 586, SHORK DISC and SHORK DISKETTE. **SHORK 486** and **SHORK 586** are for hard and solid-state disks. At present, the difference between them is just optimisation for their respective x86 revision, and which one you get depends on the target architecture you build SHORK for. They otherwise comprise the same feature set and available programs.

**SHORK DISC** is for CD and DVD discs, envisioned as a completely immutable system or diagnostic aid, and will eventually be used as SHORK 486's installation media. **SHORK DISKETTE** is for floppy diskettes and is envisioned as a handy emergency Linux environment, diagnostic aid and CD-ROM boot disk.

### Editions

In the temporary lieu of a package manager, SHORK 486 and SHORK 586 can be made as one of several build types to better match your system configuration and what you want to do with said system. If none of these suit your needs exactly, you can make a custom build instead.

* **Default:** SHORK 486/586 in its recommended configuration that tries to balance features and software variety with system requirements. It's what was described at the start of this README.

* **Max:** SHORK 486/586 with every possible option enabled, including support for more modern hardware such as more than 875MiB RAM, SATA storage devices and USB peripherals. It is not intended or recommended for 486/586 systems per se, more a shortcut to those who like SHORK's design but want to use it on late '90s to early '10s systems as well, in lieu of future SHORK 686.

* **Plus:** Like default but _with_ all the optional bundled software included. It includes a lot more development-focused software, additional editors (most notably Vim), IBM terminal emulation software, and (for 586) an MP3 player. It _can_ be used with the same minimum 16MiB system memory as default, but it will lean into slower swap memory a lot more if you don't have more physical memory (ideally at least 24MiB).

* **Writer:** SHORK 486/586 with all text editors enabled, no full networking support, and fewer distractions. It sacrifices the generalist system configuration of default to get all the editors bundled in a similar footprint as said default. This may be interesting for a writing-oriented system such as a writerdeck. It _can_ be used with the same minimum 16MiB system memory as default, but in particular whilst using Vim, it can lean into slower swap memory a lot more if you don't have more physical memory (ideally at least 24MiB).

* **Terminal:** SHORK 486/586 with just remote session, file transfer and supporting utilities included. If you simply want to throw SHORK 486/586 on an internet-connected device to turn it into a modern SSH or TN5250 terminal, this suits it nicely. A robust BusyBox configuration is still included, as are cURL, an FTP client, an NTP daemon and interface, an SCP client and tmux, since they may be useful for this application too.

* **Offline:** Like default but _without_ full networking support and software that would require it. If you don't need the internet but still want a generalist system, you can save some system memory (~4MiB) and disk space (~35MiB) with this.

* **Mini:** SHORK 486/586 in a small but reasonable configuration. All bundled software, additional features and SHORK Entertainment are excluded, and multi-user, networking and non-US keyboard layout support are disabled. That said, a robust BusyBox configuration is still provided, so you lose comparatively few general and system utilities. You still have the ed and vi editors, a complement of archive and compression utilities, and basic partitioning tools for managing ext2 and FAT32 partitions you may encounter with old systems. It's a very lightweight Linux system, but one may still find it usable.

* **Micro (EXPERIMENTAL):** SHORK 486/586 in its smallest configuration. It's designed to provide a basic Linux system in just 4MiB, but not much else. All the cutbacks of Mini apply, but the BusyBox configuration is now also reduced, especially regarding file archiving, file compression and disk management/partitioning, and no SHORK Utilities are included.

### Licences

SHORK 486 is a free and open-source operating system. Its core is made up of [GPLv3](COPYING) (SHORK, SHORK Utilities, most of SHORK Entertainment), [GPLv2](https://docs.kernel.org/process/license-rules.html) (Linux kernel, BusyBox, SYSLINUX), [BSD 3-Clause](https://gitlab.alpinelinux.org/alpine/aports/-/blob/master/main/bsd-compat-headers/queue.h) (bsd-compat-headers), and [MIT](https://github.com/SharktasticA/shorkmines?tab=MIT-1-ov-file) (musl, SHORKMINES) components. SHORK 486 can also contain bundled software licensed under various permissive, copyleft, and even public-domain-equivalent licences. You can look at the bundled software list later in this README, or at the "Licences" portal in `shorkhelp` when running SHORK 486, to see individual licences. The subdirectories in `shork-486/patches` are also licensed separately since they are derived from the source code of the programs being patched, and a copy of their licence is stored in the relevant subdirectories.

### The author

Hi, I'm Kali (he/him) from Cymru (Wales)! I work in research/computer science and software engineering. I author [Admiral Shark's Keyboards (ASK)](https://sharktastica.co.uk), a project to document IBM, Lexmark, Unicomp, Lenovo and TGCS keyboards and related devices. ASK and my overall interest in vintage IBM hardware set the stage for SHORK, as it led me to acquire several 486- and 586-era ThinkPads with keyboards I really appreciate and want to incorporate into my daily workflow as much as possible. My favourite animals are [chondrichthyans](https://sharksrays.org/), hence the shark theme.



## SHORK 486 & 586

SHORK 486 proper and SHORK 586 are the main versions of the SHORK 486 Operating System that are designed to be installed to a fixed disk (hard drive, solid-state drive, etc.) It is the most robust, versatile and customisable version being developed with the goal of being 'daily-drivable' in mind. It can be built as a single-user (root) or multi-user system.

### Hardware requirements

* Processor:
    * As standard: Intel 486SX or compatible (no FPU required)
    * Can also configure for 486DX, 586, 586 TSC or 586 MMX for optimisation
* Memory:
    * **Default: 16MiB RAM (8MiB swap recommended)**
    * Max: 32MiB RAM (recommended), 24MiB RAM + 8MiB swap (acceptable)
    * Plus: 24MiB RAM + 8MiB swap (recommended), 16MiB RAM + 16MiB swap (acceptable)
    * Writer: 24MiB RAM + 8MiB swap (recommended), 16MiB RAM + 16MiB swap (acceptable)
    * Terminal: 16MiB RAM (8MiB swap recommended)
    * Offline: 12MiB RAM (8MiB swap recommended)
    * Mini: 8MiB RAM
    * Micro: 7MiB RAM
    * _**Note:** Add ~2MiB to RAM requirement to all except Max if symmetric multiprocessing support is enabled with no swap memory_
* PATA or SCSI disk: 
    * **Default: 150MiB**
    * Max: 690MiB
    * Plus: 670MiB
    * Writer: 90MiB
    * Terminal: 70MiB
    * Offline: 110MiB
    * Mini: 8MiB
    * Micro: 4MiB
* Graphics: IBM EGA, VGA or compatible
* Monitor: 640x350 (EGA), 640x480 (VGA) or higher
* Keyboard: AT or PS/2
* Mouse: serial or PS/2

### BusyBox

#### Base

    ar, arch, ascii, ash, awk, base32, base64, basename, bc, beep, blkid,
    bunzip2, bzcat, bzip2, cal, cat, chattr, chmod, chvt, cksum, clear,
    comm, cp, cpio, crc32, crontab, cut, date, dc, dd, df, diff, dirname,
    dmesg, dos2unix, du, echo, ed, egrep, eject, env, expand, expr, factor,
    fallocate, false, fatattr, fdflush, fdformat, fdisk, fgrep, find, fold,
    free, fsck, fuser, getfattr, getopt, grep, gunzip, gzip, halt, head,
    hexdump, hexedit, hostid, hostname, hwclock, init, install, iostat,
    kill, killall, less, link, ln, loadkmap, ls, lsattr, lsblk, lsof, lspci,
    lsscsi, lzcat, lzma, lzop, lzopcat, man, md5sum, mdev, mkdir,
    mkdosfs/mkfs.vfat, mke2fs/mkfs.ext2, mkfifo, mknod, mkswap, mktemp,
    more, mount, mountpoint, mv, nice, nl, nohup, nproc, od, partprobe,
    paste, patch, pgrep, pidof, pkill, pmap, poweroff, printenv, printf, ps,
    pstree, pwd, pwdx, readlink, realpath, reboot, rev, rm, rmdir, sed, seq,
    setfattr, setfont, sha1sum, sha256sum, sha384sum, sha3sum, sha512sum,
    showkey, shred, shuf, sleep, sort, split, stat, strings, stty, sum,
    swapoff, swapon, sync, tac, tail, tar, taskset, tee, test, time,
    timeout, top, touch, tr, tree, true, truncate, tsort, tty, tune2fs,
    umount, uname, uncompress, unexpand, uniq, unix2dos, unlink, unlzma,
    unlzop, unxz, unzip, uptime, usleep, uudecode, uuencode, uuidgen, vi,
    vmstat, volname, watch, wc, which, whoami, xargs, xxd, xz, xzcat, yes,
    zcat

#### Framebuffer support enabled

    fbset, fbsplash

#### Multi-user support enabled

    addgroup, adduser, chgrp, chown, chpasswd, chroot, cryptpw, delgroup,
    deluser, getty, id, login, logname, mkpasswd, passwd, su, sulogin,
    users, w and who

#### Networking support enabled

    dnsdomainname, ftpd, ftpget, ftpput, ifconfig, inetd, ip, ipcalc, nc,
    netcat, netstat, nslookup, ping, pscan, route, telnet, telnetd, tftp,
    tftpd, traceroute, udhcpc, wget and whois

### Bundled software

* **P:** plus/max - **D:** default - **W:** writer - **T:** terminal - **O:** offline
* **✓** indicates the software is included for the given edition

|     Name     | Version | Purpose | Licences |P|D|W|T|O|
|--------------|---------|---------|----------|-|-|-|-|-|
| [BIND 9 DNS utilities](https://www.isc.org/bind/)<br>`arpaname`, `delv`, `dig`, `host`, `mdig`, `nslookup`\*, `nsupdate` | 9.20.29 | DNS query & update tools | MPL 2.0 |✓|||||
| [btrfs-progs](https://www.kernel.org/pub/linux/kernel/people/kdave/btrfs-progs/)<br>e.g. `btrfs`, `btrfs-convert`, `btrfs-image`, `btrfstune`, `fsck.btrfs`, `mkfs.btrfs` | 7.3 | Btrfs filesystem utilities | GNU GPLv2 |✓|||||
| [chrony](https://chrony-project.org/)<br>`chronyc`, `chronyd` | 4.9 | NTP daemon & interface | GNU GPLv2 |✓|**✓**||✓||
| [Cscope](https://cscope.sourceforge.net/)<br>`cscope` | 15.9 | C/C++ code browser | BSD 3-Clause |✓|||||
| [CTris](https://github.com/MitchelPaulin/CTris)<br>`ctris` | `4cf68a9` | Tetris clone | MIT |✓|**✓**|||✓|
| [cURL](https://curl.se/)<br>`curl` | 8.23.0 | HTTP client & transfer utility | MIT |✓|**✓**||✓||
| [dialog](https://invisible-mirror.net/dialog/dialog.html)¶<br>`dialog` | 1.3-20260721 | Shell script TUI widgets | GNU LGPLv2.1 |✓|**✓**|||✓|
| [dmidecode](https://www.nongnu.org/dmidecode/)<br>`biosdecode`, `dmidecode`, `ownership`, `vpddecode` | 3.7 | DMI/SMBIOS table decoder | GNU GPLv2 |✓|**✓**|✓|✓|✓|
| [dosemu2](https://github.com/dosemu2/dosemu2)†<br>`dosemu` | 2.0pre9-2 | DOS emulation | GNU GPLv2 |✓|||||
| [dosfstools](https://github.com/dosfstools/dosfstools)<br>e.g. `dosfsck`, `mkdosfs`\* | 4.2 | FAT family filesystem utilities | GNU GPLv3 |✓|**✓**|||✓|
| [Dropbear](https://github.com/mkj/dropbear)<br>`scp`, `ssh`, `sshd`‖ | 2026.94 | SCP and SSH clients, SSH daemon‖ | MIT +<br>BSD 2-Clause |✓|**✓**||✓||
| [e2fsprogs](https://e2fsprogs.sourceforge.net/)<br>e.g. `blkid`\*, `chattr`\*, `fsck`\*, `lsattr`\*, `mke2fs`\*, `resize2fs`, `tune2fs`\*, `uuidgen`\* | 1.47.4 | ext2/3/4 filesystem utilities | GNU GPLv2 + LGPLv2 |✓|**✓**|||✓|
| [exfatprogs](https://github.com/exfatprogs/exfatprogs)<br>e.g. `chdosattr`, `exfatlabel`, `fsck.exfat`, `lsdosattr`, `mkfs.exfat`, `tune.exfat` | 1.4.5 | exFAT filesystem utilities | GNU GPLv2 |✓|**✓**|||✓|
| [fdutils](https://fdutils.linux.lu/)<br>e.g. `fdmount`, `floppycontrol`, `setfdprm`, `superformat`, `xdfcopy`, `xdfformat` | 5.6 | Floppy drive utilities | GNU GPLv2 |✓|**✓**|||✓|
| [file](https://github.com/file/file)<br>`file` | 5_48 | File identification | BSD 2-Clause |✓|**✓**|||✓|
| [Git](https://github.com/git/git)<br>`git` | 2.56.0 | Source control client | GNU GPLv2 |✓|**✓**|||||
| [GNU Autoconf](https://www.gnu.org/software/autoconf/)†<br>`autoconf`, `autoreconf` | 2.73 | configure script generator | GNU GPLv2 |✓|||||
| [GNU Automake](https://www.gnu.org/software/automake/)†<br>`aclocal`, `automake` | 1.19 | Makefile.in generator | GNU GPLv2 |✓|||||
| [GNU Binutils](https://musl.cc/)†‡<br>e.g. `ar`\*, `as`, `gprof`, `ld`, `nm`, `objdump`, `ranlib`,`readelf`, `strings`\*, `strip` | 2.37 | Binary tools to compliment GCC | GNU GPLv3 |✓|||||
| [GNU Compiler Collection](https://musl.cc/)†‡§<br>`gcc`, `g++`, `gfortran` | 11.2.1 | C, C++ and Fortran compilers | GNU GPLv3 +<br>GCC RLE |✓|||||
| [GNU Indent](https://www.gnu.org/software/indent/)<br>`indent` | 2.2.13 | C code formatter | GNU GPLv3 |✓|||||
| [GNU Libtool](https://www.gnu.org/software/libtool/)†<br>`libtool`, `libtoolize` | 2.6.2 | Portable shared library build helper | GNU GPLv2 |✓|||||
| [GNU m4](https://www.gnu.org/software/m4/)<br>`m4` | 1.4.21 | General-purpose macro processor | GNU GPLv3 |✓|||||
| [GNU Make](https://www.gnu.org/software/make/)<br>`make` | 4.4.1 | Build automation tool | GNU GPLv3 |✓|||||
| [GNU Midnight Commander](https://midnight-commander.org/)¶<br>`mc`, `mcdiff`, `mcedit`, `mcview` | 4.8.33 | Norton Commander-style file manager | GNU GPLv3 |✓|||||
| [GNU Mtools](https://www.gnu.org/software/mtools/)<br>e.g. `mcopy`, `mdir`, `mformat`, `mlabel`, `mpartition`, `mtype` | 4.0.50 | MS-DOS/FAT disk access without mounting | GNU GPLv3 |✓|**✓**|✓|✓|✓|
| [GNU nano](https://www.nano-editor.org/)¶<br>`nano` | 9.2 | Pico-style text editor | GNU GPLv3 |✓|**✓**|✓||✓|
| [GnuPG & pinentry](https://gnupg.org/)<br>e.g. `gpg`, `gpg-agent`, `gpgconf`, `kbxutil`, `pinentry`, `watchgnupg` | 2.5.24 & 1.3.3 | OpenPGP-compliant encryption & signing | GNU GPLv3 |✓|||||
| [gpm](https://www.nico.schottelius.org/software/gpm/)<br>`gpm` | 1.20.7 | Virtual console mouse | GNU GPLv2 |✓|**✓**|✓|✓|✓|
| [GPT fdisk](https://sourceforge.net/projects/gptfdisk/)<br>`cgdisk`, `fixparts`, `gdisk`, `sgdisk` | 1.0.10 | GPT disk partitioning tools | GNU GPLv2 |✓|||||
| [hdparm](https://sourceforge.net/projects/hdparm/)<br>`hdparm` | 9.65 | ATA drive parameter get/set | BSD-style |✓|**✓**|✓|✓|✓|
| [htop](https://github.com/htop-dev/htop)¶<br>`htop` | 3.5.3 | Interactive process viewer | GNU GPLv2 |✓|**✓**|✓||✓|
| [isapnptools](https://github.com/retroprom/isapnptools)<br>`isapnp`, `pnpdump` | 1.27 | ISA PnP utilities | GNU GPLv2 |✓|**✓**|✓|✓|✓|
| [Joe's Own Editor](https://github.com/joe-editor/joe)<br>`joe` | 4.8 | WordStar & Emacs-blend text editor | GNU GPLv2 |✓||✓|||
| [jq](https://jqlang.org/)<br>`jq` | 1.8.2 | Command-line JSON processor | MIT +<br>CC BY 3.0 +<br>ICU |✓|||||
| [lsb-release-minimal](https://github.com/deepin-community/lsb-release-minimal)<br>`lsb_release` | 12.0-2 | Linux Standard Base/distribution info reporter | ISC |✓|**✓**|✓|✓|✓|
| [lshw](https://github.com/lyonel/lshw)<br>`lshw` | B.02.20 | Hardware configuration reporter | GNU GPLv2 |✓|||||
| [Lua](https://www.lua.org/)<br>`lua` | 5.5.1 | Embedded scripting & extensions language | MIT |✓|**✓**|||✓|
| [Lynx](https://github.com/ThomasDickey/lynx-snapshots)¶<br>`lynx` | 2-9-3g | Terminal web browser | GNU GPLv2 |✓|**✓**|||||
| [memtester](https://pyropus.ca./software/memtester/)<br>`memtester` | 4.7.1 | Userspace memory subsystem fault tester | GNU GPLv2 |✓|**✓**|✓|✓|✓|
| [Mg](https://github.com/troglobit/mg)<br>`mg` | 4.8 | Emacs-style text editor | Unlicense |✓|**✓**|✓||✓|
| [MicroPython](https://github.com/micropython/micropython)<br>`micropython` | 1.29.0 | Python 3.4-syntax intepreter | MIT |✓|**✓**|||✓|
| [mpg321](https://mpg321.sourceforge.net/)†<br>`mpg321` | 0.3.2-1 | MP3 player | GNU GPLv2 |✓|||||
| [mt-st](https://github.com/iustin/mt-st)<br>`mt`, `stinit` | 1.8 | Tape drive tools | GNU GPLv2 |✓|**✓**|||✓|
| [NASM](https://www.nasm.us/)<br>`nasm`, `ndisasm` | 3.02 | Portable x86 assembler & disassembler | BSD 2-Clause |✓|||||
| [Ncdu](https://dev.yorhel.nl/ncdu)<br>`ncdu` | 1.22 | Disk usage analyser | MIT |✓|**✓**|✓||✓|
| [NetHack](https://github.com/NetHack/NetHack)¶<br>`nethack` | 5.0.0 | Dungeon exploration game | NetHack GPL |✓|**✓**|||✓|
| [NetHogs](https://github.com/raboof/nethogs)<br>`nethogs` | 0.9.0 | Per-process network bandwidth monitor | GNU GPLv2 |✓|**✓**||||
| [New BSD Games](https://github.com/abakh/nbsdgames)¶<br>`nbsdgames` | 6.0.3 | Terminal games pack (22) | Public domain |✓|**✓**|||✓|
| [ntfsprogs-plus](https://github.com/ntfsprogs-plus/ntfsprogs-plus)<br>e.g. `mkntfs`, `ntfsck`, `ntfsclone`, `ntfslabel`, `ntfsresize` | 1.0.0 | NTFS filesystem utilities | GNU GPLv2 |✓|**✓**|||✓|
| [PatchELF](https://github.com/nixos/patchelf)<br>`patchelf` | 0.19.3 | ELF binary patching | GNU GPLv3 |✓|||||
| [pciutils](https://github.com/pciutils/pciutils)<br>`lspci`\*, `setpci` | 3.15.0 | PCI utilities | GNU GPLv2 |✓|**✓**|✓|✓|✓|
| [pcmciautils](https://www.kernel.org/pub/linux/utils/kernel/pcmcia)<br>`lspcmcia`, `pccardctl` | 018 | PCMCIA utilities | GNU GPLv2 |✓|**✓**||✓||
| [Perl](https://www.perl.org/)<br>`perl` | 5.44.0 | General-purpose scripting language | GNU GPLv1 |✓|||||
| [sc-im](https://github.com/andmarti1424/sc-im)¶<br>`sc-im` | 0.8.5 | Terminal spreadsheet editor | BSD 4-Clause |✓|**✓**|✓||✓|
| [sdparm](https://sg.danny.cz/sg/sdparm.html/)<br>`sas_disk_blink`, `scsi_ch_swp`, `sdparm` | 1.12 | SCSI drive parameter get/set | BSD 3-Clause |✓|**✓**|✓|✓|✓|
| [setserial](https://setserial.sourceforge.net/)<br>`setserial` | 2.17 | Serial port configuration get/set | GNU GPLv2 |✓|**✓**|✓|✓|✓|
| [smartmontools](https://www.smartmontools.org/)<br>`smartctl`, `smartd` | 7.5 | SMART drive health monitoring | GNU GPLv2 |✓|**✓**|||✓|
| [strace](https://github.com/strace/strace)<br>`strace` | 7.2 | System calls & signals tracer | GNU LGPLv2.1 |✓|**✓**|||✓|
| [sysfstools](https://linux-diag.sourceforge.net/Sysfsutils.html)<br>`systool` | 2.1.1 | sysfs device & driver query tool | GNU GPLv2 |✓|**✓**|✓|✓|✓|
| [sudo](https://www.sudo.ws/)‖<br>`sudo`, `sudoedit`, `visudo` | 1.9.17p2 | Run command as root/substitute user | ISC +<br>BSD 2-Clause +<br>BSD 3-Clause +<br>zlib |✓|**✓**|✓|✓|✓|
| [tcpdump](https://www.tcpdump.org)<br>`tcpdump` | 4.99.7 | Packet analyzer | BSD 3-Clause |✓|||||
| [Tilde](https://os.ghalkes.nl/tilde/)¶<br>`tilde` | 1.1.3 | GUI-like text editor | GNU GPLv3 |✓||✓|||
| [Tiny C Compiler](https://bellard.org/tcc/)§<br>`tcc` | `e5eedc0` | C compiler | GNU LGPLv2.1 |✓|**✓**|||✓|
| [tmux](https://github.com/tmux/tmux)<br>`tmux` | 3.8 | Terminal multiplexer | ISC |✓|**✓**|✓|✓|✓|
| [tn5250](https://github.com/tn5250/tn5250)†<br>`tn5250` | 0.18.0 | TCP/IP 5250 terminal emulator | GNU LGPLv2.1 |✓|||✓||
| [tnftp](https://ftp.netbsd.org/pub/NetBSD/misc/tnftp/)<br>`ftp` | 20260211 | FTP client | BSD 2-Clause |✓|**✓**||✓||
| [Universal Ctags](https://ctags.io/)<br>`ctags`, `readtags` | 6.2.1 | Source code object indexing | GNU GPLv2 |✓|||||
| [util-linux](https://github.com/util-linux/util-linux)<br>`cfdisk`, `fdisk`\*, `findmnt`, `lscpu`, `partx`, `sfdisk`, `whereis` | 2.42.4 | Extra Linux utilities | GNU GPLv2 |✓|**✓**|||✓|
| [Vim](https://www.vim.org/)†¶<br>`ex`, `view`, `rvim`, `rview`, `vim`, `vimdiff`, `vimtutor`, `xxd`\* | 9.2.1071 | Vi IMproved text editor | Vim |✓||✓|||
| [xfsprogs](https://www.kernel.org/pub/linux/utils/fs/xfs/xfsprogs/)<br>e.g. `fsck.xfs`, `mkfs.xfs`, `xfs_admin`, `xfs_info`, `xfs_quota`, `xfs_repair` | 7.3.0 | XFS filesystem utilities | GNU GPLv2 |✓|||||
| [x3270](https://github.com/pmattes/x3270)†¶<br>`c3270` | 4.5ga6 | 3270 terminal emulator | BSD 3-Clause |✓|||||

* _\* Replaces a BusyBox version of the same utility_
* _† Inclusion is experimental or is pending needed optimisation_
* _‡ GCC and GNU Binutils are separate projects but are bundled together as one complete toolchain, separate in the table for easy reading_
* _§ Includes musl for their libc_
* _‖ Only included with multi-user configurations_
* _¶ Supports mouse input with gpm_

#### Libraries, prerequisites & extras

| Name | Version | For | Licences |
|------|---------|-----|----------|
| [Brotli](https://github.com/google/brotli) | 1.2.1 | GnuTLS | MIT |
| [console-data](https://packages.debian.org/trixie/console-data) & [KBD](https://git.kernel.org/pub/scm/linux/kernel/git/legion/kbd.git) | 1.12-9 & 2.10.0  | Keymaps pack | GNU GPLv2 |
| [console-setup](https://packages.debian.org/trixie/console-setup) | 1.250 | Console fonts pack | Public domain (most)<br>SIL OFL 1.1 (Terminus) |
| [GLib](https://download.gnome.org/sources/glib/) | 2.90.1 | Midnight Commander | GNU LGPLv2.1 |
| [GNU Libidn2](https://ftp.gnu.org/gnu/libidn) | 2.3.8 | BIND 9, GnuTLS | GNU GPLv3 |
| [GNU Libtasn1](https://www.gnu.org/software/libtasn1/) | 4.21.0 | GnuTLS | GNU GPLv3 |
| [GNU libunistring](https://www.gnu.org/software/libunistring/) | 1.4.2 | GnuTLS, Tilde | GNU GPLv3 |
| [GNU Nettle](https://www.lysator.liu.se/~nisse/nettle/) | 4.0 | chrony, GnuTLS | GNU GPLv2 |
| [GnuTLS](https://www.gnutls.org/) | 3.8.13 | chrony | GNU LGPLv2.1 |
| [IBM3161-font](https://github.com/wyatt8740/IBM3161-font) | 1.0 | Console fonts pack | Unifont GPLv2 |
| [Inconsolata-psf](https://github.com/xeechou/Inconsolata-psf) | | Console fonts pack | SIL OFL 1.1 |
| [inih](https://github.com/benhoyt/inih) | r63 | xfsprogs | BSD 3-Clause |
| [libao](https://github.com/xiph/libao) | 1.2.2 | mpg321 | GNU GPLv2 |
| [libassuan](https://www.gnupg.org/software/libassuan/index.html) | 3.0.2 | GnuPG | GNU GPLv3 |
| libcom_err | 1.47.4 | btrfs-progs, e2fsprogs | MIT SIPB |
| [libb64](https://github.com/libb64/libb64) | 2.0.0.1 | dosemu2 | Public domain |
| [libblkid](https://github.com/util-linux/util-linux) | 2.42.4 | btrfs-progs, exfatprogs, xfsprogs | GNU LGPLv2.1 |
| [libedit](https://thrysoee.dk/editline) | 20260512-3.1 | xfsprogs | BSD 3-Clause |
| [libevent](https://github.com/libevent/libevent) | 2.1.13 | tmux | BSD 3-Clause |
| libext2fs | 1.47.4 | btrfs-progs | GNU LGPLv2 |
| [libffi](https://github.com/libffi/libffi) | 3.8.3 | GLib | MIT |
| [libgcrypt](https://www.gnupg.org/software/libgcrypt/index.html) | 1.12.4 | GnuPG, ntfsprogs-plus | GNU GPLv3 |
| [libgpg-error](https://www.gnupg.org/software/libgpg-error/index.html) | 1.61 | GnuPG, ntfsprogs-plus | GNU GPLv3 |
| [libid3tag](https://github.com/markjeee/libid3tag) | 0.15.1b | mpg321 | GNU GPLv2 |
| [libksba](https://www.gnupg.org/software/libksba/index.html) | 1.8.1 | GnuPG | GNU GPLv3 |
| [libmad](https://github.com/markjeee/libmad) | 0.15.1b | mpg321 | GNU GPLv2 |
| [libpcap](https://www.tcpdump.org/) | 1.11.0 | NetHogs, tcpdump | BSD 3-Clause |
| [libpopt](https://github.com/rpm-software-management/popt) | 1.19 | GPT fdisk | MIT |
| [libsmi](https://www.ibr.cs.tu-bs.de/projects/libsmi/) | 0.4.8 | tcpdump | BSD-like +<br>Beerware |
| libss | 1.47.4 | e2fsprogs | MIT SIPB |
| [libssh2](https://github.com/libssh2/libssh2) | 1.11.1 | Midnight Commander | BSD 3-Clause |
| [libsysfs](https://linux-diag.sourceforge.net/Sysfsutils.html) | 2.1.1 | pcmciautils | GNU LGPLv2.1 |
| [libt3config](https://os.ghalkes.nl/t3/libt3config.html) | 1.0.0 | Tilde | GNU GPLv3 |
| [libt3highlight](https://os.ghalkes.nl/t3/libt3highlight.html) | 0.5.0 | Tilde | GNU GPLv3 |
| [libt3key](https://os.ghalkes.nl/t3/libt3key.html) | 0.2.11 | Tilde | GNU GPLv3 |
| [libt3widget](https://os.ghalkes.nl/t3/libt3widget.html) | 1.2.2 | Tilde | GNU GPLv3 |
| [libt3window](https://os.ghalkes.nl/t3/libt3window.html) | 0.4.2 | Tilde | GNU GPLv3 |
| [libtranscript](https://os.ghalkes.nl/libtranscript.html) | 0.3.4 | Tilde | GNU GPLv3 |
| [liburcu](https://github.com/urcu/userspace-rcu) | 0.15.7 | BIND 9, xfsprogs | GNU LGPLv2.1 |
| libuuid | | e2fsprogs, GPT fdisk, ntfsprogs-plus, xfsprogs | BSD 3-Clause |
| [libuv](https://github.com/libuv/libuv) | 1.53.0 | BIND 9 | MIT |
| [libxlsxwriter](https://github.com/jmcnamara/libxlsxwriter) | 1.2.5 | sc-im | BSD 2-Clause |
| [libxml2](https://github.com/gnome/libxml2) | 2.15.4 | sc-im, Universal Ctags | MIT |
| [libzip](https://github.com/nih-at/libzip) | 1.12.1 | Midnight Commander, sc-im | BSD 3-Clause |
| [musl](somethhttps://musl.libc.org/) | 1.2.6 | GCC, Tiny C Compiler | MIT |
| [musl-fts](https://github.com/void-linux/musl-fts) | 1.2.7 | exfatprogs | BSD 3-Clause |
| [ncurses](https://invisible-island.net/ncurses/) | 6.6 | Cscope, CTris, dialog, htop, Lynx, Midnight Commander, nano, Ncdu, NetHack, New BSD Games, sc-im, SHORKMINES, tic, tmux, tn5250, util-linux, x3270 | MIT |
| [nPth](https://www.gnupg.org/software/npth/index.html) | 1.8 | GnuPG | GNU LGPLv2.1 |
| [OpenSSL](https://github.com/openssl/openssl) | 3.6.5 | cURL, Git, Lynx, Midnight Commander, tcpdump, tn5250 | Apache 2.0 |
| [PCRE2](https://pcre2project.github.io/pcre2/) | 10.49 | GLib, Tilde | BSD 3-Clause w/<br>PCRE2 exception |
| [S-Lang](https://www.jedsoft.org/slang/) | 2.3.3 | dosemu2 | GNU GPLv2 |
| [zlib](https://github.com/madler/zlib) | 1.4 | btrfs-progs, Git, GLib, GnuPG, libzip | zlib |
| [Zstandard](https://github.com/Facebook/zstd) | 1.6.0 | btrfs-progs, GnuTLS | BSD 3-Clause or<br>**GNU GPLv2** |

### SHORK Utilities (SHORKUTILS)

_Only partially included with SHORK 486/586 Mini, SHORK DISC and SHORK DISKETTE; not included with SHORK 486/586 Micro_

* **[shorkbin](https://github.com/SharktasticA/shorkbin)** - An ASCII text/8-bit binary converter. Available as `bin2text`, `shorkbin` and `text2bin`.
* **[shorkdir](https://github.com/SharktasticA/shorkdir)** - Lightweight terminal-based file browser.
* **[shorkfetch](https://github.com/SharktasticA/shorkfetch)** - Displays basic system and environment information. Similar to fastfetch, neofetch, etc.
* **[shorkhelp](https://github.com/SharktasticA/shorkhelp)** - Informs of SHORK's capabilities and provides guidance.
* **[shorkoff](https://github.com/SharktasticA/shorkoff)** - A shutdown helper that safely brings the system to a controlled halt before a manual power off.
* **[shorkset](https://github.com/SharktasticA/shorkset)** - A settings program for changing display resolution, drivers (Linux modules), keyboard layout (keymap), font colour and style, mouse (gpm), network, and volume.
* **[shorkut](https://github.com/SharktasticA/shorkut)** - A system uptime source for when /proc/uptime isn't available.

### SHORK Entertainment (SHORKTAINMENT)

_Not included with SHORK 486/586 Micro, SHORK 486/586 Mini, SHORK 486/586 Writer, SHORK 486/586 Terminal and SHORK DISKETTE_

* **[shorklocomotive](https://github.com/SharktasticA/shorklocomotive)** - A shark-themed take on [sl (Steam Locomotive)](https://github.com/mtoyoda/sl) that kindly pokes fun at making typos when trying to type `ls`. Available as `sl` and `shorklocomotive`.
* **[shorkmatrix](https://github.com/SharktasticA/shorkmatrix)** - A quick, blue-themed take on the [CMatrix](https://github.com/abishekvashok/cmatrix) "digital rain" vertical scrolling text screensaver. Available as `cmatrix` and `shorkmatrix`.
* **[shorkmines](https://github.com/SharktasticA/shorkmines)** - A terminal-based minesweeper game based on [terminal-mines](https://github.com/joelekstrom/terminal-mines). Available as `shorkmines` and `terminal-mines`.
* **[shorksay](https://github.com/SharktasticA/shorksay)** - A shark-themed take on [cowsay](https://github.com/cowsay-org/cowsay), a "simple and silly" program that outputs an ASCII art shark and speech bubble containing a message of your choice. Available as `shorksay` and `cowsay`.

### SHORK 486/586 on modern hardware

SHORK 486/586 _can_ be used on some newer hardware if you so desire, but there are some considerations.

* SHORK 486/586 can work with newer x86 processors, although a default SHORK 486/586 build will not recognise more than 1 core/thread. The "Symmetric Multiprocessing Support" configuration option is available to enable symmetric multiprocessing support. Whilst SHORK 486/586 can work on an x86-64 processor, the system is still limited to supporting 32-bit software.

* A default SHORK 486/586 system will not recognise more than ~875MiB of memory. The "highmem" configuration option is available to address this, though the minimum system memory requirement is raised to 24MiB/16MiB + 8MiB swap.

* A default SHORK 486/586 system only supports PATA or SCSI hard drives. The "sata" configuration option is available to address this, though the recommended system memory amount is raised to 24MiB/16MiB + 8MiB swap.

_The planned SHORK 686 will make these modern system-orientated options obsolete in the future._



## SHORK DISC

SHORK DISC is a specialised version of the SHORK 486 Operating System that can be burned to a CD or DVD. Only a subset of BusyBox commands, utilities and software are available for it, it is only offered as a single-user (root) system, and has no persistent storage. It is envisioned as a completely immutable system or diagnostic aid, and is to be used as SHORK 486's installation media. Its ISO image is ~50MB.

### Hardware requirements

* BIOS: El Torito supported
* Processor:
    * As standard: Intel 486SX or compatible (no FPU required)
    * Can also configure for 486DX, 586, 586 TSC or 586 MMX for optimisation
* Memory: 16MiB RAM
* Disc: any CD+/-R/RW
* Graphics: IBM EGA, VGA or compatible
* Monitor: 640x350 (EGA), 640x480 (VGA) or higher
* Keyboard: AT or PS/2

### BusyBox

    ar, ash, awk, basename, bunzip2, bzcat, bzip2, cat, chmod, clear, cp,
    cpio, date, dd, df, diff, dirname, dmesg, echo, ed, eject, expr,
    fatattr, fdformat, free, grep, gunzip, gzip, hexdump, hostname, init,
    less, ln, ls, lsblk, lspci, lsscsi, lzcat, lzma, lzop, lzopcat, mdev,
    mkdir, mount, mv, patch, printenv, printf, pwd, rev, rm, sed, sync, tar,
    tee, test, touch, true, umount, uname, uncompress, unlzma, unlzop, unxz,
    unzip, vi, volname, which, xxd, xz, xzcat, zcat

### Bundled software

* [btrfs-progs](#bundled-software)
* [dmidecode](#bundled-software)
* [dosfstools](#bundled-software)
* [e2fsprogs](#bundled-software)
* [exfatprogs](#bundled-software)
* [fdutils](#bundled-software)
* [file](#bundled-software)
* [GNU Mtools](#bundled-software)
* [GPT fdisk](#bundled-software)
* [hdparm](#bundled-software)
* [isapnptools](#bundled-software)
* [lshw](#bundled-software)
* [memtester](#bundled-software)
* [Ncdu](#bundled-software)
* [ntfsprogs-plus](#bundled-software)
* [pciutils](#bundled-software)
* [sdparm](#bundled-software)
* [setserial](#bundled-software)
* [smartmontools](#bundled-software)
* [strace](#bundled-software)
* [sysfstools](#bundled-software)
* [util-linux](#bundled-software)
* [xfsprogs](#bundled-software)

### SHORK Utilities (shorkutils)

* [shorkfetch](https://github.com/SharktasticA/shorkfetch)
* [shorkhelp](https://github.com/SharktasticA/shorkhelp)
* [shorkut](https://github.com/SharktasticA/shorkut)

### SHORK Entertainment (shorktainment)

* [shorklocomotive](https://github.com/SharktasticA/shorklocomotive)
* [shorkmatrix](https://github.com/SharktasticA/shorkmatrix)
* [shorkmines](https://github.com/SharktasticA/shorkmines)
* [shorksay](https://github.com/SharktasticA/shorksay)



## SHORK DISKETTE

SHORK DISKETTE is a specialised version of the SHORK 486 Operating System that is cut-down enough to fit on a 1.44MB floppy diskette. Only a subset of BusyBox commands and utilities and SHORK Utilities are available for it due to space constraints, and is only offered as a single-user (root) system with a small amount of persistent storage in `/home`. It is envisioned as a handy emergency Linux environment, diagnostic aid and CD-ROM boot disk.

### Hardware requirements

* Processor:
    * As standard: Intel 486SX or compatible (no FPU required)
    * Can also configure for 486DX, 586, 586 TSC or 586 MMX for optimisation
* Memory: 16MiB RAM
* Diskette: 1.44 or 2.88MB
* Graphics: IBM EGA, VGA or compatible
* Monitor: 640x350 (EGA), 640x480 (VGA) or higher
* Keyboard: AT or PS/2

### BusyBox

#### Base

    ash, awk, basename, cat, chmod, clear, cp, date, dd, df, echo, expr,
    free, grep, hostname, init, less, ln, ls, lsblk, mdev, mkdir, mount, mv,
    printenv, printf, pwd, rev, rm, sed, sync, tee, test, touch, true,
    umount, uname, vi

#### Block device support enabled

    blkid, eject, fdformat, fdisk, fsck, mkdosfs/mkfs.vfat, mke2fs/mkfs.ext2

### SHORK Utilities (shorkutils)

* [shorkfetch](https://github.com/SharktasticA/shorkfetch)
* [shorkhelp](https://github.com/SharktasticA/shorkhelp)



## Building

SHORK 486, 586, DISC and DISKETTE do not presently have released compilations or media, so it must be compiled. The result are raw disk, disc or diskette images you can write to real hardware or use as-is in emulation or virtualisation software. Building may require up to ~9GiB of disk space. Please read "Notice & disclaimers" at the end of this readme before proceeding.

### Configuration

Whilst you *can* build SHORK 486 proper immediately - which produces a SHORK 486 Mini build - it is recommended to first run the SHORK 486 Build Configurator (`config.sh`) whilst in the `shork-486` directory to select SHORK 586, SHORK DISC or SHORK DISKETTE if needed, or to tailor SHORK 486/586 to your liking.

### Native building

If you are using an Arch, Debian or Fedora-based Linux distribution, run `build.sh` whilst in the `shork-486` directory. If you have not used the configurator, you will be prompted some questions to answer throughout the process. You will need to install some prerequisite packages, as listed below. If you are missing any, you will be prompted to install them - the build script can install them for you, or quit to allow you to review and install them manually. `sudo` is required for some parts such as mounting/umounting, creating/deleting loop devices, deleting stubborn result directories, and normalising result filesystem permissions.

#### Required Arch host packages

    autoconf base-devel bc bison bzip2 ca-certificates cdrtools cmake cpio
    dosfstools e2fsprogs file flex fontconfig gettext git gperf grub libffi
    libtool make meson multipath-tools nasm ncurses ninja pciutils pkgconf
    python qemu-img syslinux systemd texinfo unzip util-linux wget
    xorg-bdftopcf xorg-font-util xorg-mkfontscale xz

#### Required Debian host packages

    autoconf autopoint bc bison bzip2 cmake e2fsprogs extlinux fdisk file
    flex fontconfig gawk genisoimage gettext gettext-base git gperf isolinux
    kpartx libffi-dev libncurses-dev libtool libtool-bin libxcb1-dev make
    meson nasm ninja-build pciutils pkg-config python-is-python3 python3
    qemu-utils syslinux texinfo unzip uuid-dev wget xfonts-utils xz-utils

#### Required Fedora host packages

    autoconf automake bc bdftopcf bison byacc cmake dialog docbook-utils-pdf
    docbook2X dosfstools e2fsprogs file flex fontconfig gawk gcc genisoimage
    gettext git gperf kpartx libffi-devel libtool libuuid-devel make meson
    mkfontscale nasm ncurses-devel ninja-build patch perl pciutils python3
    qemu-img sudo syslinux-extlinux syslinux-nonlinux texinfo util-linux
    xorg-x11-font-utils

### WSL building

If you are using Windows, SHORK can be built under Windows Subsystem for Linux 2, though it has only been tested with a Debian guest thus far. WSL1 is not supported as it cannot run 32-bit binaries (which is needed as the cross-compiler SHORK uses is 32-bit). See above for the required packages for the Linux guest.

### Dockerised building

If you are using Windows, macOS (x86-64), a Linux distribution that has not been tested with native building, or want some kind of "sandbox" around the build process, you can try Dockerised building instead. It will create a Docker container with a minimal Debian 13 installation that is active for just the lifetime of the build process. You simply run `docker-compose up`.

### Build process

The following outlines what the build script will typically do.

* Permissions for any existing build or result directories are checked and fixed if they are incorrect (ie, in case an interrupted build attempt left any with root-only permissions).
* Needed build and result directories are created if they do not exist.
* If a SHORK root filesystem generated by a previous build is present, it will be deleted so it does not pollute the new build.
* The user is prompted to choose if their host Linux system is Arch-, Debian-, or Fedora-based. (This is skipped if you used the Build Configurator or building through Docker.)
* Any missing host prerequisite packages are found and flagged, asking the user if they want the build script to install them now or quit so they can review and install them manually.
* Host-based toolchain component versions are checked in case there are any mismatches. If so, the build stops and the user is advised of the issues.
* An i486 GCC + musl cross-compiler toolchain is downloaded and extracted.
* BusyBox is downloaded and compiled. Any SHORK-specific patches are applied. The result is used as SHORK's base root filesystem and userspace.
* ncurses and gpm are downloaded and compiled. ncurses' `tic` utility may also be compiled if not SHORK 486/586 Micro, SHORK 486/586 Mini, SHORK DISC or SHORK DISKETTE.
* The Linux kernel is downloaded and compiled. Any SHORK-specific patches are applied. If SHORK 486/586, any potential kernel modules are also compiled.
* All desired SHORK Utilities, SHORK Entertainment and bundled software, required libraries, and fonts are downloaded and compiled.
* Any non-essential files (documentation, man pages, templates, etc.) post bundled software compiling will be trimmed to save space
* All licences for SHORK's components and bundled software are copied to the root filesystem.
* Building the root filesystem continues. Any further required subdirectories are created, and any required system files and default configuration files are copied. Keymaps, the PCI IDs database, and (if SHORK DISC) payload are also copied at this point.
* If building a multi-user system, specific permissions are applied to files in the root filesystem to ensure sensitive executables can only be run by root, `sudo`, etc.
* If SHORK DISKETTE, the root filesystem is compressed into a `.cpio.lzma` archive.
* If the patched EXTLINUX/ISOLINUX/SYSLINUX option was enabled, SHORK's fork of SYSLINUX is downloaded and compiled.
* If SHORK 486/586 and using EXTLINUX, the right MBR binary is found in the host's filesystem.
* The result disk (SHORK 486/586), disc (SHORK DISC) or diskette (SHORK DISKETTE) image is created, and the kernel, root filesystem and bootloader are installed to it.
* An after-build report is generated and (if SHORK 486/586) copied to the result image.
* If SHORK 486/586 and desired, qemu-img is used to produce a VMware virtual machine disk based on the result image.
* The same permission checks and fixes from the start are run again to ensure no root-only permissions are left behind.
* Any stale mounts and block device mappings left by image builds are cleaned up.

### After building

Once built, one or more disk images and an after-build report (`report.txt`) should be present in the `images` folder. The possible images are as follows:

* `shork-486.img`/`shork-586.img`: Can be used as-is with PC emulation software like 86Box or written to a real disk using (e.g.) `dd`.
* `shork-486.vmdk`/`shork-586.vmdk` (if enabled): Can be used as-is with VMware Workstation/Player or VirtualBox.
* `shork-disc.iso` Can be used as-is as an inserted optical disc on most PC emulation and virtualisation software or burned to a real disc.
* `shork-diskette.img` Can be used as-is as an inserted floppy diskette on most PC emulation and virtualisation software or written to a real diskette using (e.g.) `dd`.

It is recommended to move or copy the images out of this directory before extensive or serious use because they will be replaced if the build process is rerun. The after-build report is provided to confirm whether the build was completed as intended. It confirms the type of build made, the time it took to create, the minimum system memory requirement, some handy disk/disc/diskette image statistics, and which programs or features are included or excluded.



## Scripts & configuration

* `build.sh`: Contains the complete download and compilation process that produces a working SHORK system on two disk images.

* `config.sh`: Contains an interactive configurator used to tailor SHORK to your liking before building.

* `clean.sh`: Deletes anything that was downloaded, created or generated by `build.sh`.



### Build configuration

When running the SHORK 486 Build Configurator, you will be prompted to select the following:

* Build environment (Arch native, Debian native/Dockerised or Fedora native)
* Target distribution (SHORK 486/586, SHORK DISC or SHORK DISKETTE)
* _If SHORK 486/586:_
    * Build type (default, max, plus, writer, terminal, offline, mini, micro or custom)
    * Target disk size (size in MiB, max 102400MiB)
    * __If target disk size is more than or equal to 20MiB:__
        * Separate boot partition (yes/no)
    * VMware virtual machine disk image (yes/no)
    * Swap partition size (size in MiB, max 64MiB)
    * __If not "Micro" or "Mini" build type selected:__
        * Dynamic swap (yes/no)
* _If SHORK DISKETTE:_
    * Target diskette size (1.44MB or 2.88MB)
* Target architecture (486SX, 486DX, 586, 586TSC or 586MMX)
* Linux kernel version (7.4, 7.3.11, 7.2.15, 7.1.13 or 7.0.14)
* Keyboard scancode set (skip, set 2 or set 3)
* _If SHORK 486/586:_
    * __If not "Micro" or "Mini" build type selected:__
        * Keyboard layout (keymap) (single choice)
    * Symmetric multiprocessing support (yes/no)
    * __If "Custom" build type selected:__
        * Ethernet networking support (yes/no)
* _If SHORK DISKETTE:_
    * Block Device support (yes/no)
* Patched [EXT/ISO/SYS]LINUX (yes/no)
* Hostname (text input)
* _If SHORK 486/586:_
    * __If not "Micro" or "Mini" build type selected:__
        * Multi-user support (yes/no)
            * Root password (text input)
    * Serial console mode (yes/no)
        * Serial console port (text input)
    * __If "Custom" build type selected:__
        * Bundled software (multiple choice)
        * Options (all other configuration) (multiple choice)
    * __If DOS emulation included:__
        * Bundled FreeDOS environment (yes/no)

Below are further explanations for options that could not fit into the configurator itself.



#### Separate Boot Partition

Selecting "Yes" here will add a separate 6MiB (EXTLINUX) or 18MiB (GRUB) boot partition to the start of the resulting disk drive image, which is where the bootloader and the Linux kernel image will be installed to instead of into the root partition. Some BIOSes before the mid-1990s do not support reading beyond 1024 cylinders via their INT13h calls, which when given 16 heads and 63 sectors, results in a ~504MiB (~528MB) maximum readable disk size. The boot process relies on such calls to read the bootloader and kernel image from the disk, thus, it is important that both components are within the first 1024 cylinders in order to be read. When given just one large root partition, these components could be physically stored anywhere on the disk, including outside this boundary. Once loaded, Linux is not bound by the same limitation, as it uses its own disk drivers rather than BIOS calls. As such, if your target disk image is 505MiB or larger, it is recommended to say "yes" here.



#### Keyboard Scancode Set

Allows you to specify an IBM scancode set for SHORK to request. For most AT and PS/2 keyboards, this is likely not needed and can be skipped. But some specific keyboards or computers with integrated keyboards have been known to require a specific one.

* Skipping is typically recommended as most 486 and 586 era keyboards should work as-is.
* Set 2 is what all AT keyboards are limited to, and should also be supported by a compliant PS/2 keyboard.
* Set 3 is what many '80s and '90s IBM Display Station keyboards (315X, 316X, 3179, 3180, 319X, 3270 PC, 3290-2 and InfoWindow) are limited to, and should also be supported by a compliant PS/2 keyboard. The following are also known to require set 3:
    * IBM 9545 ThinkPad 755C



#### Symmetric Multiprocessing Support

Selecting "Yes" here will enable symmetric multiprocessing (SMP) support in SHORK 486/586. It allows SHORK 486/586 to take advantage of multi-socket, multi-core and/or multi-threaded systems, useful if you intend to run SHORK 486/586 on a multi-socket Intel Pentium system or on much newer hardware. It may add ~1-2MiB to idle memory usage, meaning SHORK 486/586's physical memory requirement should be considered raised by ~2MiB unless the same amount or more swap memory is present. SHORK 486/586 with SMP support can still run on single-thread systems.



#### Ethernet Networking Support

Selecting "Yes" here will enable ethernet networking support in SHORK 486/586. BusyBox will include many relevant networking utilties and daemons. If making a custom build, you will be allowed to select bundled software and options that require an internet connection in the subsequent prompts.



#### Multi-User Support

Selecting "Yes" here will enable multi-user and password-protected user support in SHORK 486/586. BusyBox will include many relevant user management utilities, and the sudo package (`sudo`, `sudoedit` and `visudo`) will be included. You will be asked to input a root password in the following prompt.



#### Patched [EXT/ISO/SYS]LINUX

EXTLINUX (SHORK 486/586), ISOLINUX (SHORK DISC) and SYSLINUX (SHORK DISKETTE) are the default bootloaders used for the SHORK 486 Operating System. Selecting "Yes" here will tell the build script to use [my forked SYSLINUX repository](https://github.com/SharktasticA/syslinux) instead of your host Linux distribution's maintained packaged version. This version addresses a memory detection error to resolve the "Booting kernel failed: Invalid argument" or boot menu looping issue that the stock EXTLINUX/SYSLINUX may encounter with some BIOSes when attempting to boot the kernel with.

* Some people need this, some people do not - see the list below, or try without first, then enable this if this error or something like it occurs.
* Known hardware that need this includes: Chicony NB5 & [derivatives](https://www.macdat.net/laptops/chicony/nb5.php), HP OmniBook 800CT, IBM 2625 ThinkPad 365E/365ED, IBM 6381 PS/ValuePoint
    * If you discover more hardware that needs this, please get in touch so I can update this list for future users!
* This may significantly increase total build time, but it does not affect system requirements.
* The patch was discovered by akeym - thank you!
* _Note: If enabled and making a custom build, the option to use GRUB 2.x instead of EXTLINUX offered later will be ignored._



#### Bundled Software

* **dosemu2**: Adds dosemu2 to provide a DOS emulation environment. Currently, SHORK's inclusion of it is useful only for text-mode DOS applications - trying to run a graphics-mode application will likely crash, but work to address this is underway. It ideally requires 20MiB RAM, or at least 16MiB RAM with 4MiB swap. Efforts to bring this memory requirement down are also underway.
    * **dosemu2's inclusion is an experimental feature - expect quirks and incompleteness!**
    * Including dosemu2 will also give you the option to include a bundled FreeDOS environment for it toward the end of the Build Configurator. It includes the FreeDOS kernel, COMMAND.COM, DEBUG.COM, EDIT.EXE, MEM.EXE, MORE.EXE, MOVE.EXE and XCOPY.EXE (total ~0.5MiB).
    * If you decline the aforementioned option, you will need to install or provide your own DOS. To help with this, you can create the `shork-486/payload/drive_c` directory and copy a complete DOS installation into it, so that it will be subsequently copied into the final hard disk image for you. This directory is not deleted or modified by the build process, so it is safe to keep files in it across multiple builds.

* **dosfstools**: Adds utilities for creating, inspecting and maintaining FAT12, FAT16 and FAT32 filesystems.
    * **Note:** If included, BusyBox's `mkdosfs`/`mkfs.vfat` implementation will be disabled in favour of dosfstools'.

* **e2fsprogs**: Adds utilities for creating, inspecting and maintaining ext2, ext3 and ext4 filesystems.
    * **Note:** If included, BusyBox's `blkid`, `chattr`, `fsck`, `lsattr`, `mke2fs`/`mkfs.ext2`, `tune2fs` and `uuidgen` implementations will be disabled in favour of e2fsprogs'.

* **file**: Adds the `file` command, which can identify a file's type by checking its contents against a database of possible magic signatures. Due to the size of said database, 16MiB RAM is required for it to work correctly.

* **gcc**: Adds the GCC's C, C++ and Fortran compiler, musl C standard library and GNU Bintuils. Using `g++` requires more system memory than usual, hence it is not included by default. Memory requirements are ideally 32MiB system memory if no swap, 24MiB with 8MiB swap or 16MiB with 16MiB swap.
    * **Note:** If included, BusyBox's `ar` and `strings` implementations will be disabled in favour of GNU Binutils'.

* **midnight-cmdr**: Adds the GNU Midnight Commander file manager. It presently has a hard dependency on networking, but making this optional is planned. Memory requirements are ideally 16MiB with 4MiB swap.

* **nbsdgames**: Adds a pack of 22 ncurses-based games. It includes battleship, checkers, darrt, fifteen, fisher, jewels, memoblocks, miketron, mines, muncher, pipes, rabbithole, redsquare, revenge, reversi, scissor, sjump, snakeduel, sos, sudoku, trsr, and tugow. They require at least 12MiB RAM.

* **perl**: Includes the Perl general-purpose scripting language interpreter. Using Perl independently or Perl-based tools like GNU Autoconf or Automake require ideally 24MiB RAM, or at least 16MiB RAM with 8MiB swap.

* **shorkgui**: Includes SHORK 486/586's graphical environment ("SHORKGUI"). It's comprised of the TinyX display server, TWM window manager, various supporting X11 utilities, st terminal emulator, and the `shorkgui` utility.
    * **SHORKGUI is an experimental feature - expect quirks and incompleteness!**
    * As it is subject to big changes, the system requirements are not set in stone. But the following should provide a usable experience for now:
        * IntelDX4 (ideally; 486SX, 486DX, etc. work but are very slow)
        * 24MiB physical memory
        * A display card supported by either `vga16fb` or `vesafb` framebuffer drivers

* **shorktainment**: Includes the SHORK Entertainment programs bundle: shorklocomotive, shorkmatrix, shorkmines, and shorksay.

* **vim**: Adds the Vi IMproved (Vim) text editor. Some of its features like syntax highlighting seem be memory-intensive for 486-era levels of RAM, so memory requirements are ideally 32MiB system memory if no swap, 24MiB with 8MiB swap or 16MiB with 16MiB swap.
    * **Note:** If included, BusyBox's `xxd` implementation will be disabled in favour of Vim's.

#### Options

* **fb**: Adds vesafb and vga16fb framebuffer support and enables BusyBox's `fbset` and `fbsplash` implementations. This allows a framebuffer device to be created when supported hardware is present, which in turn allows an X server to run, and gives applications per-pixel read/write capabilities. `shorkset` will also be able to offer VBE-style resolutions for vesafb, and other framebuffer-specific settings.

* **fs-btrfs**: Adds kernel-level Btrfs filesystem support. Its inclusion notably increasing the kernel image size by ~630KiB. Its RAM requirements are 24MiB with no swap or 16MiB with 8MiB swap.

* **fs-xfs**: Adds kernel-level XFS filesystem support. Its inclusion notably increasing the kernel image size by ~400KiB. Its RAM requirements are 24MiB with no swap or 16MiB with 8MiB swap.

* **grub**: Uses a GRUB 2.x bootloader instead of EXTLINUX. GRUB may be more familiar to modern Linux users, but it requires approximately 12MiB more space than EXTLINUX. The build script overrides this option if you said "Yes" to using SHORK's patched fork of EXTLINUX.

* **highmem**: Adds kernel-level high memory support and declares that non-reserved physical memory starts at 16MiB instead of 1MiB. In general, this is provided in case someone wanted to try SHORK 486/586 on a more modern system with more than 875MiB RAM. **It is not needed for most '90s hardware**. Its RAM requirements are 24MiB with no swap or 16MiB with 8MiB swap.

* **no-vdso32**: Adds `vdso32=0` to the Linux kernel command line to disable 32-bit vDSO and its SEP-based (SYSENTER/SYSEXIT) syscall path in favour of the universal `int $0x80`. This is enabled by default as it does not affect 486/586 performance but prevents a kernel panic with Intel Pentium Pro and Socket 8 Pentium II OverDrive processors that report SEP via CPUID but in fact do not work with it. If you plan to use SHORK 486/586 on 'real' Intel Pentium II or newer processors, you can disable this for a marginal performance gain.

* **pci.ids**: Includes a PCI vendor:device ID database. If pciutils is included, the full ~1.4MiB database will be included so `lspci` can identify PCI/PCIe devices in general. Otherwise, a graphics card-only 0.1MiB database is included just for `shorkfetch`'s "GPU" field. It is safe to exclude this database, but the aforementioned programs will lose their ability to identify devices.

* **pcmcia**: Adds kernel-level PCMCIA (PC Card and CardBus) support, and provides Linux modules/drivers for various PCMCIA bridges and networking cards (if Ethernet networking support is also enabled). If you are using a computer without PCMCIA slots, you might as well exclude it for a little extra disk space.

* **preempt-full**: Enables the kernel's full preemption model instead of none. Whilst not strictly required (except for SMP-enabled configurations), a preemptive kernel's scheduler can interrupt a task running non-critical kernel code and switch to another. This can improve responsiveness and prevent stalls under load. However, full preemption increases the kernel image size by ~48KiB, so you can disable it for a little extra space and memory headroom if you are happy with the trade-offs.

* **sata**: Adds kernel-level AHCI SATA support. This is provided in case someone wanted to try SHORK 486/586 on a more modern system with SATA controller capable of AHCI mode. **It is not needed for most '90s hardware**. Its RAM requirements are 24MiB with no swap or 16MiB with 8MiB swap.

* **usb**: Adds kernel-level USB and HID support and enables BusyBox's `lsusb` implementation. This is provided in case someone wanted to try SHORK 486/586 on a system with USB peripherals and/or mass storage devices.

* **zswap**: Adds kernel-level zswap support. zswap allows memory pages to be compressed into a pool in RAM rather than immediately swapped to disk. This reduces disk access from swapping, but compression and decompression costs CPU time in return. Enable or disable this to go easier on the disk or CPU, respectively.

### Build automation

These build script parameters are provided to help automate its use, especially for successive runs. It is useful if you want to rebuild SHORK when the only differences are changes to sysfiles or the target disk image and swap sizes, and not to the kernel, selected bundled programs or features. It is **not recommended** to use the "skip BusyBox" or "skip kernel" parameters when making a build after running the build configurator or pulling any updates from the SHORK 486 GitHub repository, as it results in using stale compilations that do not reflect configuration or repository changes.

* **Always (re)build** (`--always-build`): Used to ensure the kernel is always (re)built. This will skip the prompt that appears if the kernel is already downloaded and built, acting like the user selected the "Reset & clean" option.
    * This does nothing if the "skip kernel" parameter is also used.

* **Is Arch** (`--is-arch`): Used to skip the host Linux distribution selection prompt and the build script will assume it is running on an Arch-based system.

* **Is Debian** (`--is-debian`): Used to skip the host Linux distribution selection prompt and the build script will assume it is running on a Debian-based system.

* **Is Fedora** (`--is-fedora`): Used to skip the host Linux distribution selection prompt and the build script will assume it is running on a Fedora-based system.

* **Skip BusyBox** (`--skip-busybox`): Used to skip recompiling BusyBox.
    * This parameter requires at least one complete build.

* **Skip kernel** (`--skip-kernel`): Used to skip recompiling the kernel.
    * This parameter requires at least one complete build.



## Directories

* `build`: Contains the source code repositories, the root filesystem and the kernel image downloaded or made by the build process.
    * Created after a build attempt is made.
    * Do not directly modify or add files to this directory, as its contents may be deleted and recreated upon running the build script again.

* `configs`: Contains configuration files used when compiling certain software, most notably SHORK's tailored Linux kernel and BusyBox `.config` files.

* `images`: Contains the result raw disk images and an after-build report created by the build process.
    * Created after a build attempt is made.

* `patches`: Contains diff patches for the Linux kernel, BusyBox and other bundled software to restore removed functionality and/or implement new functionality required for SHORK.

* `payload`: A place to put files you wish to bundle into a SHORK DISC image.

* `release`: (TODO)

* `shorkutils`: Contains custom SHORK Utilities to be copied into the root filesystem. (Deprecated)

* `sysfiles`: Contains important system files to be copied into the root filesystem.



## Notice & disclaimers

### Building SHORK

Running `build.sh` directly for natively building SHORK will automatically perform several tasks on the host computer and operating system, including installing prerequisite host packages, downloading several gigabytes of required source code, modifying `PATH`, and creating some environment variables. I would advise you review what the script does to ensure it does not conflict with your existing configuration. Consider Dockerised building to minimise impact to your host operating system.

Running `clean.sh` will delete everything `build.sh` has downloaded, created or generated; the `build` and `images` directories and their contents. If you have made any manual changes to anything inside those directories, they will be lost when running this shell script.

### Using SHORK

When built as a single-user system or a multi-user system with no additional users, you will be the root user when using SHORK. Make sure to act accordingly, and use it considerately and responsibly.



## Generative AI policy

The SHORK 486 Operating System is developed under a policy of **no LLM-generated code or documentation, and no AI-generated images**. PR requests that contain contributions from an LLM bot or are obviously LLM-generated will be denied. I cannot vouch this for third-party libraries, or that the tutorials and sources I may be reading weren't influenced by generative AI content unbeknownst to me, but I will do my best to recognise such and ensure this doesn't affect the things I control. Whatever your views on this subject, I ask that you respect my wish for the SHORK family (SHORK itself, SHORK Utilities and SHORK Entertainment) to be free of such influence as far as is humanly possible.



## Acknowledgements

* [FLOPPINUX](https://github.com/w84death/floppinux) (CC0-1.0) was the starting point for the SHORK project. It is a great idea and a fun way to learn how to set up your first small Linux system.
* This product includes software developed by Andrés Martinelli <andmarti@gmail.com> (sc-im).
