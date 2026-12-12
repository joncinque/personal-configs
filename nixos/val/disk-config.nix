{ lib, extraDisks ? false, ... }:
{
  disko.devices = {
    disk = {
      boot = {
        device = "/dev/sda";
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
    }
    // lib.optionalAttrs extraDisks {
      boot2 = {
        device = "/dev/sdb";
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
                mountpoint = "/boot2";
              };
            };
            root2 = {
              size = "100%";
              priority = 2;
              content = {
                type = "filesystem";
                format = "xfs";
                mountpoint = "/root2";
              };
            };
          };
        };
      };

      nvme0n1 = {
        device = "/dev/nvme0n1";
        type = "disk";
        content = {
          type = "gpt";
          partitions = {
            data = {
              size = "250G";
              priority = 1;
              content = {
                type = "filesystem";
                format = "xfs";
                mountpoint = "/data";
              };
            };
            accounts = {
              size = "100%";
              priority = 2;
              content = {
                type = "filesystem";
                format = "xfs";
                mountpoint = "/accounts";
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
              size = "250G";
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
