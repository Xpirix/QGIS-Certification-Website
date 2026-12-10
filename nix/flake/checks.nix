{
  perSystem =
    {
      geoEnv,
      lib,
      pkgs,
      postgresql,
      pythonEnv,
      self',
      ...
    }:

    let
      qgis-certification = self'.packages.qgis-certification;
    in

    {
      checks = {
        django-tests = pkgs.runCommand "django-tests" (
          geoEnv
          // {
            nativeBuildInputs = [
              postgresql
              pythonEnv
            ];

            app = qgis-certification;
          }
        ) (builtins.readFile ../tests/django-tests.sh);
      }
      # A virtual machine needs KVM, so this one cannot run on darwin.
      // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
        nixos-service = pkgs.testers.runNixOSTest (
          import ../tests/nixos-service.nix { inherit postgresql qgis-certification; }
        );
      };
    };
}
