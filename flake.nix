{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs:
    let
      system = "x86_64-linux";
      pkgs = import inputs.nixpkgs {
        inherit system;
        overlays = [ (import inputs.rust-overlay) ];
      };
      buildInputs = with pkgs; [
        wayland
        vulkan-loader
        libxkbcommon
      ];
    in
    {
      devShells.${system} = {
        default = pkgs.mkShell {
          inherit buildInputs;
          nativeBuildInputs = with pkgs; [
            cargo
            rustc
          ];
          LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath buildInputs;
        };
        windows = pkgs.mkShell {
          inherit buildInputs;
          nativeBuildInputs = [
            pkgs.rust-bin.stable.${pkgs.rustc.version}.minimal.override
            {
              targets = [ "x86_64-windows-pc-gnu" ];
            }
          ];
          LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath buildInputs;
        };
      };
    };
}
