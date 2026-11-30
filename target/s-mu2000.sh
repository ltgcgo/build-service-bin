#!/bin/bash
function init {
	#sudo apt install -y build-essential
	# Zig is installed via GitHub Actions
	#sudo dpkg --add-architecture amd64
	#sudo dpkg --add-architecture arm64
	#sudo dpkg --add-architecture riscv64
	sudo apt update
	sudo apt install -y --no-install-recommends tree cmake pkg-config
	sudo apt install -y --no-install-recommends libasound2-dev
	sudo apt install -y --no-install-recommends libcairo2-dev libfontconfig-dev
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
	rm -rf "tree-${tripleLTGC}" 2>/dev/null

	local DEP_SDL_NAME="dep-libsdl3-${os}-${archLTGC}-${abi}"
	mkdir -p "$DEP_SDL_NAME"
	cd "$DEP_SDL_NAME"
	curl -Lo "libsdl3-dev.zip" "https://github.com/ltgcgo/build-service-bin/releases/download/build-libsdl3/libsdl3-${archLTGC}-${os}-${abi}.zip"
	unzip -qq "libsdl3-dev.zip" && rm "libsdl3-dev.zip"
	cd ..

	local DEP_SDL_ROOT="${PWD}/${DEP_SDL_NAME}"
	local DEP_SDL_PCONF="$(find "$DEP_SDL_ROOT" -name sdl3.pc -print -quit)"
	export PKG_CONFIG_PATH="$(dirname "$DEP_SDL_PCONF")${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
	echo "$PKG_CONFIG_PATH"

	pkg-config --variable=prefix sdl3
	pkg-config --cflags --libs sdl3

	sed -i 's|third_party/imgui/backends/imgui_impl_sdlrenderer3.cpp|third_party/imgui/backends/imgui_impl_sdlgpu3.cpp|' CMakeLists.txt

	#CC="zig cc -target ${tripleLLVM}" \
	#CXX="zig c++ -target ${tripleLLVM}" \
	CC="zig cc ${archOpti}" \
	CXX="zig c++ ${archOpti}" \
	cmake -S . -B "dist-${tripleLTGC}" \
		-DCMAKE_ASM_COMPILER="$(command -v zig)" \
		-DCMAKE_ASM_COMPILER_ARG1="cc -target ${tripleLLVM}" \
		-DCMAKE_BUILD_TYPE=Release \
		-DCMAKE_EXE_LINKER_FLAGS="-L${DEP_SDL_ROOT}/lib -Wl,-rpath,${DEP_SDL_ROOT}/lib"

	cmake --build "dist-${tripleLTGC}" --target gui --parallel
	cmake --build "dist-${tripleLTGC}" --target S-MU2000-vst3 S-MU2000-clap --parallel

	cp -r "${DEP_SDL_ROOT}/lib" "dist-${tripleLTGC}"
	cp -r "../blob/s-mu2000/"* "dist-${tripleLTGC}"
	cd "dist-${tripleLTGC}"
	tree .
	zip -r7 "../dist/smu2000-gui-${tripleLTGC}.zip" "lib" "gui" "libsmu2000_core.a" "s-mu2000"
	zip -r7 "../dist/smu2000-plugins-${tripleLTGC}.zip" "lib" "S-MU2000.clap" "S-MU2000.vst3" "libsmu2000_core.a"
	ls -lh "../dist/smu2000-gui-${tripleLTGC}.zip" "../dist/smu2000-plugins-${tripleLTGC}.zip"
	cd ..
}

init
mkdir -p build
if [ ! -d "source" ]; then
	git clone https://github.com/tarboh/S-MU2000.git source
fi
cd source
mkdir -p dist
build_triple $1 $2 $3 $4 $5
mv -v dist/* ../build/
cd ..
exit
