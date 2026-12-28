#!/bin/bash

######################################################
## SHORK 486 Build Configurator                     ##
######################################################
## Kali (links.sharktastica.co.uk)                  ##
######################################################



# Check if dialog is present
if ! command -v dialog &> /dev/null; then
    echo "SHORK 486 Build Configurator requires the dialog utility to be installed. The package containing it is most likely simply \"dialog\"."
    exit 1
fi



CURR_DIR=$(pwd)
WIDTH=85
HEIGHT=20



MAX_DISK=102400
MAX_SWAP=64

CUSTOM_DEF_SWAP=0
CUSTOM_MIN_DISK=8
DEFAULT_DEF_SWAP=8
DEFAULT_MIN_DISK=150
MAX_DEF_SWAP=16
MAX_MIN_DISK=690
MICRO_DEF_SWAP=0
MICRO_MIN_DISK=4
MINI_DEF_SWAP=0
MINI_MIN_DISK=8
OFFLINE_DEF_SWAP=8
OFFLINE_MIN_DISK=110
PLUS_DEF_SWAP=16
PLUS_MIN_DISK=670
TERM_DEF_SWAP=8
TERM_MIN_DISK=70
WRITER_DEF_SWAP=16
WRITER_MIN_DISK=90

ALWAYS_BUILD=true
DIST="SHORK 486"
ID="shork-486"
IS_ARCH=false
IS_FEDORA=false
IS_DEBIAN=true
BUILD_TYPE=""
TARGET_DISK=8
ENABLE_BOOT_PART=false
ENABLE_VMDK=false
TARGET_SWAP=0
ENABLE_DYN_SWAP=false
SETUP_DYN_SWAP=false
EST_MIN_RAM="8MiB"
TARGET_ARCH="486SX"
LINUX_VER="7.4"
SCANCODE_SET=-1
SET_KEYMAP="qwerty_en_us"
ENABLE_SMP=false
ENABLE_NET_ETH=false
ENABLE_CDROM=false
FIX_EXTLINUX=true
HOSTNAME="shork-486"
ENABLE_MULTIUSER_REAL=false
ROOT_PASSWD=""
ENABLE_SERIAL_CON=false
SERIAL_CON_PORT="ttyS0"
INCLUDE_AUTOCONF=false
INCLUDE_AUTOMAKE=false
INCLUDE_BIND9_DNSUTILS=false
INCLUDE_BTRFS_PROGS=false
INCLUDE_C3270=false
INCLUDE_CHRONY=false
INCLUDE_CSCOPE=false
INCLUDE_CTAGS=false
INCLUDE_CTRIS=false
INCLUDE_CURL=false
INCLUDE_DIALOG=false
INCLUDE_DMIDECODE=false
INCLUDE_DOSEMU2=false
INCLUDE_DOSFSTOOLS=false
INCLUDE_DROPBEAR=false
INCLUDE_E2FSPROGS=false
INCLUDE_EXFATPROGS=false
INCLUDE_FDUTILS=false
INCLUDE_FILE=false
INCLUDE_GCC=false
INCLUDE_GIT=false
INCLUDE_GNUPG=false
INCLUDE_GPM=false
INCLUDE_GPTFDISK=false
INCLUDE_HDPARM=false
INCLUDE_HTOP=false
INCLUDE_INDENT=false
INCLUDE_ISAPNPTOOLS=false
INCLUDE_JOE=false
INCLUDE_LIBTOOL=false
INCLUDE_LSB_RELEASE_MIN=false
INCLUDE_LSHW=false
INCLUDE_LUA=false
INCLUDE_LYNX=false
INCLUDE_M4=false
INCLUDE_MAKE=false
INCLUDE_MEMTESTER=false
INCLUDE_MG=false
INCLUDE_MICROPYTHON=false
INCLUDE_MIDNIGHT_CMDR=false
INCLUDE_MPG321=false
INCLUDE_MT_ST=false
INCLUDE_MTOOLS=false
INCLUDE_NANO=false
INCLUDE_NASM=false
INCLUDE_NBSDGAMES=false
INCLUDE_NCDU=false
INCLUDE_NETHACK=false
INCLUDE_NETHOGS=false
INCLUDE_NTFSPROGS_PLUS=false
INCLUDE_PATCHELF=false
INCLUDE_PCIUTILS=false
INCLUDE_PCMCIAUTILS=false
INCLUDE_PERL=false
INCLUDE_SC_IM=false
INCLUDE_SDPARM=false
INCLUDE_SETSERIAL=false
INCLUDE_SHORKGUI=false
INCLUDE_SHORKSTALL=false
INCLUDE_SHORKTAINMENT=false
INCLUDE_SMARTMONTOOLS=false
INCLUDE_STRACE=false
INCLUDE_SUDO=false
INCLUDE_SYSFSUTILS=false
INCLUDE_TCC=false
INCLUDE_TCPDUMP=false
INCLUDE_TILDE=false
INCLUDE_TN5250=false
INCLUDE_TNFTP=false
INCLUDE_TMUX=false
INCLUDE_UTIL_LINUX=false
INCLUDE_VIM=false
INCLUDE_XFSPROGS=false
ENABLE_BTRFS=false
INCLUDE_CON_FONTS=false
ENABLE_DMI=false
ENABLE_EXFAT=false
ENABLE_FB=false
INCLUDE_FREEDOS=false
USE_GRUB=false
ENABLE_HELP_VERBOSE=false
ENABLE_HIGHMEM=false
INCLUDE_KEYMAPS=false
ENABLE_LOOP=false
ENABLE_MENU=false
ENABLE_MOUSE=false
ENABLE_NO_VDS032=true
ENABLE_NTFS=false
INCLUDE_PCI_IDS=false
ENABLE_PCMCIA=false
ENABLE_PREEMPT_FULL=false
ENABLE_SATA=false
ENABLE_SCSI_EXP=false
ENABLE_SOUND=false
ENABLE_UNICODE_CF=false
ENABLE_USB=false
ENABLE_XFS=false
ENABLE_ZSWAP=false

get_est_min_ram()
{
    EST_MIN_RAM="8MiB"
    if [[ "$ID" == "shork-"*86 ]]; then
        if [ "$BUILD_TYPE" == "default" ]; then
            EST_MIN_RAM="16MiB + 8MiB swap"
        elif [ "$BUILD_TYPE" == "max" ]; then
            EST_MIN_RAM="24MiB + 8MiB swap"
        elif [ "$BUILD_TYPE" == "plus" ]; then
            EST_MIN_RAM="16MiB + 16MiB swap"
        elif [ "$BUILD_TYPE" == "writer" ]; then
            EST_MIN_RAM="16MiB + 16MiB swap"
        elif [ "$BUILD_TYPE" == "terminal" ]; then
            EST_MIN_RAM="16MiB + 8MiB swap"
        elif [ "$BUILD_TYPE" == "offline" ]; then
            EST_MIN_RAM="12MiB + 8MiB swap"
        elif [ "$BUILD_TYPE" == "mini" ]; then
            EST_MIN_RAM="8MiB"
        elif [ "$BUILD_TYPE" == "micro" ]; then
            EST_MIN_RAM="7MiB"
        elif [ "$BUILD_TYPE" == "custom" ]; then
            local i var ram highest=8

            # Features we are certain increase the minimum RAM
            if $ENABLE_HIGHMEM || $ENABLE_SATA; then
                EST_MIN_RAM="24MiB (ideal)/16MiB + 8MiB swap"
                highest=24
            elif $ENABLE_NET_ETH || $ENABLE_MULTIUSER_REAL; then
                EST_MIN_RAM="12MiB"
                highest=12
            elif $ENABLE_SMP || $ENABLE_FB; then
                EST_MIN_RAM="10MiB"
                highest=10
            fi

            # Find the highest "Req. RAM" for a bundled software
            for (( i = 0; i < ${#BUNDLED_SOFTWARE[@]}; i += 9 )); do
                var="${BUNDLED_SOFTWARE[i+6]}"
                [[ "${!var:-}" == true ]] || continue
                ram="${BUNDLED_SOFTWARE[i+5]}"

                # Skip when if memory figure
                [[ -n "$ram" ]] || continue

                # Compare leading number ("ideal" value)
                if [[ "$ram" =~ ^([0-9]+) ]]; then
                    val="${BASH_REMATCH[1]}"
                    if (( val > highest )); then
                        highest=$val
                        EST_MIN_RAM="$ram"
                    fi
                fi
            done

            # ...ditto for options
            for (( i = 0; i < ${#OPTIONS[@]}; i += 7 )); do
                var="${OPTIONS[i+6]}"
                [[ "${!var:-}" == true ]] || continue
                ram="${OPTIONS[i+5]}"

                # Skip when if memory figure
                [[ -n "$ram" ]] || continue

                # Compare leading number ("ideal" value)
                if [[ "$ram" =~ ^([0-9]+) ]]; then
                    val="${BASH_REMATCH[1]}"
                    if (( val > highest )); then
                        highest=$val
                        EST_MIN_RAM="$ram"
                    fi
                fi
            done
        fi
    elif [[ "$ID" == "shork-disc" ]]; then
        EST_MIN_RAM="12MiB"
    elif [[ "$ID" == "shork-diskette" ]]; then
        EST_MIN_RAM="16MiB"
    fi
}

keymap_name()
{
    case "$1" in
        qwerty_by)          echo "Belarusian (QWERTY)" ;;
        azerty_be)          echo "Begian (AZERTY)" ;;
        qwerty_bg)          echo "Bulgarian (QWERTY)" ;;
        qwerty_bg_cp1251)   echo "Bulgarian (QWERTY, cp1251)" ;;
        qwertz_hr)          echo "Croatian (QWERTZ)" ;;
        qwerty_cz)          echo "Czech (QWERTY)" ;;
        qwerty_cz_prog)     echo "Czech (QWERTY, programmers)" ;;
        qwerty_dk)          echo "Danish (QWERTY)" ;;
        qwerty_nl)          echo "Dutch (QWERTY)" ;;
        dvorak_en_gb)       echo "English (Dvorak, United Kingdom)" ;;
        dvorak_en_us)       echo "English (Dvorak, United States)" ;;
        qwerty_ca_multi)    echo "English (QWERTY, Canadian Multilingual)" ;;
        qwerty_en_gb)       echo "English (QWERTY, United Kingdom)" ;;
        qwerty_en_us)       echo "English (QWERTY, United States)" ;;
        qwerty_et)          echo "Estonian (QWERTY)" ;;
        qwerty_fa)          echo "Farsi (QWERTY)" ;;
        qwerty_fi)          echo "Finnish/Swedish (QWERTY)" ;;
        azerty_fr_lat1)     echo "French (AZERTY, France, Latin 1)" ;;
        azerty_fr_lat9)     echo "French (AZERTY, France, Latin 9)" ;;
        qwerty_fr_ca)       echo "French (QWERTY, Canada)" ;;
        qwertz_fr_ch)       echo "French (QWERTZ, Swiss)" ;;
        qwertz_de)          echo "German (QWERTZ)" ;;
        qwertz_de_prog)     echo "German (QWERTZ, programmers)" ;;
        qwerty_el)          echo "Greek (QWERTY)" ;;
        qwerty_he)          echo "Hebrew (QWERTY)" ;;
        qwertz_hu)          echo "Hugarian (QWERTZ)" ;;
        qwerty_is)          echo "Icelandic (QWERTY)" ;;
        qwerty_it)          echo "Italian (QWERTY)" ;;
        qwerty_jp)          echo "Japanese (QWERTY)" ;;
        qwerty_jp_pc110)    echo "Japanese (QWERTY, IBM PC110)" ;;
        qwerty_lv_lat4)     echo "Latvian (QWERTY, Latin 4)" ;;
        qwerty_lv_lat7)     echo "Latvian (QWERTY, Latin 7)" ;;
        qwerty_lt)          echo "Lithuanian (QWERTY)" ;;
        qwerty_mk)          echo "Macedonian (QWERTY)" ;;
        qwerty_no)          echo "Norwegian (QWERTY)" ;;
        qwerty_pl)          echo "Polish (QWERTY)" ;;
        qwertz_pl)          echo "Polish (QWERTZ)" ;;
        qwerty_pt_br)       echo "Portuguese (QWERTY, Brazil)" ;;
        qwerty_pt)          echo "Portuguese (QWERTY, Portugal)" ;;
        qwerty_ro)          echo "Romanian (QWERTY)" ;;
        qwerty_ru_cp1251)   echo "Russian (QWERTY, cp1251)" ;;
        qwerty_ru_koi-8)    echo "Russian (QWERTY, KOI-8)" ;;
        qwertz_sr)          echo "Serbian (QWERTZ)" ;;
        qwertz_sk)          echo "Slovak (QWERTZ)" ;;
        qwertz_sk_prog)     echo "Slovak (QWERTZ, programmers)" ;;
        qwertz_sl)          echo "Slovenian (QWERTZ)" ;;
        qwerty_es_la)       echo "Spanish (QWERTY, Latin America)" ;;
        qwerty_es)          echo "Spanish (QWERTY, Spain)" ;;
        qwerty_tr_f)        echo "Turkish (QWERTY, F)" ;;
        qwerty_tr_q)        echo "Turkish (QWERTY, Q)" ;;
        qwerty_ua_koi-8)    echo "Ukrainian (QWERTY, KOI-8)" ;;
        *)                  echo "..." ;;
    esac
}

load_env()
{
    if [[ -f .env ]]; then
        source .env
    fi
}

