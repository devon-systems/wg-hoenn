let
  prefixLength = 24;
  listenPort = 51821;
in {
  inherit prefixLength listenPort;
  subnet = "10.254.1.0/${toString prefixLength}";
  domain = "hoenn";
  hub = "sunnyshore";
  endpoint = "40.160.83.152:${toString listenPort}";
  nodes = {
    fallarbor = {
      address = "10.254.1.11";
      publicKey = "hlCr60vW1aqMvWygmbjbXzCm1bEiJJ9ITVilD25+p2s=";
    };

    fortree = {
      address = "10.254.1.12";
      publicKey = "29RtxCYyoSHJPia4cjsUNOokG0XCzsS7pnB71al4AiE=";
    };

    slateport = {
      address = "10.254.1.13";
      publicKey = "5/LAjKIo6HJH1vjNcRjCJQKl+U85Y3TBsOgQss/6nzk=";
    };

    pacifidlog = {
      address = "10.254.1.14";
      publicKey = "PuVsAOenhXDkkuN+oxssnSP0y3Flov8YKJk4vaDBkhY=";
    };

    mossdeep = {
      address = "10.254.1.15";
      publicKey = "knRFNltRaiDPVEjqHSQ2xNG7rmw+AQ+NonjgDVhzd3Y=";
    };

    sunnyshore = {
      address = "10.254.1.1";
      publicKey = "vinYIK2laJ19yVMlw6iB5lb9+wY8ZBrM+Y4nrBmMxxQ=";
    };

    mauville = {
      address = "10.254.1.2";
      publicKey = "DLphP2R9EJ2TbIgaabt5ExQ461TdYX2EjlMsphxkVj8=";
    };

    rustboro = {
      address = "10.254.1.3";
      publicKey = "ZhpSQzxRmKrp3Tsny9rGP1PCtcP/zghdRoQJBPWPGGQ=";
    };

    verdanturf = {
      address = "10.254.1.5";
      publicKey = "Grk570okUSWaxah004BUIEbul5IyjDsaoRgYV0fu0ho=";
    };

    petalburg = {
      address = "10.254.1.8";
      publicKey = "sodFLJVrTVsifP5ltziHkQrWDwEj+3Cvj6csZbWtgEE=";
    };

    lavaridge = {
      address = "10.254.1.10";
      publicKey = "++8uCYxO+H6bu075TlaTxK2qnu7jvt91DwX4vymLUHs=";
    };

    lilycove = {
      address = "10.254.1.9";
      publicKey = "0FG8r6ua2z+o3etlbtmqql8dOu9T48Bx/PzBmSgv+kA=";
    };
  };
}
