#!/bin/bash
echo "Options"
echo "--upgrade"
echo "--orphans"
echo "--quit"

if [[ "$1" == "--upgrade" ]]; then
	echo "Upgrading system"
	sudo pacman -Syu && paccache -rk2
	sudo pacman -Rs $(pacman -Qdtq)
	echo "Ready"
elif [[ "$1" == "--orphans" ]]; then
	echo "Orphans: "
	pacman -Qdt
else 
	echo "No valid argument"
fi

