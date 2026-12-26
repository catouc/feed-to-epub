{ config, lib, pkgs, ... }:
with lib;
  let cfg = config.mytube;
in
{
  options.feed-to-epub = {
    enable = lib.mkEnableOption "Enable the feed to epub service";

    workingDir = lib.mkOption {
      type = lib.types.path;
      default = /var/feed-to-epub/db;
      description = "The directory for the DB to run";
    };

    user = lib.mkOption {
      type = lib.types.str;
      default = "feed-to-epub";
      description = "Name of the user and group that are used for the service";
    };

    group = lib.mkOption {
      type = lib.types.str;
      default = "feed-to-epub";
      description = "Name of the group to use for the systemd unit";
    };

    extraGroups = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      description = "Extra groups to attach to the user";
    };

    settings = lib.mkOption {
      type = lib.types.attrs;
      default = {};
      description = "List of feeds we want to pull";
    };
  };

  config = lib.mkIf cfg.enable {
    users.groups."${cfg.group}" = {};
    users.users."${cfg.user}" = {
      isSystemUser = true;
      group = cfg.group;
      extraGroups = cfg.extraGroups;
    };

    environment.etc."/feed-to-epub/config.toml" = {
      source = pkgs.writers.writeTOML "config.toml" cfg.settings;
    };

    systemd.services.feed-to-epub = {
      serviceConfig = {
        Type = "simple";
        ExecStart = "${pkgs.feed-to-epub}/bin/feed-to-epub --config /etc/feed-to-epub/config.toml";
        User = cfg.user;
        Group = cfg.group;
        WorkingDirectory = cfg.workingDir;

        CapabilityBoundingSet="";
        LockPersonality="yes";
        NoNewPrivileges = true;
        PrivateDevices = "yes";
        PrivateTmp = "yes";
        PrivateUsers="yes";
        ProcSubset="pid";
        ProtectClock="yes";
        ProtectControlGroups = "strict";
        ProtectHome="yes";
        ProtectHostname="yes";
        ProtectKernelLogs="yes";
        ProtectKernelModules = "yes";
        ProtectKernelTunables = "yes";
        ProtectProc="invisible";
        ProtectSystem = "strict";
        ReadWritePaths="${cfg.workingDir}";
        RemoveIPC="yes";
        RestrictNamespaces="yes";
        RestrictRealtime="yes";
        RestrictSUIDSGID = "yes";
        SystemCallErrorNumber="EPERM";
        SystemCallFilter="@system-service";
        SystemCallArchitectures="native";
      };
    };
  };
}
