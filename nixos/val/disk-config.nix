{ lib, extraDisks ? false, ... }:
{
  disko.devices = {
    disk = {
      main = {
        device = "/dev/sda";
        type = "disk";
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              type = "EF00";
              size = "500M";
              priority = 1;
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [ "umask=0077" ];
              };
            };
            root = {
              size = "100%";
              priority = 2;
              content = {
                type = "mdraid";
                name = "root";
              };
            };
          };
        };
      };

      main2 = {
        device = "/dev/sdb";
        type = "disk";
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              type = "EF00";
              size = "500M";
              priority = 1;
              content = {
                type = "filesystem";
                format = "vfat";
              };
            };
            root = {
              size = "100%";
              priority = 2;
              content = {
                type = "mdraid";
                name = "root";
              };
            };
          };
        };
      };
    }
    // lib.optionalAttrs extraDisks {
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

    mdadm = {
      root = {
        type = "mdadm";
        level = 1;
        content = {
          type = "gpt";
          partitions.primary = {
            size = "100%";
            content = {
              type = "filesystem";
              format = "xfs";
              mountpoint = "/";
            };
          };
        };
      };
    };
  };
}
