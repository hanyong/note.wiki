#!/bin/bash
# multistrap target environment second stage configure
set -e
export DEBIAN_FRONTEND=noninteractive DEBCONF_NONINTERACTIVE_SEEN=true
export LC_ALL=C LANGUAGE=C LANG=C
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
#cat multistrap.log | sed '1,/^After this operation/ d' | grep -P '^Get:\d+' | awk '{print $5}' > packages.txt
afterDpkg=false
cat packages.txt | while read line ; do
	if test -z "${line}" ; then
		continue
	fi
	if ! "${afterDpkg}" ; then
		echo ">>>> process ${line}"
		for e in ${line} ; do
			if test -e /var/lib/dpkg/info/"${e}".preinst ; then
				echo ">> preinst ${e}"
				/var/lib/dpkg/info/"${e}".preinst install
			fi
			if test "${e}" = "dpkg" ; then
				afterDpkg=true
			fi
		done
		echo ">> configure ${line}"
		dpkg --configure ${line}
	else
		echo ">>>> install ${line}"
		debList=()
		for e in ${line} ; do
			debList=( "${debList[@]}" /var/cache/apt/archives/"${e}"_*.deb )
		done
		dpkg -i "${debList[@]}"
	fi
done
#dpkg --configure -a
