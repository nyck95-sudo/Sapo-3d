#!/bin/bash
# Gera sapo3d.pkg a partir de source/main.c (rodar dentro do container ps3dev)
set -e

export PS3DEV=${PS3DEV:-/usr/local/ps3dev}
export PSL1GHT=${PSL1GHT:-$PS3DEV}
export PATH=$PATH:$PS3DEV/bin:$PS3DEV/ppu/bin:$PS3DEV/spu/bin

APPID=SAPO30000
CONTENTID=UP0001-${APPID}_00-0000000000000000

ppu-gcc -O2 -Wall -mcpu=cell \
  -I$PSL1GHT/ppu/include -I$PS3DEV/portlibs/ppu/include \
  source/main.c -o sapo3d.elf \
  -L$PSL1GHT/ppu/lib -L$PS3DEV/portlibs/ppu/lib \
  -lrsx -lgcm_sys -lio -lsysutil -lrt -llv2 -lm

ppu-strip sapo3d.elf -o sapo3d_strip.elf
sprxlinker sapo3d_strip.elf

rm -rf pkg
mkdir -p pkg/USRDIR
make_self_npdrm sapo3d_strip.elf pkg/USRDIR/EBOOT.BIN $CONTENTID
sfo.py --title "Sapo 3D" --appid $APPID -f $PS3DEV/bin/sfo.xml pkg/PARAM.SFO
pkg.py --contentid $CONTENTID pkg/ sapo3d.pkg

echo "OK: sapo3d.pkg gerado"