save_env()
{
    get_est_min_ram

    {
        echo "ALWAYS_BUILD=$ALWAYS_BUILD"
        printf 'DIST=%s\n' "$(printf '"%s"' "$DIST")"
        printf 'ID=%s\n' "$(printf '"%s"' "$ID")"
        echo "IS_ARCH=$IS_ARCH"
        echo "IS_DEBIAN=$IS_DEBIAN"
        echo "IS_FEDORA=$IS_FEDORA"
        printf 'BUILD_TYPE=%s\n' "$(printf '"%s"' "$BUILD_TYPE")"
        echo "TARGET_DISK=$TARGET_DISK"
        echo "ENABLE_BOOT_PART=$ENABLE_BOOT_PART"
        echo "ENABLE_VMDK=$ENABLE_VMDK"
        echo "TARGET_SWAP=$TARGET_SWAP"
        echo "ENABLE_DYN_SWAP=$ENABLE_DYN_SWAP"
        echo "SETUP_DYN_SWAP=$SETUP_DYN_SWAP"
        printf 'EST_MIN_RAM=%s\n' "$(printf '"%s"' "$EST_MIN_RAM")"
        printf 'TARGET_ARCH=%s\n' "$(printf '"%s"' "$TARGET_ARCH")"
        printf 'LINUX_VER=%s\n' "$(printf '"%s"' "$LINUX_VER")"
        echo "SCANCODE_SET=$SCANCODE_SET"
        printf 'SET_KEYMAP=%s\n' "$(printf '"%s"' "$SET_KEYMAP")"
        echo "ENABLE_SMP=$ENABLE_SMP"
        echo "ENABLE_NET_ETH=$ENABLE_NET_ETH"
        echo "ENABLE_CDROM=$ENABLE_CDROM"
        echo "FIX_EXTLINUX=$FIX_EXTLINUX"
        printf 'HOSTNAME=%s\n' "$(printf '"%s"' "$HOSTNAME")"
        echo "ENABLE_MULTIUSER_REAL=$ENABLE_MULTIUSER_REAL"
        printf 'ROOT_PASSWD=%s\n' "$(printf "'%s'" "$ROOT_PASSWD")"
        echo "ENABLE_SERIAL_CON=$ENABLE_SERIAL_CON"
        printf 'SERIAL_CON_PORT=%s\n' "$(printf '"%s"' "$SERIAL_CON_PORT")"
        echo "INCLUDE_AUTOCONF=$INCLUDE_AUTOCONF"
        echo "INCLUDE_AUTOMAKE=$INCLUDE_AUTOMAKE"
        echo "INCLUDE_BIND9_DNSUTILS=$INCLUDE_BIND9_DNSUTILS"
        echo "INCLUDE_BTRFS_PROGS=$INCLUDE_BTRFS_PROGS"
        echo "INCLUDE_C3270=$INCLUDE_C3270"
        echo "INCLUDE_CHRONY=$INCLUDE_CHRONY"
        echo "INCLUDE_CSCOPE=$INCLUDE_CSCOPE"
        echo "INCLUDE_CTAGS=$INCLUDE_CTAGS"
        echo "INCLUDE_CTRIS=$INCLUDE_CTRIS"
        echo "INCLUDE_CURL=$INCLUDE_CURL"
        echo "INCLUDE_DIALOG=$INCLUDE_DIALOG"
        echo "INCLUDE_DMIDECODE=$INCLUDE_DMIDECODE"
        echo "INCLUDE_DOSEMU2=$INCLUDE_DOSEMU2"
        echo "INCLUDE_DOSFSTOOLS=$INCLUDE_DOSFSTOOLS"
        echo "INCLUDE_DROPBEAR=$INCLUDE_DROPBEAR"
        echo "INCLUDE_E2FSPROGS=$INCLUDE_E2FSPROGS"
        echo "INCLUDE_EXFATPROGS=$INCLUDE_EXFATPROGS"
        echo "INCLUDE_FDUTILS=$INCLUDE_FDUTILS"
        echo "INCLUDE_FILE=$INCLUDE_FILE"
        echo "INCLUDE_GCC=$INCLUDE_GCC"
        echo "INCLUDE_GIT=$INCLUDE_GIT"
        echo "INCLUDE_GNUPG=$INCLUDE_GNUPG"
        echo "INCLUDE_GPM=$INCLUDE_GPM"
        echo "INCLUDE_GPTFDISK=$INCLUDE_GPTFDISK"
        echo "INCLUDE_HDPARM=$INCLUDE_HDPARM"
        echo "INCLUDE_HTOP=$INCLUDE_HTOP"
        echo "INCLUDE_INDENT=$INCLUDE_INDENT"
        echo "INCLUDE_ISAPNPTOOLS=$INCLUDE_ISAPNPTOOLS"
        echo "INCLUDE_JOE=$INCLUDE_JOE"
        echo "INCLUDE_JQ=$INCLUDE_JQ"
        echo "INCLUDE_LIBTOOL=$INCLUDE_LIBTOOL"
        echo "INCLUDE_LSB_RELEASE_MIN=$INCLUDE_LSB_RELEASE_MIN"
        echo "INCLUDE_LSHW=$INCLUDE_LSHW"
        echo "INCLUDE_LUA=$INCLUDE_LUA"
        echo "INCLUDE_LYNX=$INCLUDE_LYNX"
        echo "INCLUDE_M4=$INCLUDE_M4"
        echo "INCLUDE_MAKE=$INCLUDE_MAKE"
        echo "INCLUDE_MEMTESTER=$INCLUDE_MEMTESTER"
        echo "INCLUDE_MG=$INCLUDE_MG"
        echo "INCLUDE_MICROPYTHON=$INCLUDE_MICROPYTHON"
        echo "INCLUDE_MIDNIGHT_CMDR=$INCLUDE_MIDNIGHT_CMDR"
        echo "INCLUDE_MPG321=$INCLUDE_MPG321"
        echo "INCLUDE_MT_ST=$INCLUDE_MT_ST"
        echo "INCLUDE_MTOOLS=$INCLUDE_MTOOLS"
        echo "INCLUDE_NANO=$INCLUDE_NANO"
        echo "INCLUDE_NASM=$INCLUDE_NASM"
        echo "INCLUDE_NBSDGAMES=$INCLUDE_NBSDGAMES"
        echo "INCLUDE_NCDU=$INCLUDE_NCDU"
        echo "INCLUDE_NETHACK=$INCLUDE_NETHACK"
        echo "INCLUDE_NETHOGS=$INCLUDE_NETHOGS"
        echo "INCLUDE_NTFSPROGS_PLUS=$INCLUDE_NTFSPROGS_PLUS"
        echo "INCLUDE_PATCHELF=$INCLUDE_PATCHELF"
        echo "INCLUDE_PCIUTILS=$INCLUDE_PCIUTILS"
        echo "INCLUDE_PCMCIAUTILS=$INCLUDE_PCMCIAUTILS"
        echo "INCLUDE_PERL=$INCLUDE_PERL"
        echo "INCLUDE_SC_IM=$INCLUDE_SC_IM"
        echo "INCLUDE_SDPARM=$INCLUDE_SDPARM"
        echo "INCLUDE_SETSERIAL=$INCLUDE_SETSERIAL"
        echo "INCLUDE_SHORKGUI=$INCLUDE_SHORKGUI"
        echo "INCLUDE_SHORKSTALL=$INCLUDE_SHORKSTALL"
        echo "INCLUDE_SHORKTAINMENT=$INCLUDE_SHORKTAINMENT"
        echo "INCLUDE_SMARTMONTOOLS=$INCLUDE_SMARTMONTOOLS"
        echo "INCLUDE_STRACE=$INCLUDE_STRACE"
        echo "INCLUDE_SUDO=$INCLUDE_SUDO"
        echo "INCLUDE_SYSFSUTILS=$INCLUDE_SYSFSUTILS"
        echo "INCLUDE_TCC=$INCLUDE_TCC"
        echo "INCLUDE_TCPDUMP=$INCLUDE_TCPDUMP"
        echo "INCLUDE_TILDE=$INCLUDE_TILDE"
        echo "INCLUDE_TN5250=$INCLUDE_TN5250"
        echo "INCLUDE_TNFTP=$INCLUDE_TNFTP"
        echo "INCLUDE_TMUX=$INCLUDE_TMUX"
        echo "INCLUDE_UTIL_LINUX=$INCLUDE_UTIL_LINUX"
        echo "INCLUDE_VIM=$INCLUDE_VIM"
        echo "INCLUDE_XFSPROGS=$INCLUDE_XFSPROGS"
        echo "ENABLE_BTRFS=$ENABLE_BTRFS"
        echo "INCLUDE_CON_FONTS=$INCLUDE_CON_FONTS"
        echo "ENABLE_DMI=$ENABLE_DMI"
        echo "ENABLE_EXFAT=$ENABLE_EXFAT"
        echo "ENABLE_FB=$ENABLE_FB"
        echo "INCLUDE_FREEDOS=$INCLUDE_FREEDOS"
        echo "USE_GRUB=$USE_GRUB"
        echo "ENABLE_HELP_VERBOSE=$ENABLE_HELP_VERBOSE"
        echo "ENABLE_HIGHMEM=$ENABLE_HIGHMEM"
        echo "INCLUDE_KEYMAPS=$INCLUDE_KEYMAPS"
        echo "ENABLE_LOOP=$ENABLE_LOOP"
        echo "ENABLE_MENU=$ENABLE_MENU"
        echo "ENABLE_MOUSE=$ENABLE_MOUSE"
        echo "ENABLE_NO_VDS032=$ENABLE_NO_VDS032"
        echo "ENABLE_NTFS=$ENABLE_NTFS"
        echo "INCLUDE_PCI_IDS=$INCLUDE_PCI_IDS"
        echo "ENABLE_PCMCIA=$ENABLE_PCMCIA"
        echo "ENABLE_PREEMPT_FULL=$ENABLE_PREEMPT_FULL"
        echo "ENABLE_SATA=$ENABLE_SATA"
        echo "ENABLE_SCSI_EXP=$ENABLE_SCSI_EXP"
        echo "ENABLE_SOUND=$ENABLE_SOUND"
        echo "ENABLE_UNICODE_CF=$ENABLE_UNICODE_CF"
        echo "ENABLE_USB=$ENABLE_USB"
        echo "ENABLE_XFS=$ENABLE_XFS"
        echo "ENABLE_ZSWAP=$ENABLE_ZSWAP"
    } > .env

    echo "Your desired SHORK build configuration has been saved to a .env file in the current directory. This configuration will automatically be used when SHORK is next built. If you are using the \"--skip-busybox\" or \"--skip-kernel\" build parameters, you may need to build without them for some changes to take effect."
}

val()
{
    [[ "$1" == true ]] && echo on || echo off
}

val_inv()
{
    [[ "$1" != true ]] && echo on || echo off
}

val_str()
{
    [[ "$1" == "$2" ]] && echo on || echo off
}

set_mini_vars()
{
    # First argument =true bypasses resetting SET_KEYMAP
    if [ -z "$1" ] || [ "$1" = false ]; then
        SET_KEYMAP="qwerty_en_us"
    fi
    # Second argument =true bypasses resetting ENABLE_MULTIUSER_REAL
    if [ -z "$2" ] || [ "$2" = false ]; then
        ENABLE_MULTIUSER_REAL=false
    fi
    # Third argument =true bypasses resetting ENABLE_SMP
    if [ -z "$3" ] || [ "$3" = false ]; then
        ENABLE_SMP=false
    fi
    # Fourth argument =true bypasses resetting ENABLE_DYN_SWAP
    if [ -z "$4" ] || [ "$4" = false ]; then
        ENABLE_DYN_SWAP=false
    fi
    # Fifth argument =true bypasses resetting INCLUDE_FREEDOS
    if [ -z "$5" ] || [ "$5" = false ]; then
        INCLUDE_FREEDOS=false
    fi

    SETUP_DYN_SWAP=false
    ENABLE_NET_ETH=false

    INCLUDE_AUTOCONF=false
    INCLUDE_AUTOMAKE=false
    INCLUDE_BIND9_DNSUTILS=false
    INCLUDE_BTRFS_PROGS=false
    INCLUDE_C3270=false
    INCLUDE_CHRONY=false
    INCLUDE_CSCOPE=false
    INCLUDE_CTAGS=false
    INCLUDE_CTRIS=false
    INCLUDE_CURL=false
    INCLUDE_DIALOG=false
    INCLUDE_DMIDECODE=false
    INCLUDE_DOSEMU2=false
    INCLUDE_DOSFSTOOLS=false
    INCLUDE_DROPBEAR=false
    INCLUDE_E2FSPROGS=false
    INCLUDE_EXFATPROGS=false
    INCLUDE_FDUTILS=false
    INCLUDE_FILE=false
    INCLUDE_GCC=false
    INCLUDE_GIT=false
    INCLUDE_GNUPG=false
    INCLUDE_GPM=false
    INCLUDE_GPTFDISK=false
    INCLUDE_HDPARM=false
    INCLUDE_HTOP=false
    INCLUDE_INDENT=false
    INCLUDE_ISAPNPTOOLS=false
    INCLUDE_JOE=false
    INCLUDE_JQ=false
    INCLUDE_LIBTOOL=false
    INCLUDE_LSB_RELEASE_MIN=false
    INCLUDE_LSHW=false
    INCLUDE_LUA=false
    INCLUDE_LYNX=false
    INCLUDE_M4=false
    INCLUDE_MAKE=false
    INCLUDE_MEMTESTER=false
    INCLUDE_MG=false
    INCLUDE_MICROPYTHON=false
    INCLUDE_MIDNIGHT_CMDR=false
    INCLUDE_MPG321=false
    INCLUDE_MT_ST=false
    INCLUDE_MTOOLS=false
    INCLUDE_NANO=false
    INCLUDE_NASM=false
    INCLUDE_NBSDGAMES=false
    INCLUDE_NCDU=false
    INCLUDE_NETHACK=false
    INCLUDE_NETHOGS=false
    INCLUDE_NTFSPROGS_PLUS=false
    INCLUDE_PATCHELF=false
    INCLUDE_PCIUTILS=false
    INCLUDE_PCMCIAUTILS=false
    INCLUDE_PERL=false
    INCLUDE_SC_IM=false
    INCLUDE_SDPARM=false
    INCLUDE_SETSERIAL=false
    INCLUDE_SHORKGUI=false
    INCLUDE_SHORKSTALL=false
    INCLUDE_SHORKTAINMENT=false
    INCLUDE_SMARTMONTOOLS=false
    INCLUDE_STRACE=false
    INCLUDE_SUDO=false
    INCLUDE_SYSFSUTILS=false
    INCLUDE_TCC=false
    INCLUDE_TCPDUMP=false
    INCLUDE_TILDE=false
    INCLUDE_TN5250=false
    INCLUDE_TNFTP=false
    INCLUDE_TMUX=false
    INCLUDE_UTIL_LINUX=false
    INCLUDE_VIM=false
    INCLUDE_XFSPROGS=false

    ENABLE_BTRFS=false
    ENABLE_CDROM=false
    INCLUDE_CON_FONTS=false
    ENABLE_DMI=false
    ENABLE_EXFAT=false
    ENABLE_FB=false
    USE_GRUB=false
    ENABLE_HELP_VERBOSE=false
    ENABLE_HIGHMEM=false
    INCLUDE_KEYMAPS=false
    ENABLE_LOOP=false
    ENABLE_MENU=false
    ENABLE_MOUSE=false
    ENABLE_NO_VDS032=true
    ENABLE_NTFS=false
    INCLUDE_PCI_IDS=false
    ENABLE_PCMCIA=false
    ENABLE_PREEMPT_FULL=false
    ENABLE_SATA=false
    ENABLE_SCSI_EXP=false
    ENABLE_SOUND=false
    ENABLE_UNICODE_CF=false
    ENABLE_USB=false
    ENABLE_XFS=false
    ENABLE_ZSWAP=false
}

set_terminal_vars()
{
    set_mini_vars true true true true true

    SETUP_DYN_SWAP=true
    ENABLE_NET_ETH=true

    INCLUDE_CHRONY=true
    INCLUDE_CURL=true
    INCLUDE_DMIDECODE=true
    INCLUDE_DROPBEAR=true
    INCLUDE_GPM=true
    INCLUDE_HDPARM=true
    INCLUDE_ISAPNPTOOLS=true
    INCLUDE_LSB_RELEASE_MIN=true
    INCLUDE_MEMTESTER=true
    INCLUDE_MTOOLS=true
    INCLUDE_PCIUTILS=true
    INCLUDE_PCMCIAUTILS=true
    INCLUDE_SDPARM=true
    INCLUDE_SETSERIAL=true
    INCLUDE_TMUX=true
    INCLUDE_TN5250=true
    INCLUDE_TNFTP=true
    INCLUDE_SYSFSUTILS=true

    ENABLE_CDROM=true
    INCLUDE_CON_FONTS=true
    ENABLE_FB=true
    ENABLE_HELP_VERBOSE=true
    INCLUDE_KEYMAPS=true
    ENABLE_LOOP=true
    ENABLE_MENU=true
    ENABLE_MOUSE=true
    INCLUDE_PCI_IDS=true
    ENABLE_PCMCIA=true
    ENABLE_PREEMPT_FULL=true
    ENABLE_UNICODE_CF=true
    ENABLE_ZSWAP=true
}

