#!/bin/bash
function init {
	#sudo apt install -y build-essential
	# Zig is installed via GitHub Actions
	sudo apt update
	sudo apt install -y --no-install-recommends tree cmake ninja-build pkg-config
	sudo apt install -y --no-install-recommends libx11-dev libxcursor-dev libxext-dev libxfixes-dev libxi-dev libxinerama-dev libxrandr-dev libxss-dev libxtst-dev libxkbcommon-dev
	sudo apt install -y --no-install-recommends libasound2-dev libaudio-dev libjack-jackd2-dev libpulse-dev libsndio-dev
	sudo apt install -y --no-install-recommends libegl1-mesa-dev libgl1-mesa-dev libgles2-mesa-dev
	sudo apt install -y --no-install-recommends libdbus-1-dev libdrm-dev libgbm-dev libibus-1.0-dev libudev-dev liburing-dev
	dpkg -L libx11-dev | grep '/libX11\.so$'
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

	rm -rf "dist-${tripleLTGC}" 2>/dev/null
	rm -rf "tree-${tripleLTGC}" 2>/dev/null

	#CC="zig cc -target ${tripleLLVM}" \
	#CXX="zig c++ -target ${tripleLLVM}" \
	CC="zig cc" \
	CXX="zig c++" \
	cmake -S . -B "dist-${tripleLTGC}" \
		-DCMAKE_ASM_COMPILER="$(command -v zig)" \
		-DCMAKE_ASM_COMPILER_ARG1="cc -target ${tripleLLVM}" \
		-DCMAKE_BUILD_TYPE=Release \
		-DCMAKE_INSTALL_PREFIX="$PWD/tree-${tripleLTGC}" \
		-DSDL_INSTALL=ON \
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
		-DSDL_WAYLAND=OFF \
		-DSDL_WAYLAND_LIBDECOR=OFF

	cmake --build "dist-${tripleLTGC}" --target all --parallel
	cmake --install "dist-${tripleLTGC}"

	cd "tree-${tripleLTGC}"
	zip -r9 "../dist/libsdl3-${tripleLTGC}.zip" .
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
