#!/usr/bin/env bash

if [ -d build ]; then
    rm -rf build
fi

if [ -e celeste.nes ]; then
    rm celeste.nes
fi

cmake -S . -B build
cmake --build build
