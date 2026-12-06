{ ... }:

{
  programs.bash = {
    enable = true;

    shellAliases = {

      # NixOS configuration
      nixshowtree = "find /etc/nixos-config -type f | sort";
      nixconfigs = "find /etc/nixos-config/configs -type f | sort";
      nixhome = "find /etc/nixos-config/home -type f | sort";
      nixhosts = "find /etc/nixos-config/hosts -type f | sort";
      nixmodules = "find /etc/nixos-config/modules -type f | sort";
      rwall = " bash ~/.config/quickshell/wallpaper/cache.sh ~/.config/quickshell/wallpaper";

      nixtree = "tree /etc/nixos-config";

      # NixOS rebuild
      #nixrebsw = "sudo nixos-rebuild switch --flake /etc/nixos-config#$HOSTNAME";
      nixrebsw = "sudo NIXOS_HARDWARE_CONFIG=/etc/nixos/hardware-configuration.nix nixos-rebuild switch --flake /etc/nixos-config#$HOSTNAME --impure";
      nixcheck = "NIXOS_HARDWARE_CONFIG=/etc/nixos/hardware-configuration.nix nix flake check /etc/nixos-config --impure";

      # Git branches
      nixmain = "cd /etc/nixos-config && git switch main";
      nixtesting = "cd /etc/nixos-config && git switch testing";
      nixshow = "cd /etc/nixos-config && git branch --show-current";
      nixbranchlist = "cd /etc/nixos-config && git branch -vv";

      # Git logs
      nixlogmain = "cd /etc/nixos-config && git log --oneline main";
      nixlogtesting = "cd /etc/nixos-config && git log --oneline testing";

      nixlogtestingto = "cd /etc/nixos-config && git log --oneline unstable..testing";

      nixpackagecommits = "cd /etc/nixos-config && git log --oneline -- flake.nix flake.lock";

      # Git comparisons
      nixdiffmain = "cd /etc/nixos-config && git diff main..HEAD";
      nixdifftesting = "cd /etc/nixos-config && git diff testing..HEAD";

      nixdifftestingunstable = "cd /etc/nixos-config && git diff --name-status unstable..testing";

      # Git sync
      nixsync = "cd /etc/nixos-config && git cherry-pick";

      nixshowcommit = "cd /etc/nixos-config && git show --stat --oneline";

      # Branch synchronization
      nixsynctesting = "cd /etc/nixos-config && git switch testing && git reset --hard main && git push --force-with-lease origin testing";

      nixmerge = "cd /etc/nixos-config && git switch main && git merge testing && git push origin main";

      # Push NixOS config and nvim config
      # nixpush = "cd /etc/nixos-config && git switch main && git push origin main && git subtree push --prefix=configs/nvim nvim main";

      # Hardware / networking
      ethup = "sudo nmcli device connect enp4s0";

      codiumpull = "~/Projects/vscodium-config/sync.sh pull";
      codiumapply = "~/Projects/vscodium-config/sync.sh push";
      codiumformat = "npx prettier --write ~/Projects/vscodium-config/settings.json";
      codiumdiff = "git -C ~/Projects/vscodium-config diff";
      codiumpush = "~/Projects/vscodium-config/sync.sh pull && git -C ~/Projects/vscodium-config add -A && git -C ~/Projects/vscodium-config commit -m 'update settings' && git -C ~/Projects/vscodium-config push";
    };

    initExtra = ''
      # ─────────────────────────────────────────────
      # Environment
      # ─────────────────────────────────────────────

      export EDITOR=nvim

      # ─────────────────────────────────────────────
      # Startup
      # ─────────────────────────────────────────────

      fastfetch

      # ─────────────────────────────────────────────
      # Nix configuration
      # ─────────────────────────────────────────────

      nixwelp() {
        nvim /etc/nixos-config/hosts/common.nix
      }

      # ─────────────────────────────────────────────
      # Git push helpers
      # ─────────────────────────────────────────────

      nixpush() {
        cd /etc/nixos-config || return
        git status
        git add .
        read -rp "Commit message: " msg
        git commit -m "$msg" && git push
      }

      nixpushtesting() {
        cd /etc/nixos-config || return
        git switch testing || return
        git status
        git add .
        read -rp "Commit message: " msg
        git commit -m "$msg" && git push origin testing
      }

      #extra
            decrypt() {
        if [ -z "$1" ]; then
          echo "Usage: decrypt <partition>"
          echo "Example: decrypt sdc2"
          return 1
        fi

        udisksctl unlock -b "/dev/$1"
      }

      # ─────────────────────────────────────────────
      # Nested configs (git subtrees)
      # Add a folder path here. Repo name = <folder>-config
      # ─────────────────────────────────────────────

      nix_gh_owner="KeanBP36"
      nix_gh_visibility="--public" 

      nix_subtrees=(
        "configs/nvim"
        "configs/quickshell/bar"
        "configs/emacs"
        "configs/rofi"
        "configs/hyprlock"
      )

      nixpushall() {
        cd /etc/nixos-config || return
        git status --short
        git add .

        if git diff --cached --quiet; then
          echo "Nothing new to commit, pushing what already exists."
        else
          read -rp "Commit message: " msg
          git commit -m "$msg" || return
        fi

        git push || return

        current=$(git branch --show-current)
        if [ "$current" != "main" ]; then
          echo "On '$current', so skipping nested configs. Merge to main first (nixmerge)."
          return
        fi

        if ! command -v gh >/dev/null 2>&1; then
          echo "gh is not installed, so missing repos can't be created."
        fi

        for prefix in "''${nix_subtrees[@]}"; do
          name=$(echo "''${prefix#configs/}" | tr '/' '-')
          repo="$name-config"
          url="git@github.com:$nix_gh_owner/$repo.git"

          if command -v gh >/dev/null 2>&1 && ! gh repo view "$nix_gh_owner/$repo" >/dev/null 2>&1; then
            echo "Creating $nix_gh_owner/$repo"
            gh repo create "$nix_gh_owner/$repo" $nix_gh_visibility \
              || { echo "FAILED to create $repo"; continue; }
          fi

          echo "Pushing $prefix -> $url"
          sha=$(git subtree split --prefix="$prefix") \
            || { echo "FAILED to split $prefix"; continue; }
          git push "$url" "$sha:refs/heads/main" || echo "FAILED: $prefix"
        done
      }

      # ─────────────────────────────────────────────
      # Terminal
      # ─────────────────────────────────────────────

      ctrl_l_fastfetch() {
        clear
        fastfetch
      }

      bind -x '"\C-l":ctrl_l_fastfetch'
    '';
  };
}