set_writer_vars()
{
    set_mini_vars true true true true true

    SETUP_DYN_SWAP=true

    INCLUDE_DMIDECODE=true
    INCLUDE_HDPARM=true
    INCLUDE_HTOP=true
    INCLUDE_ISAPNPTOOLS=true
    INCLUDE_GPM=true
    INCLUDE_JOE=true
    INCLUDE_LSB_RELEASE_MIN=true
    INCLUDE_MEMTESTER=true
    INCLUDE_MG=true
    INCLUDE_MTOOLS=true
    INCLUDE_NANO=true
    INCLUDE_NCDU=true
    INCLUDE_PCIUTILS=true
    INCLUDE_SC_IM=true
    INCLUDE_SDPARM=true
    INCLUDE_SETSERIAL=true
    INCLUDE_TILDE=true
    INCLUDE_TMUX=true
    INCLUDE_VIM=true
    INCLUDE_SYSFSUTILS=true

    ENABLE_CDROM=true
    INCLUDE_CON_FONTS=true
    ENABLE_FB=true
    ENABLE_HELP_VERBOSE=true
    INCLUDE_KEYMAPS=true
    ENABLE_MENU=true
    ENABLE_MOUSE=true
    INCLUDE_PCI_IDS=true
    ENABLE_PREEMPT_FULL=true
    ENABLE_UNICODE_CF=true
    ENABLE_ZSWAP=true
}

set_default_vars()
{
    set_mini_vars true true true true true

    SETUP_DYN_SWAP=true
    ENABLE_NET_ETH=true

    INCLUDE_CHRONY=true
    INCLUDE_CTRIS=true
    INCLUDE_CURL=true
    INCLUDE_DIALOG=true
    INCLUDE_DMIDECODE=true
    INCLUDE_DOSFSTOOLS=true
    INCLUDE_DROPBEAR=true
    INCLUDE_E2FSPROGS=true
    INCLUDE_EXFATPROGS=true
    INCLUDE_FDUTILS=true
    INCLUDE_FILE=true
    INCLUDE_GIT=true
    INCLUDE_GPM=true
    INCLUDE_HDPARM=true
    INCLUDE_HTOP=true
    INCLUDE_ISAPNPTOOLS=true
    INCLUDE_LSB_RELEASE_MIN=true
    INCLUDE_LUA=true
    INCLUDE_LYNX=true
    INCLUDE_MEMTESTER=true
    INCLUDE_MG=true
    INCLUDE_MICROPYTHON=true
    INCLUDE_MT_ST=true
    INCLUDE_MTOOLS=true
    INCLUDE_NANO=true
    INCLUDE_NBSDGAMES=true
    INCLUDE_NCDU=true
    INCLUDE_NETHACK=true
    INCLUDE_NETHOGS=true
    INCLUDE_NTFSPROGS_PLUS=true
    INCLUDE_PCIUTILS=true
    INCLUDE_PCMCIAUTILS=true
    INCLUDE_SC_IM=true
    INCLUDE_SDPARM=true
    INCLUDE_SETSERIAL=true
    INCLUDE_SHORKTAINMENT=true
    INCLUDE_SMARTMONTOOLS=true
    INCLUDE_STRACE=true
    INCLUDE_SYSFSUTILS=true
    INCLUDE_TCC=true
    INCLUDE_TNFTP=true
    INCLUDE_TMUX=true
    INCLUDE_UTIL_LINUX=true

    ENABLE_CDROM=true
    INCLUDE_CON_FONTS=true
    ENABLE_DMI=true
    ENABLE_EXFAT=true
    ENABLE_FB=true
    ENABLE_HELP_VERBOSE=true
    INCLUDE_KEYMAPS=true
    ENABLE_LOOP=true
    ENABLE_MENU=true
    ENABLE_MOUSE=true
    ENABLE_NTFS=true
    INCLUDE_PCI_IDS=true
    ENABLE_PCMCIA=true
    ENABLE_PREEMPT_FULL=true
    ENABLE_SCSI_EXP=true
    ENABLE_UNICODE_CF=true
    ENABLE_ZSWAP=true
}

set_offline_vars()
{
    set_default_vars

    ENABLE_NET_ETH=false

    INCLUDE_CURL=false
    INCLUDE_DROPBEAR=false
    INCLUDE_GIT=false
    INCLUDE_LYNX=false
    INCLUDE_NETHOGS=false
    INCLUDE_TN5250=false
    INCLUDE_TNFTP=false
}

set_plus_vars()
{
    set_default_vars

    INCLUDE_AUTOCONF=true
    INCLUDE_AUTOMAKE=true
    INCLUDE_BIND9_DNSUTILS=true
    INCLUDE_BTRFS_PROGS=true
    INCLUDE_C3270=true
    INCLUDE_CSCOPE=true
    INCLUDE_CTAGS=true
    INCLUDE_CURL=true
    INCLUDE_DOSEMU2=true
    INCLUDE_GCC=true
    INCLUDE_GNUPG=true
    INCLUDE_GPTFDISK=true
    INCLUDE_INDENT=true
    INCLUDE_JOE=true
    INCLUDE_JQ=true
    INCLUDE_LIBTOOL=true
    INCLUDE_LSHW=true
    INCLUDE_M4=true
    INCLUDE_MAKE=true
    INCLUDE_MIDNIGHT_CMDR=true
    INCLUDE_MPG321=true
    INCLUDE_NASM=true
    INCLUDE_PATCHELF=true
    INCLUDE_PERL=true
    INCLUDE_TCPDUMP=true
    INCLUDE_TILDE=true
    INCLUDE_TN5250=true
    INCLUDE_VIM=true
    INCLUDE_XFSPROGS=true

    ENABLE_BTRFS=true
    ENABLE_SOUND=true
    ENABLE_XFS=true
}

set_max_vars()
{
    set_plus_vars

    INCLUDE_SHORKGUI=true

    ENABLE_HIGHMEM=true
    ENABLE_SATA=true
    ENABLE_SMP=true
    ENABLE_USB=true
}

set_custom_vars()
{
    SETUP_DYN_SWAP=true
    INCLUDE_KEYMAPS=true
}

set_disc_vars()
{
    set_mini_vars

    ENABLE_CDROM=true

    INCLUDE_BTRFS_PROGS=true
    INCLUDE_DMIDECODE=true
    INCLUDE_DOSFSTOOLS=true
    INCLUDE_E2FSPROGS=true
    INCLUDE_EXFATPROGS=true
    INCLUDE_FDUTILS=true
    INCLUDE_FILE=true
    INCLUDE_GPTFDISK=true
    INCLUDE_HDPARM=true
    INCLUDE_ISAPNPTOOLS=true
    INCLUDE_LSHW=true
    INCLUDE_MEMTESTER=true
    INCLUDE_MTOOLS=true
    INCLUDE_NCDU=true
    INCLUDE_NTFSPROGS_PLUS=true
    INCLUDE_PCIUTILS=true
    INCLUDE_SDPARM=true
    INCLUDE_SETSERIAL=true
    INCLUDE_SHORKTAINMENT=true
    INCLUDE_SMARTMONTOOLS=true
    INCLUDE_STRACE=true
    INCLUDE_SYSFSUTILS=true
    INCLUDE_UTIL_LINUX=true
    INCLUDE_XFSPROGS=true

    ENABLE_BTRFS=true
    ENABLE_EXFAT=true
    INCLUDE_PCI_IDS=true
    ENABLE_NTFS=true
    ENABLE_XFS=true
}

set_diskette_vars()
{
    set_mini_vars
}



