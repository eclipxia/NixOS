# Spring plugins that IntelliJ IDEA does not bundle (it already has Spring,
# Boot, Initializr, Data, Web, Security, Messaging, Modulith, Cloud, JPA and
# Lombok). Marketplace id in the comment; builds must match the IDE (263). Most
# need an IntelliJ IDEA Ultimate licence.
{ pkgs }:
let
  zip =
    {
      id,
      file,
      hash,
    }:
    pkgs.fetchzip {
      url = "https://plugins.jetbrains.com/files/${id}/${file}";
      inherit hash;
    };
in
[
  # 25302, Spring Debugger: beans, transactions and properties while debugging
  (zip {
    id = "25302";
    file = "1235281/spring-debugger-263.9005.22.zip";
    hash = "sha256-MvfZ8eVg9ZcOL8RbOcIvxJeY384+/Rk/ISK4yhfSWYg=";
  })
  # 19993, Spring WebSocket
  (zip {
    id = "19993";
    file = "1207437/spring-websocket-263.7307.112.zip";
    hash = "sha256-LN9AsdtgQb1MhB3OqqRI5D9cdKdCjC0qiouvCh6pXmU=";
  })
  # 20205, Spring Integration
  (zip {
    id = "20205";
    file = "1207356/spring-integration-core-263.7307.112.zip";
    hash = "sha256-jtoQeOkw1+UyCP8RFub/1klASUAiyfeL5nAvNRsJ/e8=";
  })
  # 18505, Spring Batch
  (zip {
    id = "18505";
    file = "1207451/spring-batch-263.7307.112.zip";
    hash = "sha256-O8t93vUmgWcfZZPO2OUzm59J+zkZ1ZounemMbiFopDQ=";
  })
  # 22807, Spring for GraphQL
  (zip {
    id = "22807";
    file = "1207450/spring-graphql-263.7307.112.zip";
    hash = "sha256-zMHGXDLphXxVsc6sxRP/Jzxbztg5nWf1bl4rPFpi6Hw=";
  })
  # 8097, GraphQL: Spring for GraphQL needs it
  (zip {
    id = "8097";
    file = "1224718/graphql-263.8311.30.zip";
    hash = "sha256-GnpEWlBsfP9TtG77ZHz5V8SAlw/zvaG52OLPkskBgmk=";
  })
  # 15075, JPA Buddy: entities, repositories and migrations
  (zip {
    id = "15075";
    file = "1207368/JPA_Buddy-263.7307.112.zip";
    hash = "sha256-7xDhOIiNbrRBlnkx0CY2MQ663FlfDxs5Emw9/7PEO8k=";
  })
]
