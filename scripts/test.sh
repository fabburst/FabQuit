#!/bin/sh
# Lance tous les tests (calculs sans interface).
cd "$(dirname "$0")/.." && swift test "$@"