BUNDLED_SOFTWARE=(
    # Name [0]
    #   Title [+1]
    #   Size [+2]
    #   Commands [+3]
    #   More info [+4]
    #   Req. RAM [+5]
    #   Responsible var [+6]
    #   Needs net [+7]
    #   Incl. w/ multiuser [+8]

    "bind9-dnsutils"
        "DNS query & update tools"
        "48MiB"
        "arpaname, delv, dig, host, mdig, nslookup, nsupdate"
        "Including this will replace BusyBox's nslookup implementation."
        "20MiB (ideal)/16MiB + 4MiB swap"
        "INCLUDE_BIND9_DNSUTILS"
        "true"
        "always"

    "btrfs-progs"
        "Btrfs filesystem utilities"
        "6.3MiB"
        "(e.g.) btrfs, btrfs-convert, btrfs-image, btrfstune, fsck.btrfs, mkfs.btrfs"
        ""
        "24MiB (ideal)/16MiB + 8MiB swap"
        "INCLUDE_BTRFS_PROGS"
        "false"
        "always"

    "c3270"
        "3270 emulator (WIP)"
        "1.8MiB"
        "c3270"
        "This feature requires further testing. It may/may not work fine."
        "10MiB"
        "INCLUDE_C3270"
        "false"
        "always"

    "chrony"
        "*NTP daemon and interface"
        "0.7MiB"
        "chronyc, chronyd"
        ""
        "12MiB"
        "INCLUDE_CHRONY"
        "true"
        "always"

    "cscope"
        "C/C++ code browser"
        "1MiB"
        "cscope"
        ""
        "10MiB"
        "INCLUDE_CSCOPE"
        "false"
        "always"

    "ctags"
        "Source code object indexing"
        "1.5MiB"
        "ctags, readtags"
        ""
        "10MiB"
        "INCLUDE_CTAGS"
        "false"
        "always"

    "ctris"
        "*Tetris clone"
        "0.6MiB"
        "ctris"
        ""
        "10MiB"
        "INCLUDE_CTRIS"
        "false"
        "always"

    "curl"
        "HTTP client & transfer utility"
        "8MiB"
        "curl"
        ""
        "12MiB"
        "INCLUDE_CURL"
        "true"
        "always"

    "dialog"
        "*Shell script TUI widgets"
        "0.5MiB"
        "dialog"
        ""
        "10MiB"
        "INCLUDE_DIALOG"
        "false"
        "always"

    "dmidecode"
        "*DMI/SMBIOS table decoder"
        "0.2MiB"
        "biosdecode, dmidecode, ownership, vpddecode"
        ""
        "8MiB"
        "INCLUDE_DMIDECODE"
        "false"
        "always"

    "dosemu2"
        "DOS emulation (WIP)"
        "4.1MiB"
        "dosemu"
        "This feature is a work-in-progress and is considered experimental - expect quirks and incompleteness. It is presently only suitable for text-mode operations."
        "20MiB (ideal)/16MiB + 4MiB swap"
        "INCLUDE_DOSEMU2"
        "false"
        "always"

    "dosfstools"
        "*FAT12/16/32 filesystem utilities"
        "0.8MiB"
        "(e.g.) dosfsck, mkdosfs"
        "Including this will replace BusyBox's mkdosfs implementation."
        "10MiB"
        "INCLUDE_DOSFSTOOLS"
        "false"
        "always"

    "dropbear"
        "*SCP & SSH client"
        "0.4MiB"
        "scp, ssh"
        ""
        "12MiB"
        "INCLUDE_DROPBEAR"
        "true"
        "never"

    "dropbear"
        "*SCP & SSH client + SSH daemon"
        "1.1MiB"
        "scp, ssh, sshd"
        ""
        "12MiB"
        "INCLUDE_DROPBEAR"
        "true"
        "only"

    "e2fsprogs"
        "*ext2/3/4 filesystem utilities"
        "4MiB"
        "(e.g.) blkid, chattr, fsck, lsattr, mke2fs, resize2fs, tune2fs, uuidgen"
        "Including this will replace BusyBox's blkid, chattr, fsck, lsattr, mke2fs, tune2fs and uuidgen implementations."
        "10MiB"
        "INCLUDE_E2FSPROGS"
        "false"
        "always"

    "exfatprogs"
        "*exFAT filesystem utilities"
        "0.8MiB"
        "(e.g.) chdosattr, exfatlabel, fsck.exfat, lsdosattr, mkfs.exfat, tune.exfat"
        ""
        "10MiB"
        "INCLUDE_EXFATPROGS"
        "false"
        "always"

    "fdutils"
        "*Floppy drive utilities"
        "0.6MiB"
        "(e.g.) fdmount, floppycontrol, setfdprm, superformat, xdfcopy, xdfformat"
        "These utilities only work on FDC-based (legacy) floppy drives, not LS-120 or USB-based drives."
        "8MiB"
        "INCLUDE_FDUTILS"
        "false"
        "always"

    "file"
        "*File type identification"
        "10MiB"
        "file"
        ""
        "16MiB"
        "INCLUDE_FILE"
        "false"
        "always"

    "gcc"
        "GCC + binutils + musl (WIP)"
        "215MiB"
        "(e.g.) ar, as, gcc, g++, gfortran, gprof, ld, nm, objdump, ranlib, readelf, strings, strip"
        "This feature requires further optimisation. It should be usable for now, but perhaps not running as well as it could be. Including this will replace BusyBox's ar and strings implementations."
        "32MiB (ideal)/24MiB + 8MiB swap/16MiB + 16MiB swap"
        "INCLUDE_GCC"
        "false"
        "always"

    "git"
        "*Source control client"
        "19MiB"
        "git"
        ""
        "24MiB (ideal)/16MiB + 8MiB swap"
        "INCLUDE_GIT"
        "true"
        "always"

    "gnu-autoconf"
        "Configure script generator (WIP)"
        "2.1MiB"
        "autoconf, autoreconf"
        "This feature requires further optimisation. It should be usable for now, but perhaps not running as well as it could be."
        "32MiB (ideal)/24MiB + 8MiB swap/16MiB + 16MiB swap"
        "INCLUDE_AUTOCONF"
        "false"
        "always"

    "gnu-automake"
        "Makefile.in generator (WIP)"
        "1.6MiB"
        "aclocal, automake"
        "This feature requires further optimisation. It should be usable for now, but perhaps not running as well as it could be."
        "32MiB (ideal)/24MiB + 8MiB swap/16MiB + 16MiB swap"
        "INCLUDE_AUTOMAKE"
        "false"
        "always"

    "gnu-indent"
        "C code formatter"
        "0.1MiB"
        "indent"
        ""
        "10MiB"
        "INCLUDE_INDENT"
        "false"
        "always"

    "gnu-libtool"
        "Portable shared library build helper (WIP)"
        "2.4MiB"
        "libtool, libtoolize"
        "This feature requires further optimisation. It should be usable for now, but perhaps not running as well as it could be."
        "32MiB (ideal)/24MiB + 8MiB swap/16MiB + 16MiB swap"
        "INCLUDE_LIBTOOL"
        "false"
        "always"

    "gnu-m4"
        "General-purpose macro processor"
        "0.4MiB"
        "m4"
        ""
        "10MiB"
        "INCLUDE_M4"
        "false"
        "always"

    "gnu-make"
        "Build automation tool"
        "0.3MiB"
        "make"
        ""
        "32MiB (ideal)/24MiB + 8MiB swap/16MiB + 16MiB swap"
        "INCLUDE_MAKE"
        "false"
        "always"

    "gnu-midnight-cmdr"
        "Norton Commander-style file manager"
        "9MiB"
        "mc, mcdiff, mcedit, mcview"
        ""
        "20MiB (ideal)/16MiB + 4MiB swap"
        "INCLUDE_MIDNIGHT_CMDR"
        "true"
        "always"

    "gnu-mtools"
        "*MS-DOS/FAT disk access without mounting"
        "0.4MiB"
        "(e.g.) mcopy, mdir, mformat, mlabel, mpartition, mtype"
        ""
        "8MiB"
        "INCLUDE_MTOOLS"
        "false"
        "always"
    
    "gnu-nano"
        "*Pico-style text editor"
        "0.8MiB"
        "nano"
        ""
        "10MiB"
        "INCLUDE_NANO"
        "false"
        "always"

    "gnupg"
        "OpenPGP-compliant encryption & signing"
        "25MiB"
        "(e.g.) gpg, gpg-agent, gpgconf, kbxutil, pinentry, watchgnupg"
        ""
        "12MiB"
        "INCLUDE_GNUPG"
        "false"
        "always"

    "gpm"
        "*Virtual console mouse"
        "0.6MiB"
        "gpm"
        ""
        "10MiB"
        "INCLUDE_GPM"
        "false"
        "always"

    "gptfdisk"
        "GPT disk partitioning tools"
        "3.2MiB"
        "cgdisk, fixparts, gdisk, sgdisk"
        ""
        "12MiB"
        "INCLUDE_GPTFDISK"
        "false"
        "always"

    "hdparm"
        "*ATA drive parameter get/set"
        "0.1MiB"
        "hdparm"
        ""
        "10MiB"
        "INCLUDE_HDPARM"
        "false"
        "always"

    "htop"
        "*Interactive process viewer"
        "0.6MiB"
        "htop"
        ""
        "10MiB"
        "INCLUDE_HTOP"
        "false"
        "always"

    "isapnptools"
        "*ISA PnP utilities"
        "0.2MiB"
        "isapnp, pnpdump"
        ""
        "10MiB"
        "INCLUDE_ISAPNPTOOLS"
        "false"
        "always"

    "joe"
        "WordStar & Emacs-blend text editor"
        "1.9MiB"
        "joe"
        ""
        "16MiB (ideal)/12MiB + 4MiB swap"
        "INCLUDE_JOE"
        "false"
        "always"

    "jq"
        "Command-line JSON processor"
        "0.9MiB"
        "jq"
        ""
        "10MiB"
        "INCLUDE_JQ"
        "false"
        "always"

    "lsb-release-min"
        "*LSB/distribution info reporter"
        "0.03MiB"
        "lsb_release"
        ""
        "10MiB"
        "INCLUDE_LSB_RELEASE_MIN"
        "false"
        "always"

    "lshw"
        "Hardware configuration reporter"
        "1.5MiB"
        "lshw"
        ""
        "8MiB"
        "INCLUDE_LSHW"
        "false"
        "always"

    "lua"
        "*Embedded scripting & extensions language"
        "0.4MiB"
        "lua"
        ""
        "10MiB"
        "INCLUDE_LUA"
        "false"
        "always"

    "lynx"
        "*Terminal web browser"
        "7.3MiB"
        "lynx"
        ""
        "16MiB (ideal)/12MiB + 4MiB swap"
        "INCLUDE_LYNX"
        "true"
        "always"

    "memtester"
        "*Userspace memory subsystem fault tester"
        "0.05MiB"
        "memtester"
        ""
        "10MiB"
        "INCLUDE_MEMTESTER"
        "false"
        "always"

    "mg"
        "*Emacs-style text editor"
        "0.4MiB"
        "mg"
        ""
        "10MiB"
        "INCLUDE_MG"
        "false"
        "always"

    "micropython"
        "*Python 3.4-syntax intepreter"
        "0.7MiB"
        "micropython"
        ""
        "10MiB"
        "INCLUDE_MICROPYTHON"
        "false"
        "always"

    "mpg321"
        "MP3 player (WIP)"
        "0.4MiB"
        "mpg321"
        "This feature requires further optimisation. It should be usable for now, but perhaps not running as well as it could be."
        "16MiB"
        "INCLUDE_MPG321"
        "false"
        "always"

    "mt-st"
        "*Tape drive tools"
        "0.2MiB"
        "mt, stinit"
        ""
        "10MiB"
        "INCLUDE_MT_ST"
        "false"
        "always"

    "nasm"
        "Portable x86 assembler & disassembler"
        "2.5MiB"
        "nasm, ndisasm"
        ""
        "12MiB"
        "INCLUDE_NASM"
        "false"
        "always"

    "nbsdgames"
        "*Terminal games pack"
        "8MiB"
        "nbsdgames"
        ""
        "12MiB"
        "INCLUDE_NBSDGAMES"
        "false"
        "always"

    "ncdu"
        "*Disk usage analyser"
        "0.4MiB"
        "ncdu"
        ""
        "12MiB"
        "INCLUDE_NCDU"
        "false"
        "always"

    "nethack"
        "*Dungeon exploration game"
        "4MiB"
        "nethack"
        ""
        "12MiB"
        "INCLUDE_NETHACK"
        "false"
        "always"

    "nethogs"
        "*Per-process network bandwidth monitor"
        "1.6MiB"
        "nethogs"
        ""
        "12MiB"
        "INCLUDE_NETHOGS"
        "true"
        "always"

    "ntfsprogs-plus"
        "*NTFS filesystem utilities"
        "1.7MiB"
        "(e.g.) mkntfs, ntfsck, ntfsclone, ntfslabel, ntfsresize"
        ""
        "10MiB"
        "INCLUDE_NTFSPROGS_PLUS"
        "false"
        "always"

    "patchelf"
        "*ELF binary patching"
        "0.9MiB"
        "patchelf"
        ""
        "12MiB"
        "INCLUDE_PATCHELF"
        "false"
        "always"

    "pciutils"
        "*PCI utilities"
        "1.9MiB"
        "lspci, setpci, update-pciids"
        "Including this will replace BusyBox's lspci implementation."
        "12MiB"
        "INCLUDE_PCIUTILS"
        "false"
        "always"

    "pcmciautils"
        "*PCMCIA utilities"
        "0.2MiB"
        "lspcmcia, pccardctl"
        ""
        "12MiB"
        "INCLUDE_PCMCIAUTILS"
        "false"
        "always"

    "perl"
        "General-purpose scripting language"
        "40.3MiB"
        "perl"
        ""
        "24MiB (ideal)/16MiB + 8MiB swap"
        "INCLUDE_PERL"
        "false"
        "always"

    "sc-im"
        "*Terminal spreadsheet editor"
        "2.8MiB"
        "sc-im"
        ""
        "12MiB"
        "INCLUDE_SC_IM"
        "false"
        "always"

    "sdparm"
        "*SCSI drive parameter get/set"
        "0.3MiB"
        "sas_disk_blink, scsi_ch_swp, sdparm"
        ""
        "8MiB"
        "INCLUDE_SDPARM"
        "false"
        "always"

    "setserial"
        "*Serial port configuration get/set"
        "0.07MiB"
        "setserial"
        ""
        "8MiB"
        "INCLUDE_SETSERIAL"
        "false"
        "always"

    "shorkgui"
        "SHORKGUI (WIP)"
        "22.7MiB"
        "oneko, shorkgui, st, twm, xcalc, xclock, xeyes, Xfbdev, xli, xload, xset, Xvesa"
        "This feature is a work-in-progress and is considered experimental - expect quirks and incompleteness."
        "24MiB (ideal)/16MiB + 8MiB swap"
        "INCLUDE_SHORKGUI"
        "false"
        "always"

    "shorktainment"
        "*SHORK Entertainment"
        "0.5MiB"
        "shorklocomotive, shorkmatrix, shorkmines, shorksay"
        ""
        "10MiB"
        "INCLUDE_SHORKTAINMENT"
        "false"
        "always"

    "smartmontools"
        "*SMART drive health monitoring"
        "2.1MiB"
        "smartctl, smartd"
        ""
        "10MiB"
        "INCLUDE_SMARTMONTOOLS"
        "false"
        "always"

    "strace"
        "*System calls & signals tracer"
        "1.1MiB"
        "strace"
        ""
        "10MiB"
        "INCLUDE_STRACE"
        "false"
        "always"

    "sysfsutils"
        "*sysfs device & driver query tool"
        "0.2MiB"
        "systool"
        ""
        "8MiB"
        "INCLUDE_SYSFSUTILS"
        "false"
        "always"

    "tcc"
        "*Tiny C Compiler + musl"
        "4MiB"
        "tcc"
        ""
        "12MiB"
        "INCLUDE_TCC"
        "false"
        "always"

    "tcpdump"
        "Packet analyzer"
        "5MiB"
        "tcpdump"
        ""
        "12MiB"
        "INCLUDE_TCPDUMP"
        "true"
        "always"

    "tilde"
        "GUI-like text editor"
        "3.6MiB"
        "tilde"
        ""
        "12MiB"
        "INCLUDE_TILDE"
        "false"
        "always"

    "tmux"
        "*Terminal multiplexer"
        "1.7MiB"
        "tmux"
        ""
        "12MiB"
        "INCLUDE_TMUX"
        "false"
        "always"

    "tn5250"
        "TCP/IP 5250 emulator (WIP)"
        "6.4MiB"
        "tn5250"
        "This feature requires further testing. It may/may not work fine."
        "12MiB"
        "INCLUDE_TN5250"
        "true"
        "always"

    "tnftp"
        "*FTP client"
        "0.3MiB"
        "ftp"
        ""
        "12MiB"
        "INCLUDE_TNFTP"
        "true"
        "always"

    "util-linux"
        "*Extra Linux utilities"
        "4MiB"
        "cfdisk, fdisk, findmnt, lscpu, partx, sfdisk, whereis"
        "Including this will replace BusyBox's fdisk implementation."
        "10MiB"
        "INCLUDE_UTIL_LINUX"
        "false"
        "always"

    "vim"
        "Vi IMproved text editor (WIP)"
        "24.2MiB"
        "ex, view, rvim, rview, vim, vimdiff, vimtutor, xxd"
        "This feature requires further optimisation. It should be usable for now, but perhaps not running as well as it could be. Including this will replace BusyBox's xxd implementation."
        "32MiB (ideal)/24MiB + 8MiB swap/16MiB + 16MiB swap"
        "INCLUDE_VIM"
        "false"
        "always"

    "xfsprogs"
        "XFS filesystem utilities"
        "5.7MiB"
        "(e.g.) fsck.xfs, mkfs.xfs, xfs_admin, xfs_info, xfs_quota, xfs_repair"
        ""
        "24MiB (ideal)/16MiB + 8MiB swap"
        "INCLUDE_XFSPROGS"
        "false"
        "always"
)

OPTIONS=(
    # Name [0]
    #   Title [+1]
    #   Size [+2]
    #   Commands [+3]
    #   More info [+4]
    #   Req. RAM [+5]
    #   Responsible var [+6]

    "cdrom"
        "*Kernel-level CD-ROM & DVD-ROM support"
        "52KiB"
        ""
        "Allows SHORK to recognise and mount PATA and SCSI optical drives."
        ""
        "ENABLE_CDROM"

    "con-fonts"
        "*Console fonts pack"
        "634KiB"
        ""
        "Includes a selection of PC Screen Font (PSF) console fonts for supporting various character sets and for decoration."
        ""
        "INCLUDE_CON_FONTS"

    "dmi"
        "*Kernel-level DMI support"
        "12KiB"
        ""
        "Allows the kernel to scan DMI/SMBIOS tables at boot and expose them via sysfs (/sys/class/dmi/id/*)."
        ""
        "ENABLE_DMI"

    "fb"
        "*†vesafb & vga16fb framebuffer support"
        "957KiB"
        "fbset, fbslash"
        "Adds the vesafb and vga16fb framebuffers, which when activated, can be used by SHORKGUI's X server and allows other applications to perform per-pixel read/write. SHORKSET will also be able to offer VBE resolutions and other framebuffer-specific settings."
        "24MiB (ideal)/16MiB + 8MiB swap"
        "ENABLE_FB"

    "fs-btrfs"
        "†Kernel-level Btrfs filesystem support"
        "634KiB"
        ""
        "Allows SHORK to recognise and mount Btrfs filesystems. Userspace utilities that create or modify Btrfs filesystems should generally operate without this."
        "24MiB (ideal)/16MiB + 8MiB swap"
        "ENABLE_BTRFS"

    "fs-exfat"
        "*Kernel-level exFAT filesystem support"
        "28KiB"
        ""
        "Allows SHORK to recognise and mount exFAT filesystems. Userspace utilities that create or modify exFAT filesystems should generally operate without this."
        ""
        "ENABLE_EXFAT"

    "fs-ntfs"
        "*Kernel-level NTFS filesystem support"
        "112KiB"
        ""
        "Allows SHORK to recognise and mount NTFS filesystems. Userspace utilities that create or modify NTFS filesystems should generally operate without this."
        ""
        "ENABLE_NTFS"

    "fs-xfs"
        "†Kernel-level XFS filesystem support"
        "408KiB"
        ""
        "Allows SHORK to recognise and mount XFS filesystems Userspace utilities that create or modify XFS filesystems should generally operate without this."
        "24MiB (ideal)/16MiB + 8MiB swap"
        "ENABLE_XFS"

    "grub"
        "GRUB 2.x instead of EXTLINUX"
        "12MiB"
        ""
        ""
        ""
        "USE_GRUB"

    "help-verbose"
        "*BusyBox verbose --help"
        "44KiB"
        ""
        "Makes BusyBox utilities' --help output provide more details."
        ""
        "ENABLE_HELP_VERBOSE"

    "highmem"
        "†Kernel-level high memory support"
        "44KiB"
        ""
        "Allows SHORK to address more than 875MiB RAM. This option is provided in case you try SHORK on more modern systems, but it should ideally be disabled for actual 486 and 586 deployments."
        "24MiB (ideal)/16MiB + 8MiB swap"
        "ENABLE_HIGHMEM"

    "loop"
        "*Kernel-level loopback device support"
        "8KiB"
        "losetup"
        "Allows SHORK to mount files as if they were real discs/disks, with eight devices (/dev/loop0 to /dev/loop7) precreated at boot."
        ""
        "ENABLE_LOOP"

    "menu"
        "*Menu-based bootloader"
        "500KiB"
        ""
        "Provides a menu-based bootloader that waits 10 seconds for user input instead of an unattended one. By default, this provides the option to also boot SHORK in a debug/verbose mode."
        ""
        "ENABLE_MENU"

    "mouse"
        "*Kernel-level mouse support"
        "33KiB"
        ""
        "Allows the use of a mouse. This is required if you intend to use gpm and/or SHORKGUI."
        ""
        "ENABLE_MOUSE"

    "no-vdso32"
        "*Disable 32-bit vDSO & SEP usage"
        ""
        ""
        "Adds vdso32=0 to the kernel command line to prevent a kernel panic with Intel Pentium Pro and Socket 8 Pentium II OverDrive. Disabling this may provide a marginal performance gain with Intel Pentium II or newer, but it's otherwise fine to keep enabled."
        ""
        "ENABLE_NO_VDS032"

    "pci.ids"
        "*PCI IDs database"
        "0.1/1.4MiB"
        ""
        "Includes a PCI vendor:device ID database. If pciutils is included, the full ~1.4MiB database will be included so that lspci can identify PCI/PCIe devices in general. Otherwise, a graphics card-only ~0.1MiB database is included just for SHORKFETCH's \"GPU\" field."
        ""
        "INCLUDE_PCI_IDS"

    "pcmcia"
        "*Kernel-level PCMCIA support"
        "155KiB"
        ""
        "Allows SHORK to see PC Card and CardBus devices, and provides Linux modules/drivers for various PCMCIA bridges and networking cards (if Ethernet networking support is enabled)."
        ""
        "ENABLE_PCMCIA"

    "preempt-full"
        "*Full kernel preemption model"
        "48KiB"
        ""
        "Gives the kernel a full preemption model instead of none. This can improve responsiveness and prevent stalls under load, though not strictly required if you want to a little extra space and memory headroom."
        ""
        "ENABLE_PREEMPT_FULL"

    "sata"
        "†Kernel-level AHCI SATA support"
        "37KiB"
        ""
        "Allows SHORK to recognise SATA controllers in AHCI mode. This option is provided in case you try SHORK on more modern systems, but it should ideally be disabled for actual 486 and 586 deployments."
        "24MiB (ideal)/16MiB + 8MiB swap"
        "ENABLE_SATA"

    "scsi-exp"
        "*Kernel-level SCSI media changer & tape drive support"
        "22KiB"
        ""
        "Allows SHORK to see SCSI media changers and tape drives. This is needed if you include mt-st."
        ""
        "ENABLE_SCSI_EXP"

    "sound"
        "Kernel-level sound support"
        "398KiB"
        ""
        "Enables sound through ALSA with OSS compatibility, and provides Linux modules/drivers for various ISA and PCI sound cards."
        ""
        "ENABLE_SOUND"

    "unicode-cf"
        "*Kernel-level Unicode casefolding support"
        "28KiB"
        ""
        "Allows support for case-insensitive UTF-8 filenames on filesystems that support it."
        ""
        "ENABLE_UNICODE_CF"

    "usb"
        "Kernel-level USB & HID support & lsusb"
        "234KiB"
        "lsusb"
        "Allows SHORK to see USB devices, use HID peripherals, and mount USB storage. This option is provided in case you try SHORK on more modern systems, but it should ideally be disabled for most 486 and 586 deployments unless you have a machine new enough to have onboard USB or a PCI USB card."
        ""
        "ENABLE_USB"

    "zswap"
        "*Kernel-level zswap support"
        "18KiB"
        ""
        "Allows memory pages to be compressed into a pool in RAM rather than immediately swapped to disk, reducing disk access from swapping but costing CPU time for compression/decompression. Enable or disable this to go easier on the disk or CPU, respectively."
        ""
        "ENABLE_ZSWAP"
)

