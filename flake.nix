{
  description = "NixOS (WSL) + Home Manager declarative dotfiles";

  inputs = {
    # パッケージのリポジトリ
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nixos-wsl.url = "github:nix-community/NixOS-WSL/main";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs: {
    nixosConfigurations = {
      # WSL環境用
      wsl = inputs.nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          inputs.home-manager.nixosModules.default # Home Managerを有効化
          inputs.nixos-wsl.nixosModules.default # WSL公式モジュール
          ./modules/common.nix # 共通設定
          ./hosts/wsl/configuration.nix # WSL個別設定
        ];
      };

      /* WSL以外の環境用
      others = inputs.nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./modules/common.nix
          ./hosts/others/configuration.nix
          ./hosts/others/hardware-configuration.nix
        ];
      };
      */

    };
  };
}
