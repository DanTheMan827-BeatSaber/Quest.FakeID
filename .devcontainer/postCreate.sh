#!/bin/bash
# Update any submodules recursively
git submodule update --init --recursive

# Resolve the NDK requested by qpm2.json and restore the dependencies.
qpm2 config ndk-path /ndk/
qpm2 ndk resolve -d
qpm2 restore
