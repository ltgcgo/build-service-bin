#!/bin/bash
function init {
	#sudo apt install -y build-essential
	# Zig is installed via GitHub Actions
	#sudo dpkg --add-architecture amd64
	#sudo dpkg --add-architecture arm64
	#sudo dpkg --add-architecture riscv64
	sudo apt update
	sudo apt install -y --no-install-recommends tree cmake pkg-config
	sudo apt install -y --no-install-recommends libx11-dev libxcursor-dev libxext-dev libxfixes-dev libxi-dev libxinerama-dev libxrandr-dev libxss-dev libxtst-dev libxkbcommon-dev libwayland-dev
	sudo apt install -y --no-install-recommends libasound2-dev libaudio-dev libjack-jackd2-dev libpulse-dev libsndio-dev
	sudo apt install -y --no-install-recommends libegl1-mesa-dev libgl1-mesa-dev libgles2-mesa-dev
	sudo apt install -y --no-install-recommends libdbus-1-dev libdrm-dev libgbm-dev libibus-1.0-dev libudev-dev liburing-dev
	#sudo apt install -y --no-install-recommends libx11-dev:amd64 libxcursor-dev:amd64 libxext-dev:amd64 libxfixes-dev:amd64 libxi-dev:amd64 libxinerama-dev:amd64 libxrandr-dev:amd64 libxss-dev:amd64 libxtst-dev:amd64 libxkbcommon-dev:amd64
	#sudo apt install -y --no-install-recommends libx11-dev:arm64 libxcursor-dev:arm64 libxext-dev:arm64 libxfixes-dev:arm64 libxi-dev:arm64 libxinerama-dev:arm64 libxrandr-dev:arm64 libxss-dev:arm64 libxtst-dev:arm64 libxkbcommon-dev:arm64
	#sudo apt install -y --no-install-recommends libx11-dev:riscv64 libxcursor-dev:riscv64 libxext-dev:riscv64 libxfixes-dev:riscv64 libxi-dev:riscv64 libxinerama-dev:riscv64 libxrandr-dev:riscv64 libxss-dev:riscv64 libxtst-dev:riscv64 libxkbcommon-dev:riscv64
	#sudo apt install -y --no-install-recommends libasound2-dev:amd64 libaudio-dev:amd64 libjack-jackd2-dev:amd64 libpulse-dev:amd64 libsndio-dev:amd64
	#sudo apt install -y --no-install-recommends libasound2-dev:arm64 libaudio-dev:arm64 libjack-jackd2-dev:arm64 libpulse-dev:arm64 libsndio-dev:arm64
	#sudo apt install -y --no-install-recommends libasound2-dev:riscv64 libaudio-dev:riscv64 libjack-jackd2-dev:riscv64 libpulse-dev:riscv64 libsndio-dev:riscv64
	#sudo apt install -y --no-install-recommends libegl1-mesa-dev:amd64 libgl1-mesa-dev:amd64 libgles2-mesa-dev:amd64
	#sudo apt install -y --no-install-recommends libegl1-mesa-dev:arm64 libgl1-mesa-dev:arm64 libgles2-mesa-dev:arm64
	#sudo apt install -y --no-install-recommends libegl1-mesa-dev:riscv64 libgl1-mesa-dev:riscv64 libgles2-mesa-dev:riscv64
	#sudo apt install -y --no-install-recommends libdbus-1-dev:amd64 libdrm-dev:amd64 libgbm-dev:amd64 libibus-1.0-dev:amd64 libudev-dev:amd64 liburing-dev:amd64
	#sudo apt install -y --no-install-recommends libdbus-1-dev:arm64 libdrm-dev:arm64 libgbm-dev:arm64 libibus-1.0-dev:arm64 libudev-dev:arm64 liburing-dev:arm64
	#sudo apt install -y --no-install-recommends libdbus-1-dev:riscv64 libdrm-dev:riscv64 libgbm-dev:riscv64 libibus-1.0-dev:riscv64 libudev-dev:riscv64 liburing-dev:riscv64
	#dpkg -L libx11-dev | grep '/libX11\.so$'
}

function build_triple {
	#set -eo pipefail
	local os=$1
	local osCmake=$2
	local archLTGC=$3
	local archLLVM=$4
	local abi=$5
	local tripleLTGC="${archLTGC}-${os}-${abi}"
	local tripleLLVM="${archLLVM}-${os}-${abi}"
	local archOpti=""

	case "$archLTGC" in
		amd64)
			archOpti="-mcpu=x86_64_v2"
			;;
		arm64)
			archOpti="-mcpu=generic+v8_2a"
			;;
	esac

	rm -rf "dist-${tripleLTGC}" 2>/dev/null
	rm -rf "dep-${tripleLTGC}" 2>/dev/null

	#CC="zig cc -target ${tripleLLVM}" \
	#CXX="zig c++ -target ${tripleLLVM}" \
	CC="zig cc ${archOpti}" \
	CXX="zig c++ ${archOpti}" \
	cmake -S . -B "dist-${tripleLTGC}" \
		-DCMAKE_ASM_COMPILER="$(command -v zig)" \
		-DCMAKE_ASM_COMPILER_ARG1="cc -target ${tripleLLVM}" \
		-DCMAKE_BUILD_TYPE=Release \
		-DCMAKE_INSTALL_PREFIX="$PWD/dep-${tripleLTGC}" \
		-DCMAKE_POSITION_INDEPENDENT_CODE=ON \
		-DSDL_INSTALL=ON \
		-DSDL_RELOCATABLE=ON \
		-DSDL_SHARED=ON \
		-DSDL_STATIC=ON \
		-DSDL_DBUS=ON \
		-DSDL_IBUS=ON \
		-DSDL_KMSDRM=ON \
		-DSDL_LIBUDEV=ON \
		-DSDL_LIBURING=ON \
		-DSDL_OPENGL=ON \
		-DSDL_SNDIO=ON \
		-DSDL_ALSA=ON \
		-DSDL_PULSEAUDIO=ON \
		-DSDL_JACK=ON \
		-DSDL_PIPEWIRE=OFF \
		-DSDL_X11=ON \
		-DSDL_WAYLAND=ON \
		-DSDL_WAYLAND_LIBDECOR=OFF

	cmake --build "dist-${tripleLTGC}" --target all --parallel
	cmake --install "dist-${tripleLTGC}"

	cd "dep-${tripleLTGC}"
	zip -r7 "../dist/libsdl3-${tripleLTGC}.zip" .
	ls -lh "../dist/libsdl3-${tripleLTGC}.zip"
	cd ..
}

init
mkdir -p build
if [ ! -d "source" ]; then
	git clone https://github.com/libsdl-org/SDL.git source
fi
cd source
# Follows Debian 13
git checkout release-3.2.10
mkdir -p dist
build_triple $1 $2 $3 $4 $5
mv -v dist/* ../build/
cd ..
exit