filter_bundled()
{  
    local i
    BUNDLED_FILTERED=()

    for (( i = 0; i < ${#BUNDLED_SOFTWARE[@]}; i += 9 )); do
        local NAME="${BUNDLED_SOFTWARE[i]}"
        local TITLE="${BUNDLED_SOFTWARE[i+1]}"
        local SIZE="${BUNDLED_SOFTWARE[i+2]}"
        local VAR="${BUNDLED_SOFTWARE[i+6]}"
        local NEEDS_NET="${BUNDLED_SOFTWARE[i+7]}"
        local INCL_MUSER="${BUNDLED_SOFTWARE[i+8]}"
        local VAL
        VAL="$(val "${!VAR:-}")"

        # Exclude NEEDS_NET=true when ENABLE_NET_ETH=false
        if [ "$ENABLE_NET_ETH" = false ] &&
            [ "$NEEDS_NET" = "true" ]; then
            continue
        fi

        # Exclude INCL_MUSER=never when ENABLE_MULTIUSER_REAL=true
        if [ "$ENABLE_MULTIUSER_REAL" = true ] &&
            [ "$INCL_MUSER" = "never" ]; then
            continue
        fi

        # Exclude INCL_MUSER=only when ENABLE_MULTIUSER_REAL=false
        if [ "$ENABLE_MULTIUSER_REAL" = false ] &&
            [ "$INCL_MUSER" = "only" ]; then
            continue
        fi

        BUNDLED_FILTERED+=( "$NAME" "$TITLE ($SIZE)" "$VAL" )
    done
}

filter_options()
{  
    local i
    OPTIONS_FILTERED=()

    for (( i = 0; i < ${#OPTIONS[@]}; i += 7 )); do
        local NAME="${OPTIONS[i]}"
        local TITLE="${OPTIONS[i+1]}"
        local SIZE="${OPTIONS[i+2]}"
        local VAR="${OPTIONS[i+6]}"
        local VAL
        VAL="$(val "${!VAR:-}")"
        OPTIONS_FILTERED+=( "$NAME" "$TITLE${SIZE:+ ($SIZE)}" "$VAL" )
    done
}

# Enables prerequisites for selected bundled software
set_bundled_prereqs()
{
    # Presently handled by an advisory instead:
    #if [ "$INCLUDE_EXFATPROGS" = true ]; then
    #    ENABLE_EXFAT=true
    #fi
    if [ "$INCLUDE_GPM" = true ]; then
        ENABLE_MOUSE=true
    fi
    if [ "$INCLUDE_MPG321" = true ]; then
        ENABLE_SOUND=true
    fi
    if [ "$INCLUDE_MT_ST" = true ]; then
        ENABLE_SCSI_EXP=true
    fi
    # Presently handled by an advisory instead:
    #if [ "$INCLUDE_NTFSPROGS_PLUS" = true ]; then
    #    ENABLE_NTFS=true
    #fi
    if [ "$INCLUDE_PCMCIAUTILS" = true ]; then
        ENABLE_PCMCIA=true
    fi
    if [ "$INCLUDE_SHORKGUI" = true ]; then
        ENABLE_FB=true
        ENABLE_MOUSE=true
    fi
}



ADVISORIES=(
    # var1 var2
    #   name1 name2
    #   val1 val2
    #   Resolution button
    #   Info

    "INCLUDE_AUTOCONF" "INCLUDE_AUTOMAKE"
        "GNU Autoconf" "GNU Automake"
        "true" "false"
        "Include GNU Automake"
        "Autoconf will still work on its own for packages that include a pre-generated Makefile.in file, but autoreconf will fail on packages that only provide a Makefile.am file. This is common when working with Git checkouts rather than release tarballs."

    "INCLUDE_BTRFS_PROGS" "ENABLE_BTRFS"
        "btrfs-progs" "kernel-level Btrfs filesystem support"
        "true" "false"
        "Include kernel support"
        "You will be able to create, format and repair Btrfs volumes, but the system will not be able to mount them."

    "INCLUDE_EXFATPROGS" "ENABLE_EXFAT"
        "exfatprogs" "kernel-level exFAT filesystem support"
        "true" "false"
        "Include kernel support"
        "You will be able to create, format and repair exFAT volumes, but the system will not be able to mount them."

    "INCLUDE_FDUTILS" "INCLUDE_MTOOLS"
        "fdutils" "GNU Mtools"
        "true" "false"
        "Include Mtools"
        "Most fdutils programs will work without it, but superformat and xdfcopy require Mtools at runtime and will not function without it."

    "INCLUDE_NASM" "INCLUDE_GCC"
        "NASM" "GCC + binutils + musl"
        "true" "false"
        "Include GCC + binutils + musl"
        "Whilst NASM will work without it, SHORK will lack a linker to produce a final binary from NASM's ELF output. If you only intend to produce flat binaries, use ndisasm or provide your own linker, you may ignore this advisory. Otherwise, including GCC + binutils + musl will provide a linker to use."

    "INCLUDE_NTFSPROGS_PLUS" "ENABLE_NTFS"
        "ntfsprogs-plus" "kernel-level NTFS filesystem support"
        "true" "false"
        "Include kernel support"
        "You will be able to create, format and repair NTFS volumes, but the system will not be able to mount them."

    "INCLUDE_XFSPROGS" "ENABLE_XFS"
        "xfsprogs" "kernel-level XFS filesystem support"
        "true" "false"
        "Include kernel support"
        "You will be able to create, format and repair XFS volumes, but the system will not be able to mount them."
)

CONFLICTS=(
    # var1 var2
    #   name1 name2
    #   val1 val2
    #   Resolution button 1
    #   Resolution button 2
    #   Resolution 1 changes
    #   Resolution 2 changes
    #   Info

    "INCLUDE_AUTOCONF" "INCLUDE_PERL"
        "GNU Autoconf" "Perl"
        "true" "false"
        "Include Perl"
        "Exclude GNU Autoconf"
        "INCLUDE_PERL=true"
        "INCLUDE_AUTOCONF=false"
        "GNU Autoconf is a Perl-based tool, thus requires the Perl interpreter to function. Do you wish to include Perl, or exclude GNU Autoconf?"

    "INCLUDE_AUTOCONF" "INCLUDE_M4"
        "GNU Autoconf" "GNU m4"
        "true" "false"
        "Include GNU m4"
        "Exclude GNU Autoconf"
        "INCLUDE_M4=true"
        "INCLUDE_AUTOCONF=false"
        "GNU Autoconf makes use of m4 macros, thus requires a processor for them."

    "INCLUDE_AUTOMAKE" "INCLUDE_PERL"
        "GNU Automake" "Perl"
        "true" "false"
        "Include Perl"
        "Exclude GNU Automake"
        "INCLUDE_PERL=true"
        "INCLUDE_AUTOMAKE=false"
        "GNU Automake is a Perl-based tool, thus requires the Perl interpreter to function."

    "ENABLE_SERIAL_CON" "ENABLE_MENU"
        "serial console mode" "menu-based bootloader"
        "true" "true"
        "Keep serial console mode"
        "Keep menu-based bootloader"
        "ENABLE_MENU=false"
        "ENABLE_SERIAL_CON=false SERIAL_CON_PORT=ttyS0"
        "A menu-based bootloader is inoperable when using SHORK through a serial console."

    "ENABLE_SMP" "ENABLE_PREEMPT_FULL"
        "symmetric multiprocessing support (SMP)" "full kernel preemption"
        "true" "false"
        "Enable full preemption"
        "Disable SMP"
        "ENABLE_PREEMPT_FULL=true"
        "ENABLE_SMP=false"
        "SMP requires the full kernel preemption model."

    "FIX_EXTLINUX" "USE_GRUB"
        "patched EXTLINUX" "use GRUB 2.x instead of EXTLINUX"
        "true" "true"
        "EXTLINUX"
        "GRUB"
        "USE_GRUB=false"
        "FIX_EXTLINUX=false"
        "Please confirm which bootloader you wish to use."

    "INCLUDE_GPM" "ENABLE_MOUSE"
        "gpm console mouse" "kernel-level mouse support"
        "true" "false"
        "Enable support"
        "Exclude gpm"
        "ENABLE_MOUSE=true"
        "INCLUDE_GPM=false"
        "Kernel-level support is required for gpm to work."

    "INCLUDE_SHORKGUI" "ENABLE_FB"
        "SHORKGUI" "vesafb and vga16fb framebuffer support"
        "true" "false"
        "Enable support"
        "Exclude SHORKGUI"
        "ENABLE_FB=true"
        "INCLUDE_SHORKGUI=false"
        "A framebuffer is generally required for SHORKGUI's X server."

    "INCLUDE_SHORKGUI" "ENABLE_MOUSE"
        "SHORKGUI" "kernel-level mouse support"
        "true" "false"
        "Enable support"
        "Exclude SHORKGUI"
        "ENABLE_MOUSE=true"
        "INCLUDE_SHORKGUI=false"
        "Kernel-level support is required for SHORKGUI to work correctly at this time."

    "INCLUDE_MPG321" "ENABLE_SOUND"
        "mpg321" "kernel-level sound support"
        "true" "false"
        "Enable support"
        "Exclude mpg321"
        "ENABLE_SOUND=true"
        "INCLUDE_MPG321=false"
        "Kernel-level support is required to produce audio."

    "INCLUDE_MT_ST" "ENABLE_SCSI_EXP"
        "tape drive tools" "kernel-level SCSI media changer & tape drive support"
        "true" "false"
        "Enable support"
        "Exclude tools"
        "ENABLE_SCSI_EXP=true"
        "INCLUDE_MT_ST=false"
        "The tools require kernel-level support to function."

    "INCLUDE_PCMCIAUTILS" "ENABLE_PCMCIA"
        "PCMCIA utilities" "kernel-level PCMCIA support"
        "true" "false"
        "Enable support"
        "Exclude utilities"
        "ENABLE_PCMCIA=true"
        "INCLUDE_PCMCIAUTILS=false"
        "The utilities require kernel-level support to function."

    "INCLUDE_XFSPROGS" "INCLUDE_UTIL_LINUX"
        "xfsprogs" "util-linux"
        "true" "false"
        "Include util-linux"
        "Exclude xfsprogs"
        "INCLUDE_UTIL_LINUX=true"
        "INCLUDE_XFSPROGS=false"
        "util-linux's findmnt is required by some of xfsprogs' programs to function correctly."
)

apply_changes()
{
    local change changes
    read -r -a changes <<< "$1"
    for change in "${changes[@]}"; do
        printf -v "${change%%=*}" '%s' "${change#*=}"
    done
}

check_advisors()
{
    local i var1 var2 name1 name2 val1 val2 button info verb1 verb2 sign1
    local sign2 bridge

    for (( i = 0; i < ${#ADVISORIES[@]}; i += 8 )); do
        var1="${ADVISORIES[i]}"
        var2="${ADVISORIES[i+1]}"
        val1="${ADVISORIES[i+4]}"
        val2="${ADVISORIES[i+5]}"

        [[ "${!var1}" == "$val1" && "${!var2}" == "$val2" ]] || continue

        name1="${ADVISORIES[i+2]}"
        name2="${ADVISORIES[i+3]}"
        button="${ADVISORIES[i+6]}"
        info="${ADVISORIES[i+7]}"

        if [[ "$val1" == "true" ]]; then
            verb1="include"
            sign1="+"
        else
            verb1="exclude"
            sign1="-"
        fi

        if [[ "$val2" == "true" ]]; then
            verb2="include"
            sign2="+"
        else
            verb2="exclude"
            sign2="-"
        fi
    
        if [[ "$val1" == "$val2" ]]; then
            bridge="and"
        else
            bridge="but $verb2"
        fi

        if dialog --clear \
            --backtitle "SHORK 486 Build Configurator" \
            --title "Advisory - ${sign1}${var1}/${sign2}${var2}" \
            --yes-label "$button" \
            --no-label "Ignore" \
            --yesno "You have chosen to $verb1 $name1 $bridge $name2. $info" \
            9 "$WIDTH"
        then
            if [[ "$val2" == "true" ]]; then
                printf -v "$var2" '%s' "false"
            else
                printf -v "$var2" '%s' "true"
            fi
        fi
    done
}

check_conflicts()
{
    local i var1 var2 val1 val2 sign1 sign2 height choice verb1 verb2 bridge

    for (( i = 0; i < ${#CONFLICTS[@]}; i += 11 )); do
        var1="${CONFLICTS[i]}"
        var2="${CONFLICTS[i+1]}"
        name1="${CONFLICTS[i+2]}"
        name2="${CONFLICTS[i+3]}"
        val1="${CONFLICTS[i+4]}"
        val2="${CONFLICTS[i+5]}"

        if [[ "${!var1}" != "$val1" || "${!var2}" != "$val2" ]]; then
            continue
        fi

        if [[ "$val1" == "true" ]]; then
            if [[ "$name1" == *" mode" ]]; then
                verb1="enable"
            else
                verb1="include"
            fi
            sign1="+"
        else
            if [[ "$name1" == *" mode" ]]; then
                verb1="disable"
            else
                verb1="exclude"
            fi
            sign1="-"
        fi

        if [[ "$val2" == "true" ]]; then
            if [[ "$name2" == *" mode" ]]; then
                verb2="enable"
            else
                verb2="include"
            fi
            sign2="+"
        else
            if [[ "$name2" == *" mode" ]]; then
                verb2="disable"
            else
                verb2="exclude"
            fi
            sign2="-"
        fi

        if [[ "$val1" == "$val2" ]]; then
            bridge="and"
        else
            bridge="but $verb2"
        fi

        dialog --clear \
            --backtitle "SHORK 486 Build Configurator" \
            --title "Conflict Resolution - ${sign1}${var1}/${sign2}${var2}" \
            --yes-label "${CONFLICTS[i+6]}" \
            --no-label "${CONFLICTS[i+7]}" \
            --yesno "You have chosen to $verb1 $name1 $bridge $name2. ${CONFLICTS[i+10]}" \
            7 "$WIDTH"

        choice=$?
        if [[ $choice -eq 0 ]]; then
            apply_changes "${CONFLICTS[i+8]}"
        elif [[ $choice -eq 1 ]]; then
            apply_changes "${CONFLICTS[i+9]}"
        fi
    done
}



trap 'tput reset; save_env' EXIT
load_env



# Get build environment (all)
if [[ $IS_ARCH == true ]]; then 
    CHOICE_DEFAULT="Arch"
elif [[ $IS_FEDORA == true ]]; then
    CHOICE_DEFAULT="Fedora"
else 
    CHOICE_DEFAULT="Debian"
fi

CHOICE=$(dialog --clear \
    --backtitle "SHORK 486 Build Configurator" \
    --title "Build Environment" \
    --cancel-label "Quit" \
    --default-item "$CHOICE_DEFAULT" \
    --menu "Select the host environment you plan to build SHORK with." 10 $WIDTH 3 \
    "Arch"    "Native building on Arch-based distros" \
    "Debian"  "Native building on Debian-based distros/Dockerised building" \
    "Fedora"  "Native building on Fedora-based distros" \
    3>&1 1>&2 2>&3)

if [[ ! -n "$CHOICE" ]]; then
    exit 0
else
    IS_ARCH=false
    IS_DEBIAN=false
    IS_FEDORA=false
    if [ "$CHOICE" == "Arch" ]; then
        IS_ARCH=true
    elif [ "$CHOICE" == "Debian" ]; then
        IS_DEBIAN=true
    elif [ "$CHOICE" == "Fedora" ]; then
        IS_FEDORA=true
    fi
fi



# Get target distribution (all)
CHOICE=$(dialog --clear \
    --backtitle "SHORK 486 Build Configurator" \
    --title "Target Distribution" \
    --cancel-label "Quit" \
    --default-item "$ID" \
    --menu "Select which exact SHORK 486-based distribution you wish to build." 10 $WIDTH 3 \
    "shork-486"         "SHORK 486/586 (for hard and solid-state disks)" \
    "shork-disc"        "SHORK DISC (for CD and DVD discs)" \
    "shork-diskette"    "SHORK DISKETTE (for floppy diskettes)" \
    3>&1 1>&2 2>&3)

if [[ ! -n "$CHOICE" ]]; then
    exit 0
else
    if [ "$CHOICE" == "shork-486" ]; then
        DIST="SHORK 486"
        if [[ "$ID" != "shork-"*86 ]]; then
            HOSTNAME="$CHOICE"
            set_mini_vars
            BUILD_TYPE=""
            TARGET_DISK=$MINI_MIN_DISK
            TARGET_SWAP=$MINI_DEF_SWAP
        fi
    elif [ "$CHOICE" == "shork-disc" ]; then
        DIST="SHORK DISC"
        if [ "$CHOICE" != "$ID" ]; then
            HOSTNAME="$CHOICE"
            set_disc_vars
            BUILD_TYPE="mini"
            TARGET_DISK=0
            TARGET_SWAP=0
        fi
    elif [ "$CHOICE" == "shork-diskette" ]; then
        DIST="SHORK DISKETTE"
        if [ "$CHOICE" != "$ID" ]; then
            HOSTNAME="$CHOICE"
            set_diskette_vars
            BUILD_TYPE="mini"
            TARGET_DISK=1
            TARGET_SWAP=0
        fi
    fi
    ID="$CHOICE"
fi



if [[ "$ID" == "shork-"*86 ]]; then
    # Get build type (486/586)
    PREV_BUILD_TYPE=$BUILD_TYPE
    BUILD_TYPE=$(dialog --clear \
        --backtitle "SHORK 486 Build Configurator" \
        --title "Build Type" \
        --cancel-label "Quit" \
        --default-item "$BUILD_TYPE" \
        --menu "Select the build type, presets for SHORK feature levels. The recommended minimum requirements for each are enclosed in brackets. The \"custom\" option will enable further prompts for software and feature selection." 18 $WIDTH 9 \
        "default"   "Typical experience             (16MiB RAM, 8MiB swap, 150MiB disk)" \
        "max"       "Largest configuration          (24MiB RAM, 8MiB swap, 690MiB disk)" \
        "plus"      "Default w/ optional software   (16MiB RAM, 16MiB swap, 670MiB disk)" \
        "writer"    "Writing focused                (16MiB RAM, 16MiB swap, 90MiB disk)" \
        "terminal"  "Remote session & file transfer (16MiB RAM, 8MiB swap, 70MiB disk)" \
        "offline"   "Default w/o networking         (12MiB RAM, 8MiB swap, 110MiB disk)" \
        "mini"      "Small configuration            (8MiB RAM, 8MiB disk)" \
        "micro"     "Extremely tiny configuration   (7MiB RAM, 4MiB disk)" \
        "custom"    "Requirements depend on subsequent choices" \
        3>&1 1>&2 2>&3)

    if [[ ! -n "$BUILD_TYPE" ]]; then
        exit 0
    elif [ "$BUILD_TYPE" == "default" ]; then
        set_default_vars
    elif [ "$BUILD_TYPE" == "max" ]; then
        set_max_vars
        DIST="$DIST Max"
    elif [ "$BUILD_TYPE" == "plus" ]; then
        set_plus_vars
        DIST="$DIST Plus"
    elif [ "$BUILD_TYPE" == "writer" ]; then
        set_writer_vars
        DIST="$DIST Writer"
    elif [ "$BUILD_TYPE" == "offline" ]; then
        set_offline_vars
        DIST="$DIST Offline"
    elif [ "$BUILD_TYPE" == "terminal" ]; then
        set_terminal_vars
        DIST="$DIST Terminal"
    elif [ "$BUILD_TYPE" == "mini" ]; then
        set_mini_vars
        DIST="$DIST Mini"
    elif [ "$BUILD_TYPE" == "micro" ]; then
        set_mini_vars
        DIST="$DIST Micro"
    elif [ "$BUILD_TYPE" == "custom" ]; then
        set_custom_vars
    fi



    # Get target disk size (486/586)
    CURR_MIN_DISK=0
    if [ "$BUILD_TYPE" == "default" ]; then
        CURR_MIN_DISK=$DEFAULT_MIN_DISK
        if [ "$BUILD_TYPE" != "$PREV_BUILD_TYPE" ]; then
            TARGET_DISK=$DEFAULT_MIN_DISK
            TARGET_SWAP=$DEFAULT_DEF_SWAP
            ENABLE_BOOT_PART=false
            ENABLE_DYN_SWAP=true
        fi
    elif [ "$BUILD_TYPE" == "max" ]; then
        CURR_MIN_DISK=$MAX_MIN_DISK
        if [ "$BUILD_TYPE" != "$PREV_BUILD_TYPE" ]; then
            TARGET_DISK=$MAX_MIN_DISK
            TARGET_SWAP=$MAX_DEF_SWAP
            ENABLE_BOOT_PART=true
            ENABLE_DYN_SWAP=true
        fi
    elif [ "$BUILD_TYPE" == "plus" ]; then
        CURR_MIN_DISK=$PLUS_MIN_DISK
        if [ "$BUILD_TYPE" != "$PREV_BUILD_TYPE" ]; then
            TARGET_DISK=$PLUS_MIN_DISK
            TARGET_SWAP=$PLUS_DEF_SWAP
            ENABLE_BOOT_PART=true
            ENABLE_DYN_SWAP=true
        fi
    elif [ "$BUILD_TYPE" == "writer" ]; then
        CURR_MIN_DISK=$WRITER_MIN_DISK
        if [ "$BUILD_TYPE" != "$PREV_BUILD_TYPE" ]; then
            TARGET_DISK=$WRITER_MIN_DISK
            TARGET_SWAP=$WRITER_DEF_SWAP
            ENABLE_BOOT_PART=false
            ENABLE_DYN_SWAP=true
        fi
    elif [ "$BUILD_TYPE" == "offline" ]; then
        CURR_MIN_DISK=$OFFLINE_MIN_DISK
        if [ "$BUILD_TYPE" != "$PREV_BUILD_TYPE" ]; then
            TARGET_DISK=$OFFLINE_MIN_DISK
            TARGET_SWAP=$OFFLINE_DEF_SWAP
            ENABLE_BOOT_PART=false
            ENABLE_DYN_SWAP=true
        fi
    elif [ "$BUILD_TYPE" == "terminal" ]; then
        CURR_MIN_DISK=$TERM_MIN_DISK
        if [ "$BUILD_TYPE" != "$PREV_BUILD_TYPE" ]; then
            TARGET_DISK=$TERM_MIN_DISK
            TARGET_SWAP=$TERM_DEF_SWAP
            ENABLE_BOOT_PART=false
            ENABLE_DYN_SWAP=true
        fi
    elif [ "$BUILD_TYPE" == "mini" ]; then
        CURR_MIN_DISK=$MINI_MIN_DISK
        if [ "$BUILD_TYPE" != "$PREV_BUILD_TYPE" ]; then
            TARGET_DISK=$MINI_MIN_DISK
            TARGET_SWAP=$MINI_DEF_SWAP
            ENABLE_BOOT_PART=false
            ENABLE_DYN_SWAP=false
        fi
    elif [ "$BUILD_TYPE" == "micro" ]; then
        CURR_MIN_DISK=$MICRO_MIN_DISK
        if [ "$BUILD_TYPE" != "$PREV_BUILD_TYPE" ]; then
            TARGET_DISK=$MICRO_MIN_DISK
            TARGET_SWAP=$MICRO_DEF_SWAP
            ENABLE_BOOT_PART=false
            ENABLE_DYN_SWAP=false
        fi
    fi

    while true; do
        TARGET_DISK_TMP=$(dialog --clear \
            --backtitle "SHORK 486 Build Configurator" \
            --title "Target Disk Size" \
            --cancel-label "Skip" \
            --inputbox "Enter a target disk size in mebibytes (between $CURR_MIN_DISK and $MAX_DISK) to use when creating the disk image containing SHORK. Whilst the build script will try to honour this, it may be increased automatically to satisfy 2MiB alignment requirements, or if the combined kernel size, root partition size, optional swap partition size, and partition table overhead exceeds the target disk size." \
            12 $WIDTH "$TARGET_DISK" \
            2>&1 >/dev/tty)

        SKIPPED=$?

        if [[ $SKIPPED -eq 1 ]]; then
            break
        fi

        if ! [[ "$TARGET_DISK_TMP" =~ ^[0-9]+$ ]]; then
            dialog --clear \
                --backtitle "SHORK 486 Build Configurator" \
                --title "Target Disk Size" \
                --msgbox "The value must be numeric and a whole number (integer)." 5 $WIDTH
            continue
        fi

        if (( TARGET_DISK_TMP < $CURR_MIN_DISK || TARGET_DISK_TMP > MAX_DISK )); then
            dialog --clear \
                --backtitle "SHORK 486 Build Configurator" \
                --title "Target Disk Size" \
                --msgbox "The value must be between $CURR_MIN_DISK and $MAX_DISK." 5 $WIDTH
            continue
        fi

        REQUIRED_MIB=$(( (TARGET_DISK_TMP * 120 + 99) / 100 ))
        FREE_MIB=$(df -Pm -- "$CURR_DIR" 2>/dev/null | awk 'NR==2 {print $4}')
        if (( FREE_MIB < REQUIRED_MIB )); then
            dialog --clear \
                --backtitle "SHORK 486 Build Configurator" \
                --title "Target Disk Size" \
                --msgbox "There is not enough free space on the disk containing $CURR_DIR.\n\nRequired: ${REQUIRED_MIB} MiB (${TARGET_DISK_TMP} MiB + 20% overhead)\nAvailable: ${FREE_MIB} MiB" 9 $WIDTH
            continue
        fi

        TARGET_DISK=$TARGET_DISK_TMP
        break
    done



    # Get boot partition choice (486/586 + TARGET_DISK>=20MiB)
    if [ "$TARGET_DISK" -gt 19 ]; then
        DEFAULT_FLAG=""
        if ! $ENABLE_BOOT_PART; then
            DEFAULT_FLAG="--defaultno"
        fi

        dialog --clear \
            --backtitle "SHORK 486 Build Configurator" \
            --title "Separate Boot Partition" \
            $DEFAULT_FLAG \
            --yesno "Would you like to create a small, separate boot partition at the start of the disk for SHORK's bootloader and Linux kernel image, rather than installing both into the root partition? Because some BIOSes before the mid-1990s do not support reading beyond 1024 cylinders (~504MiB), this can ensure the boot components stay within that limit when the target disk size is 505MiB or larger." \
            10 $WIDTH

        CHOICE=$?

        case "$CHOICE" in
            0) ENABLE_BOOT_PART=true ;;
            1) ENABLE_BOOT_PART=false ;;
        esac
    else
        ENABLE_BOOT_PART=false
    fi



    # Get VMDK choice (486/586)
    DEFAULT_FLAG=""
    if ! $ENABLE_VMDK; then
        DEFAULT_FLAG="--defaultno"
    fi

    dialog --clear \
        --backtitle "SHORK 486 Build Configurator" \
        --title "VMware Virtual Machine Disk Image" \
        $DEFAULT_FLAG \
        --yesno "In addition to the raw disk image (.img), do you also want to assemble a VMware virtual machine disk image (.vmdk)? If you wish to test SHORK in VMware Workstation/Player or VirtualBox, this image can be used with them as-is." \
        7 $WIDTH

    CHOICE=$?

    if [[ $CHOICE -eq 0 ]]; then
        ENABLE_VMDK=true
    else
        ENABLE_VMDK=false
    fi



    # Get swap partition size (486/586)
    while true; do
        TARGET_SWAP_TMP=$(dialog --clear \
            --backtitle "SHORK 486 Build Configurator" \
            --title "Swap Partition Size" \
            --cancel-label "Skip" \
            --inputbox "Enter a swap partition size in mebibytes (between 1 and $MAX_SWAP). Whilst not strictly needed, it is recommended to at least keep the default value if one was provided. If a swap partition isn't needed or desired, please skip or enter \"0\"." \
            9 $WIDTH "$TARGET_SWAP" \
            2>&1 >/dev/tty)

        SKIPPED=$?

        if [[ $SKIPPED -eq 1 ]]; then
            TARGET_SWAP=0
            break
        fi

        if ! [[ "$TARGET_SWAP_TMP" =~ ^[0-9]+$ ]]; then
            dialog --clear \
                --backtitle "SHORK 486 Build Configurator" \
                --title "Swap Partition Size" \
                --msgbox "The value must be numeric and a whole number (integer)." 5 $WIDTH
            continue
        fi

        if (( TARGET_SWAP_TMP < 0 || TARGET_SWAP_TMP > MAX_SWAP )); then
            dialog --clear \
                --backtitle "SHORK 486 Build Configurator" \
                --title "Swap Partition Size" \
                --msgbox "The value must be between 0 and $MAX_SWAP." 5 $WIDTH
            continue
        fi

        TARGET_SWAP=$TARGET_SWAP_TMP
        break
    done
elif [ "$ID" == "shork-diskette" ]; then
    # Get target diskette size (DISKETTE)
    DEFAULT_FLAG=""
    if [[ "$TARGET_DISK" -eq 2 ]]; then
        DEFAULT_FLAG="--defaultno"
    fi

    dialog --clear \
        --backtitle "SHORK 486 Build Configurator" \
        --title "Target Diskette Size" \
        --yes-label "1.44MB" \
        --no-label "2.88MB" \
        $DEFAULT_FLAG \
        --yesno "Please select which floppy diskette size you are targeting so that the image will be created to the appropriate size." \
        6 "$WIDTH"

    CHOICE=$?

    if [[ $CHOICE -eq 0 ]]; then
        TARGET_DISK=1
    elif [[ $CHOICE -eq 1 ]]; then
        TARGET_DISK=2
    fi
fi

# Get dynamic swap choice (SETUP_DYN_SWAP=true)
if [ "$SETUP_DYN_SWAP" == true ]; then
    DEFAULT_FLAG=""
    if ! $ENABLE_DYN_SWAP; then
        DEFAULT_FLAG="--defaultno"
    fi

    dialog --clear \
        --backtitle "SHORK 486 Build Configurator" \
        --title "Dynamic Swap" \
        $DEFAULT_FLAG \
        --yesno "Do you want to enable SHORK's dynamic swap feature by default? This creates swap files automatically when known memory-intensive programs run, then delete them when they exit. It may be particularly useful for SHORK 486/586 Writer, Plus or Max when the combined physical and swap partition memory are below 32MiB. It can later be enabled/disabled in SHORKSET." \
        9 $WIDTH

    CHOICE=$?

    if [[ $CHOICE -eq 0 ]]; then
        ENABLE_DYN_SWAP=true
    else
        ENABLE_DYN_SWAP=false
    fi
fi

# Get target architecture (all)
TARGET_ARCH=$(dialog --clear \
    --backtitle "SHORK 486 Build Configurator" \
    --title "Target Architecture" \
    --cancel-label "Quit" \
    --default-item "$TARGET_ARCH" \
    --menu "Please select the 486 or 586 architecture revision that best includes your target hardware for optimisation purposes. Otherwise, stick with \"486SX\" for the most universal support. The choice here will decide whether the operating system is called \"SHORK 486\" or \"SHORK 586\"." 15 $WIDTH 5 \
    "486SX"     "Intel 486SX + compatible (supports x87 emulation)" \
    "486DX"     "Intel 486DX/487SX + compatible" \
    "586"       "AMD K5, Cyrix 5x86/6x86 & IBM 5x86C (\"586\" w/o TSC)" \
    "586TSC"    "Intel Pentium (586 w/ TSC)" \
    "586MMX"    "Intel Pentium MMX (586 w/ TSC & MMX) or newer" \
    3>&1 1>&2 2>&3)

if [[ ! -n "$TARGET_ARCH" ]]; then
    TARGET_ARCH="486SX"
    exit 0
elif [[ "$DIST" == "SHORK "*86* ]]; then
    case "$TARGET_ARCH" in
        486*)
            DIST="${DIST/586/486}"
            ID="shork-486"
            if [[ "$HOSTNAME" == "shork-586" ]]; then
                HOSTNAME="shork-486"
            fi
            ;;
        586*)
            DIST="${DIST/486/586}"
            ID="shork-586"
            if [[ "$HOSTNAME" == "shork-486" ]]; then
                HOSTNAME="shork-586"
            fi
            ;;
    esac
fi



# Get Linux kernel version (all)
LINUX_VER=$(dialog --clear \
    --backtitle "SHORK 486 Build Configurator" \
    --title "Linux Kernel Version" \
    --cancel-label "Quit" \
    --default-item "$LINUX_VER" \
    --menu "Please select a Linux kernel version to use. It's recommended to use the latest mainline or stable version. If you experience hardware compatibility issues, try building with an older kernel to see if that resolves them (if so, please report this as an issue on the SHORK 486 GitHub repository). Only select a \"testing\" kernel (when available) if you know what you're doing." 16 $WIDTH 5 \
    "7.4"       "7.4     (2026-12-20, mainline)" \
    "7.3.11"    "7.3.11  (2026-12-23, stable)" \
    "7.2.15"    "7.2.15  (2026-11-01, EOL)" \
    "7.1.13"    "7.1.13  (2026-09-02, EOL)" \
    "7.0.14"    "7.0.14  (2026-06-27, EOL)" \
    3>&1 1>&2 2>&3)

if [[ ! -n "$LINUX_VER" ]]; then
    LINUX_VER="7.4"
    exit 0
fi



# Get keyboard scancode set choice (all)
case $SCANCODE_SET in
    2)  CHOICE_DEFAULT="2" ;;
    3)  CHOICE_DEFAULT="3" ;;
    *)  CHOICE_DEFAULT="-" ;;
esac

CHOICE=$(dialog --clear \
    --backtitle "SHORK 486 Build Configurator" \
    --title "Keyboard Scancode Set" \
    --default-item "$CHOICE_DEFAULT" \
    --menu "Do you want to specify an IBM scancode set for SHORK to request? For most AT and PS/2 keyboards, this is likely not needed and can be skipped. But some specific keyboards or computers with integrated keyboards have been known to require a specific one and are listed below.\n\nKnown to require set 3: IBM 9545 ThinkPad 755C" \
    15 $WIDTH 3 \
    "-"     "Skip (recommended for most)" \
    "2"     "Set 2 (AT & PS/2)" \
    "3"     "Set 3 (PS/2 & 315X/316X/3179/3180/319X/3270 PC/3290-2/InfoWindow)" \
    3>&1 1>&2 2>&3)

case $CHOICE in
    "2")    SCANCODE_SET=2 ;;
    "3")    SCANCODE_SET=3 ;;
    *)      SCANCODE_SET=-1 ;;
esac



# Get keyboard layout choice (486/586 sans Micro/Mini)
if [ "$BUILD_TYPE" != "mini" ] && [ "$BUILD_TYPE" != "micro" ] &&
   [[ "$ID" == "shork-"*86 ]]; then
    KEYMAP_ITEMS=(
        "qwerty_by"         "Belarusian (QWERTY)"
        "azerty_be"         "Begian (AZERTY)"
        "qwerty_bg"         "Bulgarian (QWERTY)"
        "qwerty_bg_cp1251"  "Bulgarian (QWERTY, cp1251)"
        "qwertz_hr"         "Croatian (QWERTZ)"
        "qwerty_cz"         "Czech (QWERTY)"
        "qwerty_cz_prog"    "Czech (QWERTY, programmers)"
        "qwerty_dk"         "Danish (QWERTY)"
        "qwerty_nl"         "Dutch (QWERTY)"
        "dvorak_en_gb"      "English (Dvorak, United Kingdom)"
        "dvorak_en_us"      "English (Dvorak, United States)"
        "qwerty_ca_multi"   "English (QWERTY, Canadian Multilingual)"
        "qwerty_en_gb"      "English (QWERTY, United Kingdom)"
        "qwerty_en_us"      "English (QWERTY, United States)"
        "qwerty_et"         "Estonian (QWERTY)"
        "qwerty_fa"         "Farsi (QWERTY)"
        "qwerty_fi"         "Finnish/Swedish (QWERTY)"
        "azerty_fr_lat1"    "French (AZERTY, France, Latin 1)"
        "azerty_fr_lat9"    "French (AZERTY, France, Latin 9)"
        "qwerty_fr_ca"      "French (QWERTY, Canada)"
        "qwertz_fr_ch"      "French (QWERTZ, Swiss)"
        "qwertz_de"         "German (QWERTZ)"
        "qwertz_de_prog"    "German (QWERTZ, programmers)"
        "qwerty_el"         "Greek (QWERTY)"
        "qwerty_he"         "Hebrew (QWERTY)"
        "qwertz_hu"         "Hugarian (QWERTZ)"
        "qwerty_is"         "Icelandic (QWERTY)"
        "qwerty_it"         "Italian (QWERTY)"
        "qwerty_jp"         "Japanese (QWERTY)"
        "qwerty_jp_pc110"   "Japanese (QWERTY, IBM PC110)"
        "qwerty_lv_lat4"    "Latvian (QWERTY, Latin 4)"
        "qwerty_lv_lat7"    "Latvian (QWERTY, Latin 7)"
        "qwerty_lt"         "Lithuanian (QWERTY)"
        "qwerty_mk"         "Macedonian (QWERTY)"
        "qwerty_no"         "Norwegian (QWERTY)"
        "qwerty_pl"         "Polish (QWERTY)"
        "qwertz_pl"         "Polish (QWERTZ)"
        "qwerty_pt_br"      "Portuguese (QWERTY, Brazil)"
        "qwerty_pt"         "Portuguese (QWERTY, Portugal)"
        "qwerty_ro"         "Romanian (QWERTY)"
        "qwerty_ru_cp1251"  "Russian (QWERTY, cp1251)"
        "qwerty_ru_koi-8"   "Russian (QWERTY, KOI-8)"
        "qwertz_sr"         "Serbian (QWERTZ)"
        "qwertz_sk"         "Slovak (QWERTZ)"
        "qwertz_sk_prog"    "Slovak (QWERTZ, programmers)"
        "qwertz_sl"         "Slovenian (QWERTZ)"
        "qwerty_es_la"      "Spanish (QWERTY, Latin America)"
        "qwerty_es"         "Spanish (QWERTY, Spain)"
        "qwerty_tr_f"       "Turkish (QWERTY, F)"
        "qwerty_tr_q"       "Turkish (QWERTY, Q)"
        "qwerty_ua_koi-8"   "Ukrainian (QWERTY, KOI-8)"
    )

    SET_KEYMAP=$(dialog --clear \
        --backtitle "SHORK 486 Build Configurator" \
        --title "Keyboard Layout" \
        --cancel-label "Skip" \
        --default-item "$SET_KEYMAP" \
        --menu "Select what keyboard layout (keymap) you wish to use. This can later be changed in SHORKSET." $HEIGHT $WIDTH 25 \
        "${KEYMAP_ITEMS[@]}" \
        3>&1 1>&2 2>&3)
fi



# Get symmetric multiprocessing support choice (486/586)
if [[ "$ID" == "shork-"*86 ]]; then
    DEFAULT_FLAG=""
    if ! $ENABLE_SMP; then
        DEFAULT_FLAG="--defaultno"
    fi

    dialog --clear \
        --backtitle "SHORK 486 Build Configurator" \
        --title "Symmetric Multiprocessing Support" \
        $DEFAULT_FLAG \
        --yesno "Do you want to build SHORK with symmetric multiprocessing (SMP) support? This allows you to take advantage of extra processing cores and threads if you are running SHORK on a multi-socket Intel Pentium system, or wanting to use SHORK on much newer hardware. In turn, SMP can raise physical memory requirements by ~2MiB if no swap memory is available. SHORK with SMP support can still run on single-thread systems." \
        10 $WIDTH

    CHOICE=$?

    if [[ $CHOICE -eq 0 ]]; then
        ENABLE_SMP=true
        ENABLE_PREEMPT_FULL=true
    else
        ENABLE_SMP=false
    fi
fi



# Get ethernet networking support choice (486/586 + custom)
if [[ "$ID" == "shork-"*86 ]] && [ "$BUILD_TYPE" == "custom" ]; then
    DEFAULT_FLAG=""
    if ! $ENABLE_NET_ETH; then
        DEFAULT_FLAG="--defaultno"
    fi

    dialog --clear \
        --backtitle "SHORK 486 Build Configurator" \
        --title "Ethernet Networking Support" \
        $DEFAULT_FLAG \
        --yesno "Do you want to enable ethernet networking support in SHORK? It includes kernel-level ethernet networking support and BusyBox's networking-related utilities, and you will be able to choose software that requires an internet connection in the next prompt." \
        8 $WIDTH

    CHOICE=$?

    if [[ $CHOICE -eq 0 ]]; then
        ENABLE_NET_ETH=true
    elif [[ $CHOICE -eq 1 ]]; then
        ENABLE_NET_ETH=false
        INCLUDE_CURL=false
        INCLUDE_DROPBEAR=false
        INCLUDE_GIT=false
        INCLUDE_LYNX=false
        INCLUDE_TN5250=false
        INCLUDE_TNFTP=false
    fi
fi



# Get Block Device support choice (DISKETTE)
if [ "$ID" == "shork-diskette" ]; then
    DEFAULT_FLAG=""
    if ! $ENABLE_CDROM; then
        DEFAULT_FLAG="--defaultno"
    fi

    dialog --clear \
        --backtitle "SHORK 486 Build Configurator" \
        --title "Block Device Support" \
        $DEFAULT_FLAG \
        --yesno "Do you want to enable block device support in SHORK? It includes kernel-level PATA and SCSI hard drive, CD-ROM & DVD-ROM support, and some of BusyBox's filesystem utilities. This will be at the expense of persistent storage." \
        7 $WIDTH

    CHOICE=$?

    if [[ $CHOICE -eq 0 ]]; then
        ENABLE_CDROM=true
    elif [[ $CHOICE -eq 1 ]]; then
        ENABLE_CDROM=false
    fi
fi



# Get patched *LINUX choice (all)
DEFAULT_FLAG=""
if ! $FIX_EXTLINUX; then
    DEFAULT_FLAG="--defaultno"
fi

VARIANT="*LINUX"
if [[ "$ID" == "shork-"*86 ]]; then
    VARIANT="EXTLINUX"
elif [ "$ID" == "shork-disc" ]; then
    VARIANT="ISOLINUX"
elif [ "$ID" == "shork-diskette" ]; then
    VARIANT="SYSLINUX"
fi

dialog --clear \
    --backtitle "SHORK 486 Build Configurator" \
    --title "Patched $VARIANT" \
    $DEFAULT_FLAG \
    --yesno "Do you want to use SHORK's patched fork of the $VARIANT bootloader, instead of your host distribution's maintained package version? The patched fork fixes a memory detection issue that *may* prevent booting with certain old BIOS implementations. It is recommended to say \"Yes\" but it will increase build time.\n\nKnown computers that require this: Chicony NB5/derivatives, HP OmniBook 800CT, IBM 2625 ThinkPad 365E/365ED and IBM 6381 PS/ValuePoint" \
    12 $WIDTH

CHOICE=$?

if [[ $CHOICE -eq 0 ]]; then
    FIX_EXTLINUX=true
elif [[ $CHOICE -eq 1 ]]; then
    FIX_EXTLINUX=false
fi



# Get hostname (all)
HOSTNAME=$(dialog --clear \
    --backtitle "SHORK 486 Build Configurator" \
    --title "Hostname" \
    --cancel-label "Skip" \
    --inputbox "Enter a hostname for your computer. It may be a simple local name or a Fully Qualified Domain Name." \
    8 $WIDTH "$HOSTNAME" \
    2>&1 >/dev/tty)



# Get multi-user support choice (486/586 sans Micro/Mini) and root password
# (ENABLE_MULTIUSER_REAL=true)
if [ "$BUILD_TYPE" != "mini" ] && [ "$BUILD_TYPE" != "micro" ] &&
   [[ "$ID" == "shork-"*86 ]]; then
    DEFAULT_FLAG="--defaultno"
    if $ENABLE_MULTIUSER_REAL; then
        DEFAULT_FLAG=""
    fi

    dialog --clear \
        --backtitle "SHORK 486 Build Configurator" \
        --title "Multi-User Support" \
        $DEFAULT_FLAG \
        --yesno "Do you want to enable multi-user support in SHORK? It will enable BusyBox's multi-user-related utilities, sudo, and you will be able to set a root password in the next prompt." \
        7 $WIDTH

    CHOICE=$?

    if [[ $CHOICE -eq 0 ]]; then
        ENABLE_MULTIUSER_REAL=true
        INCLUDE_SUDO=true
    elif [[ $CHOICE -eq 1 ]]; then
        ENABLE_MULTIUSER_REAL=false
        INCLUDE_SUDO=false
        ROOT_PASSWD=""
    fi

    if [ "$ENABLE_MULTIUSER_REAL" == true ]; then
        while true; do
            # If root password has already been set, offer to reuse it...
            if [ -n "$ROOT_PASSWD" ]; then
                dialog --clear \
                    --backtitle "SHORK 486 Build Configurator" \
                    --title "Root Password" \
                    --yesno "A root password has already been set before. Do you want to reuse it?" 5 $WIDTH

                USE_EXISTING=$?
                if [ "$USE_EXISTING" -eq 0 ]; then
                    break
                else
                    ROOT_PASSWD=""
                fi
            fi

            ROOT_PASSWD_TMP=$(dialog --clear \
                --insecure \
                --backtitle "SHORK 486 Build Configurator" \
                --title "Root Password" \
                --cancel-label "Skip" \
                --passwordbox "If desired, enter a password for SHORK's root user account. It must be at least 8 characters long. If a root password isn't needed or desired, please skip or leave the input box empty." \
                9 $WIDTH \
                2>&1 >/dev/tty)

            SKIPPED=$?

            if [[ $SKIPPED -eq 1 ]]; then
                break
            fi

            if [ "${#ROOT_PASSWD_TMP}" -lt 8 ]; then
                dialog --clear \
                    --backtitle "SHORK 486 Build Configurator" \
                    --title "Root Password" \
                    --msgbox "The password must be at least 8 characters long." 5 $WIDTH
                continue
            fi

            if printf '%s' "$ROOT_PASSWD_TMP" | grep -q ' '; then
                dialog --clear \
                    --backtitle "SHORK 486 Build Configurator" \
                    --title "Root Password" \
                    --msgbox "The password cannot contain any spaces." 5 $WIDTH
                continue
            fi

            if printf '%s' "$ROOT_PASSWD_TMP" | grep -q '[[:cntrl:]]'; then
                dialog --clear \
                    --backtitle "SHORK 486 Build Configurator" \
                    --title "Root Password" \
                    --msgbox "The password cannot contain any control characters." 5 $WIDTH
                continue
            fi

            MKPASSWD_METHOD="md5"
            OPENSSL_METHOD="-1"
            
            ROOT_PASSWD_HASH=""
            if command -v mkpasswd >/dev/null 2>&1; then
                ROOT_PASSWD_HASH="$(mkpasswd -m "$MKPASSWD_METHOD" "$ROOT_PASSWD_TMP")"
            elif command -v openssl >/dev/null 2>&1; then
                ROOT_PASSWD_HASH="$(openssl passwd "$OPENSSL_METHOD" "$ROOT_PASSWD_TMP")"
            else
                echo "ERROR: there are no tools available for hashing passwords (tried mkpasswd and openssl)." >&2
                exit 1
            fi

            ROOT_PASSWD="$ROOT_PASSWD_HASH"
            break
        done
    fi
fi



if [[ "$ID" == "shork-"*86 ]]; then
    # Get serial console mode choice (486/586)
    DEFAULT_FLAG=""
    if ! $ENABLE_SERIAL_CON; then
        DEFAULT_FLAG="--defaultno"
    fi

    dialog --clear \
        --backtitle "SHORK 486 Build Configurator" \
        --title "Serial Console Mode" \
        $DEFAULT_FLAG \
        --yesno "Do you want to build SHORK in serial console mode? This will configure the system to input and output on a ttyS device instead of ttyX, allowing it to be used remotely over a serial port without manual configuration. You will be able to specify the exact port in the next prompt. Enabling this also disables multiple ttyX support and the menu-based bootloader." \
        9 $WIDTH

    CHOICE=$?

    if [[ $CHOICE -eq 0 ]]; then
        ENABLE_SERIAL_CON=true
        ENABLE_MENU=false
    else
        ENABLE_SERIAL_CON=false
        SERIAL_CON_PORT="ttyS0"
    fi

    # Get serial console port (ENABLE_SERIAL_CON=true)
    if [ "$ENABLE_SERIAL_CON" == true ]; then
        while true; do
            SERIAL_CON_PORT_TMP=$(dialog --clear \
                --backtitle "SHORK 486 Build Configurator" \
                --title "Serial Console Port" \
                --cancel-label "Skip" \
                --inputbox "Enter a ttyS device to use for serial console mode by default. The ttyS number usually corresponds to a fixed hardware serial port - for example, ttyS0 is typically the first serial port (COM1)." \
                9 $WIDTH "$SERIAL_CON_PORT" \
                2>&1 >/dev/tty)

            SKIPPED=$?

            if [[ $SKIPPED -eq 1 ]]; then
                SERIAL_CON_PORT="ttyS0"
                break
            fi

            if [[ -z "$SERIAL_CON_PORT_TMP" ]]; then
                dialog --clear \
                    --backtitle "SHORK 486 Build Configurator" \
                    --title "Serial Console Port" \
                    --msgbox "The value cannot be empty." \
                    6 $WIDTH
                continue
            fi

            SERIAL_CON_PORT=$SERIAL_CON_PORT_TMP
            break
        done
    fi
fi



if [ "$BUILD_TYPE" = "custom" ]; then
    # Get bundled software choices (486/586)
    BUNDLED_DEFAULT=""
    while true; do
        BUNDLED_FILTERED=()
        filter_bundled

        CHOICES=$(dialog --clear \
            --backtitle "SHORK 486 Build Configurator" \
            --title "Bundled Software" \
            --no-cancel \
            --help-button \
            --help-status \
            --default-item "$BUNDLED_DEFAULT" \
            --checklist "Select what software to bundle with SHORK. Selecting \"Help\" will show you the selected item's commands, its minimum memory requirements, and any other useful context.\n* This option would be included in a \"default\" build" $HEIGHT $WIDTH 8 \
            "${BUNDLED_FILTERED[@]}" \
            2>&1 >/dev/tty)
        ACTION=$?

        SELECTED=" ${CHOICES//\"/} "
        if [[ $ACTION -eq 2 ]]; then
            BUNDLED_DEFAULT="${SELECTED# HELP }"
            BUNDLED_DEFAULT="${BUNDLED_DEFAULT%% *}"
            SELECTED=" ${SELECTED# HELP $BUNDLED_DEFAULT} "
        fi

        # Update INCLUDE_* vars
        for (( i = 0; i < ${#BUNDLED_SOFTWARE[@]}; i += 9 )); do
            NAME="${BUNDLED_SOFTWARE[i]}"
            VAR="${BUNDLED_SOFTWARE[i+6]}"
            if [[ "$SELECTED" == *" $NAME "* ]]; then
                declare -g "$VAR=true"
            else
                declare -g "$VAR=false"
            fi
        done

        # Only finish if not showing a help dialog
        if [[ $ACTION -ne 2 ]]; then
            break
        fi

        # Show help dialog
        HELP_INFO=""
        for (( i = 0; i < ${#BUNDLED_SOFTWARE[@]}; i += 9 )); do
            if [[ "${BUNDLED_SOFTWARE[i]}" == "$BUNDLED_DEFAULT" ]]; then
                if [[ -n "${BUNDLED_SOFTWARE[i+3]}" ]]; then
                    HELP_INFO="Commands: ${BUNDLED_SOFTWARE[i+3]}\n"
                fi
                if [[ -n "${BUNDLED_SOFTWARE[i+2]}" ]]; then
                    HELP_INFO="${HELP_INFO}Approximate size: ${BUNDLED_SOFTWARE[i+2]}\n"
                fi
                if [[ -n "${BUNDLED_SOFTWARE[i+5]}" ]]; then
                    HELP_INFO="${HELP_INFO}Est. minimum RAM: ${BUNDLED_SOFTWARE[i+5]}\n"
                fi
                if [[ -n "${BUNDLED_SOFTWARE[i+4]}" ]]; then
                    HELP_INFO="${HELP_INFO}\n${BUNDLED_SOFTWARE[i+4]}"
                else
                    HELP_INFO="${HELP_INFO}\nNo additional information is available at this time."
                fi
                break
            fi
        done
        dialog --clear \
            --backtitle "SHORK 486 Build Configurator" \
            --title "Help: $BUNDLED_DEFAULT" \
            --msgbox "$HELP_INFO" 12 $WIDTH
    done

    set_bundled_prereqs

    # Get option choices (486/586)
    OPTIONS_DEFAULT=""
    while true; do
        OPTIONS_FILTERED=()
        filter_options

        CHOICES=$(dialog --clear \
            --backtitle "SHORK 486 Build Configurator" \
            --title "Options" \
            --no-cancel \
            --help-button \
            --help-status \
            --default-item "$OPTIONS_DEFAULT" \
            --checklist "Select what other options to include. Selecting \"Help\" will explain what the selected item means for you and SHORK's system requirements.\n* This option would be included in a \"default\" build\n† This option has notable memory requirements" $HEIGHT $WIDTH 8 \
            "${OPTIONS_FILTERED[@]}" \
            2>&1 >/dev/tty)
        ACTION=$?

        SELECTED=" ${CHOICES//\"/} "
        if [[ $ACTION -eq 2 ]]; then
            OPTIONS_DEFAULT="${SELECTED# HELP }"
            OPTIONS_DEFAULT="${OPTIONS_DEFAULT%% *}"
            SELECTED=" ${SELECTED# HELP $OPTIONS_DEFAULT} "
        fi

        # Update INCLUDE_* vars
        for (( i = 0; i < ${#OPTIONS[@]}; i += 7 )); do
            NAME="${OPTIONS[i]}"
            VAR="${OPTIONS[i+6]}"
            if [[ "$SELECTED" == *" $NAME "* ]]; then
                declare -g "$VAR=true"
            else
                declare -g "$VAR=false"
            fi
        done

        # Only finish if not showing a help dialog
        if [[ $ACTION -ne 2 ]]; then
            break
        fi

        # Show help dialog
        HELP_INFO=""
        for (( i = 0; i < ${#OPTIONS[@]}; i += 7 )); do
            if [[ "${OPTIONS[i]}" == "$OPTIONS_DEFAULT" ]]; then
                if [[ -n "${OPTIONS[i+3]}" ]]; then
                    HELP_INFO="Commands: ${OPTIONS[i+3]}\n"
                fi
                if [[ -n "${OPTIONS[i+2]}" ]]; then
                    HELP_INFO="${HELP_INFO}Approximate size: ${OPTIONS[i+2]}\n"
                fi
                if [[ -n "${OPTIONS[i+5]}" ]]; then
                    HELP_INFO="${HELP_INFO}Est. minimum RAM: ${OPTIONS[i+5]}\n"
                fi
                if [[ -n "${OPTIONS[i+4]}" ]]; then
                    HELP_INFO="${HELP_INFO}\n${OPTIONS[i+4]}"
                else
                    HELP_INFO="${HELP_INFO}\nNo additional information is available at this time."
                fi
                break
            fi
        done
        dialog --clear \
            --backtitle "SHORK 486 Build Configurator" \
            --title "Help: $OPTIONS_DEFAULT" \
            --msgbox "$HELP_INFO" 12 $WIDTH
    done
fi



# Get include FreeDOS choice (+INCLUDE_DOSEMU2)
if [ "$INCLUDE_DOSEMU2" = true ]; then
    DEFAULT_FLAG=""
    if ! $INCLUDE_FREEDOS; then
        DEFAULT_FLAG="--defaultno"
    fi

    dialog --clear \
        --backtitle "SHORK 486 Build Configurator" \
        --title "Bundled FreeDOS environment" \
        $DEFAULT_FLAG \
        --yesno "Since SHORK includes DOS emulation, do you want to bundle a minimal FreeDOS environment? Choosing \"Yes\" includes a FreeDOS kernel, COMMAND.COM, DEBUG.COM, EDIT.EXE, MEM.EXE, MORE.EXE, MOVE.EXE and XCOPY.EXE (total ~0.5MiB).\n\nIf you choose \"No\", you will need to install or supply a DOS yourself to use DOS emulation. You can copy a preinstalled DOS to the \"payload/drive_c\" directory, and it will automatically be copied into SHORK's disk image. " \
        11 $WIDTH

    CHOICE=$?

    if [[ $CHOICE -eq 0 ]]; then
        INCLUDE_FREEDOS=true
    else
        INCLUDE_FREEDOS=false
    fi
else
    INCLUDE_FREEDOS=false
fi



check_advisors
check_conflicts
