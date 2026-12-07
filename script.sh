#!/bin/bash

if [ -f celeste.nes ]; then
    rm celeste.nes
fi

if [ -d build ]; then
    rm -rf build
fi

cmake -S . -B build
cmake --build build
