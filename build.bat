@echo off
if exist celeste.nes del /f /q celeste.nes
if exist build rmdir /s /q build
cmake -S . -B build
cmake --build build
