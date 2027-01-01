#!/bin/sh
# Builds DiDa's engine, ffmpeg.exe (LGPL: no --enable-gpl, no x264), from Ubuntu's source packages.
# Needs: mingw-w64, nasm, make, and deb-src lines for apt.   sh desktop/engine/build.sh  → desktop/engine/out/ffmpeg.exe
# Sources of the copy in DiDa: ffmpeg 6.1.1-3ubuntu5 and openh264 2.4.1+dfsg-1, unchanged.
set -e
cd "$(dirname "$0")"; mkdir -p out src; cd src; P=$PWD/inst; rm -rf ff oh; mkdir ff oh
apt-get source --download-only ffmpeg openh264
tar xf ffmpeg_6.1.1.orig.tar.xz -C ff --strip-components=1; tar xf openh264_*.orig.tar.xz -C oh --strip-components=1
(cd oh; make -j4 OS=mingw_nt ARCH=x86_64 CC=x86_64-w64-mingw32-gcc CXX=x86_64-w64-mingw32-g++ AR=x86_64-w64-mingw32-ar PREFIX=$P USE_ASM=Yes install-static)
cd ff; PKG_CONFIG_PATH=$P/lib/pkgconfig ./configure --arch=x86_64 --target-os=mingw32 --cross-prefix=x86_64-w64-mingw32- --pkg-config=pkg-config --pkg-config-flags=--static --enable-libopenh264 --enable-static --disable-shared \
 --disable-doc --disable-ffplay --disable-ffprobe --disable-avdevice --disable-debug --disable-devices --disable-autodetect --enable-zlib --enable-schannel --enable-w32threads \
 --disable-encoders --enable-encoder=aac,libopenh264,webvtt,pcm_s16le --disable-decoder=libopenh264 --disable-muxers --enable-muxer=mp4,webvtt,null,mpegts --disable-hwaccels \
 --disable-filters --enable-filter=yadif,bwdif,scale,aresample,format,aformat,overlay,null,anull,setpts,asetpts,fps,idet,pan,volume,scale2ref,copy,acopy,trim,atrim,hflip,vflip,transpose \
 --extra-cflags="-I$P/include -O2" --extra-ldflags="-L$P/lib -static -s"
make -j4
cp ffmpeg.exe ../../out/
