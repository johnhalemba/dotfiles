# home-manager, shared by every machine (NixOS now, nix-darwin Macs later): CLI tools and the
# links that stow made. Links point into the checked-out repo (mkOutOfStoreSymlink), not into
# the Nix store, so configs stay editable in place and changes apply without a rebuild, exactly
# like with stow. Only adding or removing a link needs `nh os switch`.
{
  config,
  pkgs,
  ...
}:
let
  dot = "${config.home.homeDirectory}/dotfiles";
  link = path: config.lib.file.mkOutOfStoreSymlink "${dot}/${path}";
in
{
  home.stateVersion = "26.11"; # like system.stateVersion: set once, never bump
  programs.home-manager.enable = true;

  # ---------- Links (the stow packages) ----------
  home.file = {
    # zsh: ~/.zshenv sets ZDOTDIR=~/.config/zsh
    ".zshenv".source = link "zsh/.zshenv";
    # tmux helpers
    ".local/bin/clip-copy".source = link "tmux/.local/bin/clip-copy";
    ".local/bin/tmux-sessionizer".source = link "tmux/.local/bin/tmux-sessionizer";
    # one theme for the whole machine, from prefs/<hostname>
    ".local/bin/theme".source = link "theme/.local/bin/theme";
  };
  xdg.configFile = {
    "zsh".source = link "zsh/.config/zsh";
    "direnv".source = link "direnv/.config/direnv";
    "nvim".source = link "nvim/.config/nvim";
    "ghostty".source = link "ghostty/.config/ghostty";
    "git".source = link "git/.config/git";
    "tmux".source = link "tmux/.config/tmux";
    # k9s and gowall write their own files next to these, so only these are linked
    "k9s/skins".source = link "k9s/.config/k9s/skins";
    "gowall/config.yml".source = link "gowall/.config/gowall/config.yml";
  };

  # ---------- CLI tools (packages-fedora.txt "Shell" + "Kubernetes / Azure") ----------
  home.packages = with pkgs; [
    # shell
    neovim
    eza
    bat
    fd
    fzf
    zoxide
    ripgrep
    git
    gh
    delta
    jq
    yq-go
    direnv
    tmux
    starship
    tree-sitter
    gcc # Neovim's treesitter compiles parsers with it
    gnumake
    unzip
    htop
    rsync
    gowall
    libsecret # secret-tool: secret-set, use_secret
    # Kubernetes / Azure / Terraform
    kubectl
    kubernetes-helm
    k9s
    fluxcd
    kubelogin
    krew
    tenv
    tflint
    azure-cli
  ];
}
