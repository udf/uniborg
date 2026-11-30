{
  description = "Uniborg Telegram bot framework";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    {
      self,
      nixpkgs,
    }:
    let
      inherit (nixpkgs) lib;
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          pythonPkg = (
            pkgs.python3.withPackages (
              ps: with ps; [
                # uniborg core
                telethon
                jsonpickle
                # plugins
                pillow
                ffmpeg-python
                numpy
                aiohttp
                mutagen
                hachoir
              ]
            )
          );
        in
        {
          default = pkgs.mkShell {
            packages = [
              pythonPkg
            ];
            shellHook = ''
              export NIX_PYTHON_PATH="${lib.getExe pythonPkg}"
            '';
          };
        }
      );
    };
}
