{
  self,
  inputs,
  lib,
  ...
}:

{
  flake.nixosModules.default =
    { config, ... }:
    let
      cfg = config.oganesson.secrets;
    in
    {
      imports = [
        inputs.agenix.nixosModules.default
        inputs.agenix-rekey.nixosModules.default
      ];

      options.oganesson.secrets = {
        enable = lib.mkEnableOption "secrets management via agenix and agenix-rekey" // {
          default = true;
        };

        hostPubkey = lib.mkOption {
          type = lib.types.str;
          default = "";
          example = "age1zvkyg2lqzraa2lnjvqej32nkuu0ues2s82hzrye869xeexvn73equnujwj";
          description = "the host's age-compatible public key";
        };

        storageName = lib.mkOption {
          type = lib.types.str;
          default = config.networking.hostName;
          defaultText = lib.literalExpression "config.networking.hostName";
          description = ''
            directory name under secrets/rekeyed/ for storing rekeyed secrets. must be stable and
            unique per host.
          '';
        };
      };

      config = lib.mkIf cfg.enable {
        age = {
          identityPaths = [ "/var/lib/agenix/host.key" ];

          rekey = {
            storageMode = "local";
            masterIdentities = [
              {
                identity = "${self}/secrets/master-key.age";
                pubkey = "age1pq1rkgrfs0ue3lpf8yvhgkr55sevu24dlpfha62d0js2cmquu4uyzjgv3l4hgu6vy22xmxsmg2atl9hlxutdzu050y5k7j995fgdz9nk54c8lj7hpazyw6cptpwkvwt244f8sqygxnzsyq0nuxydud3vnp33v0xhrnnkfsknaw08egtk5d8hqw2zt46wdzjmlz6cvf87kqggk6cvaqr7phjwjktsteewydkeq07e30hnsnuvdnv9ggjn5389zh6x3g7v7mj6gm4p7npzpsczhakwxsfadsjn0pk0der8tg55yk6dzne2y5f6kt892vu7dj3qhtxjpn9hvlffyfr4cg9vchqjv0tjgdwtfatd5gvq8r6kj5uvee2f8v9mfmh5w3qznj9yevptmvcx3jvzdf5kywdghjf6h5mz037jngl65m9pgmv45u6mnkhg0fk9zcssq5nzx69sdemke3gqa922r0dngyjeupfs3nrzrs4vltrkj72dvlur7a45n58uhjcy4dhzs2xuc5undnx6vcm8h75dghfygec5j8luu289h9zjwk20x50ttlmsuax2pxp22umz7qyetnugefhl2s3wagm4mzk0jdtnfz6zpkxl3dc65ed8j36qx2h3lwq2p789rx5k9m8p8de7vn8vtgwqvdjg2dq6y6j9y9v6waxrtswdsa0f3wta4vqs8nhr6jnz508j3p6nvhtkpvfump3jpr5rpxgeqy57gydzz7zamfy0lqfx6m4xf8fywsj7sellqj2sw79xpdr2lvnwe7a6wg2kay5sz0vfsmd2780s0y5g4cezyrhgx9x3lmvrjrwz32kxeujxhprg9r6dz980fgml9v28gap3xvp5ttveqparq94c3akxw2dmmgkzcsky9c83gm4g93ep23wke3x3r2t903hgumqx5vrwfeuw4djqrrjvms6fpnfv3f6qgq62agm97ck0c9dv3l4029gj4ee63zun39z2qw5rv6jupg55e9ka0uzmva58vqtms2v9vcdk96lewvprvggefc42r8krdfh9vf24ljzzulc4wdh9r0tpydykg36xruxvcz2vtcwn9jx8qfah2mz80qedcuk3eejgcada2uneep84gg4x3lqjqg25lg8zaryjw3qezzyxnfv0gj2p0uuq7fnucrapqprh5xvpzn4wre4gy3qyxy6tq62wwtzt8cagcqemxp8j9p3zz9pyrzfncz6994f9qt2mtx29agnjdqj9egvk7sejsct4y7ypxjf0gj62w64zy4y4vrtsey38evr58ev3ltkypz6g6rf5sxfyujfckkxw92sz7vps47eap36lpt26539px3tnd7ygl8f04pzdz94dznu5d70tqy8rtzqdytw5szhwp6r47kg0sp8x5vqz742f644m6nykwprfwkw8pdrr4rf5u58sfpkw47gg2axayr83e9r9y78rwxg4crlnp4tjjffghy0xk4kysq55kcv3nxygsry87j2grzerd5crak8qlu7q6w0s3q0uaarae06gdr3zzyneyzwpstscydy2mgmfzzz2ntc2serkz4nhunfgnmj56lpcytgusgqpk27hq43qj3fxu2hd8fuuqfelqjvtatcwwhszf2wk9l7q6yzs6n2jpkqsy5vya6ah393hsc25j7g8pqe8pc8krzds2j55mygvf9gd2cv9w234s9r2xuy5ak4z2y9vezevutxt0jahdq43qn5vwxp22zkfhd8q4hm2rh4nw5ctyf5rvv69jkvh922wr8cmzapga356e6hnduvf0s4j37a8qyhw59dkwep770vejj3w0hwcsvnv5c3ny2la2panm50t5n3zc9t2td6mvvj3varc3wcpgaalnkp6yrcufwgd6765sgqwz7pzhkfvuwjaqcqrczq68qav8hh3pqv6fnz8v7x89v7";
              }
            ];
          }
          // (lib.optionalAttrs (cfg.hostPubkey != "") {
            hostPubkey = cfg.hostPubkey;
            localStorageDir = "${self}/secrets/rekeyed/${cfg.storageName}";
          });
        };

        assertions = [
          {
            assertion = cfg.hostPubkey != "" -> cfg.storageName != "";
            message = "oganesson.secrets.storageName must be non-empty when hostPubkey is set.";
          }
        ];
      };

      # age.secrets.neon-root-password = {
      #   rekeyFile = self + "/secrets/neon-root-password.age";
      #   generator.script = "alnum";
      # };
    };

  perSystem = { pkgs, ... }: { agenix-rekey.agePackage = pkgs.age; };
}
