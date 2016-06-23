#!/usr/bin/python2
"nested vendor manager"
import sys, subprocess, logging as log

keep = {
	"github.com/docker/libcompose": [
#		"github.com/codegangsta/cli",
	],
}

log.basicConfig(format="%(asctime)s [%(levelname)s] %(message)s", level="INFO")

find = "find vendor/. -type d -name vendor -prune -print0"
log.info(find)
out = subprocess.check_output(["bash", "-c", find])
vendorList = [ e for e in out.split("\0") if e ]

if len(sys.argv) <= 1 or sys.argv[1] != "up":
	for v in vendorList:
		rm = "rm -rf " + v + "/{,.[^.]}*"
		log.info(rm)
		subprocess.call(["bash", "-c", rm])

	for k, vList in keep.items():
		for v in vList:
			checkout = "git -C vendor/%s/vendor checkout %s" % (k, v)
			log.info(checkout)
			subprocess.call(["bash", "-c", checkout])
else:
	for v in vendorList:
		checkout = "git -C %s checkout ." % v
		log.info(checkout)
		subprocess.call(["bash", "-c", checkout])

