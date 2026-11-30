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
            # Raid setup, never got this to work
            #ESP = {
              #type = "EF00";
              #size = "512M";
              #priority = 1;
              #content = {
                #type = "filesystem";
                #format = "vfat";
              #};
            #};
            root = {
              size = "100%";
              priority = 1;
              # Raid setup, never got this to work
              #priority = 2;
              #content = {
                #type = "mdraid";
                #name = "root";
              #};
              content = {
                type = "filesystem";
                format = "xfs";
                mountpoint = "/";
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
              size = "512M";
              priority = 1;
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
              };
            };
            # Raid setup, never got this to work
            #root = {
              #size = "100%";
              #priority = 2;
              #content = {
                #type = "mdraid";
                #name = "root";
              #};
            #};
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

    # Raid setup, never got this to work
    #mdadm = {
      #root = {
        #type = "mdadm";
        #level = 1;
        #content = {
          #type = "filesystem";
          #format = "xfs";
          #mountpoint = "/";
        #};
      #};
    #};
  };
}
