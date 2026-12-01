{ self }:
{ config, lib, pkgs, ... }:
let
  cfg = config.programs.avante;
in
{
  options.programs.avante = {
    enable = lib.mkEnableOption "Avante for Neovim";
  };

  config = lib.mkIf cfg.enable {
    programs.neovim = {
      enable = lib.mkDefault true;
      plugins = [
        pkgs.vimPlugins.nui-nvim
        self.packages.${pkgs.system}.avante-nvim
      ];
      extraLuaConfig = ''
        require("avante").setup()
      '';
    };
  };
}
