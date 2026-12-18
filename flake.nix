{
 description = "A small MCP server in lean 4: work as a state machine over a clock";

 inputs.nixpkgs.url = " github: NixOS/ nixpkgs/ nixos-25.05";

 outputs = { self, nixpkgs }:
  let
   systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
   forAllSystems = f : nixpkgs.lib. genAttrs systems (system: f nixpkgs. legacyPackages. ${system});
  in {
   devShells = forAllSystems (pkgs: pkgs.mkShell {
    packages = [ pkgs.lean4 ];
    shellHook = ''
     echo " lean4- microc: $( lean -- version)"
    '';
   });

   packages = forAllSystems (pkgs:
    let src = pkgs.lib. cleanSource ./.;
    in {
     default = pkgs. stdenv.mkDerivation {
      pname = " lean4- microc";
      version = " 0.1.0";
      inherit src;
      native Build Inputs = [ pkgs. lean4 ];
      buildPhase = ''
       lake build
      '';
      installPhase = ''
       mkdir -p $out/ bin $out/ share/ lean4- microc
       cp -r . $ out/ share/ lean4- microc
       printf '#!/bin/sh\nexec lake -- dir $out/ share/ lean4- microc exe microc "$ @"\n' > $out/ bin/ microc
       chmod +x $ out/ bin/ microc
      '';
     };
    });
  };
}
