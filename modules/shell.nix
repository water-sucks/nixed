{inputs, ...}: let
  commonEnv = {
    USE_OPENTOFU = 1;
    AUTHENTIK_URL = "https://auth.snare.dev";
    VAULT_ADDR = "https://secrets.int.snare.dev";
    BAO_ADDR = "https://secrets.int.snare.dev";
  };
in {
  perSystem = {
    pkgs,
    system,
    ...
  }: {
    devShells = let
      inherit (inputs) nixago;

      nvfetcherConfigs = import ./nixago/nvfetcher.nix {inherit pkgs;};
      lefthookConfig = import ./nixago/lefthook.nix {inherit pkgs;};
      statixConfig = import ./nixago/statix.nix;
      treefmtConfig = import ./nixago/treefmt.nix {inherit pkgs;};
      nixagoConfigs =
        nvfetcherConfigs
        ++ [
          lefthookConfig
          statixConfig
          treefmtConfig
        ];
    in {
      default = pkgs.mkShellNoCC ({
          name = "nixed-shell";
          packages = with pkgs; [
            age
            sops
            treefmt
            lefthook
            nvfetcher
            git-crypt
            prettier
            openbao
          ];
          shellHook = ''
            ${(nixago.lib.${system}.makeAll nixagoConfigs).shellHook}
            ${pkgs.lefthook}/bin/lefthook install
          '';
        }
        // commonEnv);

      terraform = pkgs.mkShellNoCC ({
          name = "nixed-terraform-shell";
          packages = with pkgs; [
            lefthook
            opentofu
            vultr-cli
            (pkgs.writeShellScriptBin "terraform" ''
              "${lib.getExe opentofu}" "$@"
            '')
            openbao
          ];
        }
        // commonEnv);
    };
  };
}
