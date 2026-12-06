{ inputs, ... }:
{
  imports = [
    inputs.nixvim.homeModules.nixvim
    ./options.nix
    ./core.nix
    ./git.nix
    ./tools.nix
    ./wsl.nix
    ./nvim
    ./shell/nushell.nix
    ./shell/tmux.nix
    ./shell/prompt.nix
  ];
}
