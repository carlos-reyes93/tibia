{
  description = "Tibia FHS Launcher - NVIDIA/Vulkan/Wayland";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, utils }:
    utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };

        tibia-env = pkgs.buildFHSEnv {
          name = "tibia";

          targetPkgs = pkgs: with pkgs; [
            # Hardware Acceleration & Vulkan
            vulkan-loader
            vulkan-tools
            libglvnd
            egl-wayland
            mesa.drivers
            libdrm
            
            # Core System Dependencies
            glibc
            gcc-unwrapped.lib
            zlib
            openssl
            icu
            brotli
            libgpg-error
            
            # Graphical Interface (Flattened X11 & Wayland)
            wayland
            libGL
            libX11
            libXext
            libXcursor
            libXinerama
            libXi
            libXrandr
            libXrender
            libXcomposite
            libXdamage
            libXtst
            xcb-util-cursor
            libxkbcommon
            libxcb
            xcbutilimage
            xcbutilkeysyms
            xcbutilrenderutil
            xcbutilwm
            
            # Application Integration
            fontconfig
            freetype
            dbus
            nss
            nspr
            expat
            libuuid
            
            # Sound
            alsa-lib
            libpulseaudio
          ];

          # These variables bridge the FHS bubble to your RTX 3080 drivers
          profile = ''
            export LD_LIBRARY_PATH=/run/opengl-driver/lib:/run/opengl-driver-32/lib:$LD_LIBRARY_PATH
            export VK_ICD_FILENAMES=/run/opengl-driver/share/vulkan/icd.d/nvidia_icd.json
            export __EGL_VENDOR_LIBRARY_FILENAMES=/run/opengl-driver/share/glvnd/egl_vendor.d/10_nvidia.json
            export __GLX_VENDOR_LIBRARY_NAME=nvidia
            export GBM_BACKEND=nvidia-drm
          '';

          # This wrapper automatically applies the working flags
          runScript = pkgs.writeScript "tibia-launcher" ''
            #!/usr/bin/env bash
            if [ -f "./Tibia" ]; then
              echo "🛡️ Launching Tibia with Vulkan + XCB (XWayland) Flags..."
              QT_QPA_PLATFORM=xcb ./Tibia --engine 3 "$@"
            else
              echo "❌ Error: Tibia binary not found in $(pwd)"
              echo "Please run this flake from inside your Tibia installation folder."
              exec bash
            fi
          '';
        };
      in
      {
        # Run with 'nix run'
        packages.default = tibia-env;

        # Enter shell with 'nix develop'
        devShells.default = pkgs.mkShell {
          buildInputs = [ tibia-env ];
          shellHook = ''
            echo "🛡️ Tibia FHS Environment Loaded"
            echo "You can now run 'tibia' directly from this shell."
          '';
        };
      }
    );
}
