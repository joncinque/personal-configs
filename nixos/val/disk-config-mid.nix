{ lib, ... }:
{
  disko.devices = {
    disk = {
      nvme0n1 = {
        device = "/dev/nvme0n1";
        type = "disk";
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              type = "EF00";
              size = "512M";
              priority = 1;
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
              };
            };
            root = {
              size = "100%";
              priority = 2;
              content = {
                type = "filesystem";
                format = "xfs";
                mountpoint = "/";
              };
            };
          };
        };
      };

      nvme1n1 = {
        device = "/dev/nvme1n1";
        type = "disk";
        content = {
          type = "gpt";
          partitions = {
            data2 = {
              size = "100G";
              priority = 1;
              content = {
                type = "filesystem";
                format = "xfs";
                mountpoint = "/data2";
              };
            };
            accounts = {
              size = "100%";
              priority = 2;
              content = {
                type = "filesystem";
                format = "xfs";
                mountpoint = "/ledger";
              };
            };
          };
        };
      };
    };
  };
}
