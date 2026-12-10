#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT

"${CC:-cc}" -std=c11 -Wall -Wextra -Werror -I Sources/CrestC/include \
    -c Tests/BridgeTests/main.c -o "$build/consumer.o"
"${CXX:-c++}" -std=c++20 -Wall -Wextra -Werror \
    -I Sources/CrestC/include -I Sources/CrestCore/include \
    Sources/CrestCore/Meter.cpp Sources/CrestC/CrestC.cpp "$build/consumer.o" \
    -o "$build/test-c-abi"
"$build/test-c-abi"
echo "C ABI checks passed."
