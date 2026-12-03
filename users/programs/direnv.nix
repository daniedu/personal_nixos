{ pkgs, inputs, ... }:
{
  programs.direnv = {
    enable = true;
    enableFishIntegration = true;
    nix-direnv.enable = true;
    # This block injects environment variables directly into direnv's engine
    config = {
      global = {
        warn_timeout = "0s"; # This natively silences the "taking a while" warning on modern direnv
      };
    };

    stdlib = ''
      export DIRENV_WARN_TIMEOUT=0 # Fallback option to guarantee silence

      # devenv 2.x ships its own direnv integration; `print-dev-env` was
      # replaced by `direnv-export` in 2.0.
      eval "$(devenv direnvrc)"
    '';
  };

  home.packages = [
    inputs.devenv.packages."${pkgs.system}".devenv
    pkgs.nixfmt
  ];
}
