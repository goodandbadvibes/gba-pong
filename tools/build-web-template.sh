#!/usr/bin/env bash
# Builds a trimmed single-threaded Godot 4.7.2 web release template for Ponger.
# The game only needs 2D drawing, GDScript, audio, input and ConfigFile, so 3D, physics,
# navigation, XR, advanced GUI and every module it never touches are left out.
# Output: $TOOLCHAIN/godot/bin/godot.web.template_release.wasm32.nothreads.zip, which goes to
# export_templates/web_release_trimmed.zip (the Web preset uses it).
# The engine is built with deprecated=no: use current APIs (e.g. Color(r / 255.0, ...), not Color8).
set -euo pipefail
# TOOLCHAIN: a folder with emsdk/ (Emscripten 4.0.20) and godot/ (Godot source at 4.7.2-stable).
ROOT="${TOOLCHAIN:-/c/work/AI/toolchain}"
export EMSDK_PYTHON="${EMSDK_PYTHON:-/c/Users/itezo/AppData/Local/Programs/Python/Python312/python.exe}"
PY="$EMSDK_PYTHON"
# shellcheck disable=SC1091
source "$ROOT/emsdk/emsdk_env.sh" > /dev/null
cd "$ROOT/godot"
emcc --version | head -1

# The only module the game needs is gdscript: it draws its own pixel font (so no text server,
# fonts or freetype) and never goes online (no mbedtls). Everything else goes.
OFF=(freetype mbedtls text_server_fb astcenc basis_universal bcdec betsy bmp camera csg cvtt dds enet etcpak fbx glslang gltf
  godot_physics_2d godot_physics_3d gridmap hdr interactive_music jolt_physics jpg jsonrpc ktx
  lightmapper_rd meshoptimizer mobile_vr mono mp3 msdfgen multiplayer navigation_2d navigation_3d
  noise objectdb_profiler ogg openxr raycast regex svg text_server_adv tga theora tinyexr upnp
  vhacd visual_shader vorbis webp webrtc websocket webxr xatlas_unwrap zip)
MODS=()
for m in "${OFF[@]}"; do MODS+=("module_${m}_enabled=no"); done

"$PY" -m SCons platform=web target=template_release threads=no \
  optimize=size_extra lto=full production=yes debug_symbols=no deprecated=no \
  disable_3d=yes disable_advanced_gui=yes disable_physics_2d=yes disable_physics_3d=yes \
  disable_navigation_2d=yes disable_navigation_3d=yes disable_xr=yes \
  minizip=no brotli=no "${MODS[@]}" -j"$(nproc)" "$@"
ls -la bin/
