#!/bin/bash
if [ -d "./artifact" ]; then
	ls -l artifact
	mkdir -p build
	cd build
	ls -1 ../artifact/ | grep -E "\.zip$" | while IFS= read -r file; do
		printf "Extracting \"${file}\"..."
		unzip "../artifact/${file}" && echo " done."
	done
	cd ..
else
	echo "No artifacts found."
fi