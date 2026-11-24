{
  lib,
  osConfig,
  pkgs,
  ...
}: let
  cfg = osConfig.cestila;
  devops = cfg.bundles.devops;
  optLib = import ../../options/lib.nix {inherit lib;};

  cloudPackages = {
    gcp = [pkgs.google-cloud-sdk];
    firebase = [pkgs.firebase-tools];
    aws = [pkgs.awscli2];
    azure = [pkgs.azure-cli];
    huawei = [pkgs.huaweicloud-cli];
  };

  selectedCloudPkgs = lib.concatMap (c: cloudPackages.${c} or []) devops.clouds;
in {
  # Common DevOps and Sysadmin stack composed from configurable subgroups
  config = lib.mkIf (devops.tui.enable || devops.gui.enable) {
    home.packages = optLib.filterPackages cfg.packages.exclude (
      lib.optionals devops.kubernetes (with pkgs; [
        kubectl
        kubectx
        kubernetes-helm
        helmfile
        kustomize
        argocd
        stern
      ])
      ++ lib.optionals devops.iac (with pkgs; [
        terraform
        terragrunt
        tflint
        trivy
        ansible
        ansible-lint
        ansible-builder
        vault
        sops
        age
      ])
      ++ selectedCloudPkgs
      ++ lib.optionals devops.databases (with pkgs; [
        postgresql
        mariadb.client
        usql
        pgcli
        mycli
        harlequin
      ])
      ++ lib.optionals devops.networkTools (with pkgs; [
        nmap
        mtr
        iperf3
        httpie
        curlie
        gping
        doggo
        act
      ])
    );
  };
}
