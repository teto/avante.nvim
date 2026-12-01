{ self }:
{ config, lib, pkgs, ... }:
let
  cfg = config.programs.avante;
  mcphubCfg = cfg.mcphub;

  # See https://ravitemer.github.io/mcphub.nvim/extensions/avante.html
  mcphubLuaConfig = ''
    require("mcphub").setup({
      ${lib.optionalString (mcphubCfg.hubPackage != null) ''
        cmd = "${lib.getExe mcphubCfg.hubPackage}",
      ''}
      extensions = {
        avante = {
          make_slash_commands = true,
        },
      },
    })
  '';

  # Merged into vim.g.avante so that users can still set their own options.
  avanteMcphubConfig = ''
    vim.g.avante = vim.tbl_deep_extend("force", vim.g.avante or {}, {
      system_prompt = function()
        local hub = require("mcphub").get_hub_instance()
        return hub and hub:get_active_servers_prompt() or ""
      end,
      custom_tools = function()
        return {
          require("mcphub.extensions.avante").mcp_tool(),
        }
      end,
    })
  '';
in
{
  options.programs.avante = {
    enable = lib.mkEnableOption "Avante for Neovim";

    mcphub = {
      enable = lib.mkEnableOption ''
        the mcphub.nvim integration, which exposes MCP servers to Avante
        (adds the `mcp` tool, the active servers prompt and slash commands)
      '';

      package = lib.mkPackageOption pkgs.vimPlugins "mcphub-nvim" { };

      hubPackage = lib.mkOption {
        type = lib.types.nullOr lib.types.package;
        default = null;
        description = ''
          Package providing the `mcp-hub` executable used by mcphub.nvim.
          When null, mcphub.nvim looks up `mcp-hub` in `PATH`.
        '';
      };
    };
  };

  config = lib.mkIf cfg.enable {
    programs.neovim = {
      enable = lib.mkDefault true;
      plugins = [
        pkgs.vimPlugins.nui-nvim
        self.packages.${pkgs.stdenv.hostPlatform.system}.avante-nvim
      ] ++ lib.optional mcphubCfg.enable mcphubCfg.package;
      extraLuaConfig = lib.mkIf mcphubCfg.enable (mcphubLuaConfig + avanteMcphubConfig);
    };
  };
}
