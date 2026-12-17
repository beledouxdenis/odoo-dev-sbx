#!/bin/bash
set -e

useradd -m odoo
service postgresql start
trap 'service postgresql stop' EXIT
runuser -u postgres -- createuser --createdb odoo
runuser -u odoo -- "$@"
