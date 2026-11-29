#!/bin/bash
function init {
	#sudo apt install -y build-essential
	# Zig is installed via GitHub Actions
	sudo apt install -y --no-install-recommends tree cmake pkgconfig
	sudo apt install -y --no-install-recommends libsdl3-dev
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

	CC="zig cc -target ${tripleLLVM}" \
	CXX="zig c++ -target ${tripleLLVM}" \
	cmake -S . -B "dist-${tripleLTGC}" \
		-DCMAKE_SYSTEM_NAME="${osCmake}" \
		-DCMAKE_SYSTEM_PROCESSOR="${archLLVM}" \
		-DCMAKE_ASM_COMPILER="$(command -v zig)" \
		-DCMAKE_ASM_COMPILER_ARG1="cc -target ${tripleLLVM}" \
		-DCMAKE_BUILD_TYPE=Release \
		-DCMAKE_INSTALL_PREFIX="$PWD/tree-${tripleLTGC}" \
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
