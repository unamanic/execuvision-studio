# Third-party notices

Original ExecuVision Studio code and synthetic demo artwork are covered by the [MIT License](LICENSE), copyright © 2026 William Witt. Historical ExecuVision artwork, application disks, manuals, and screenshots are not included and are not licensed by this repository.

## ExecuVision raster-format reference

Pieter van Mill's [vcn-execuvision-slide-format-converter](https://github.com/pcmill/vcn-execuvision-slide-format-converter), reviewed at commit `f423ed4a812463e79f3ae464895969159b8d4b84`, corroborated the raster layout independently inferred in this project. Its indexed-PNG approach also informed earlier research tooling. The full [MIT notice](public/pcmill-MIT.txt), copyright © 2026 Pieter van Mill, is retained.

## Offline 7z decoder

The browser worker embeds a local **7-Zip 26.06** build made with **Emscripten 4.0.10** and an adapted 7z-wasm compatibility patch. This is a modified build. Copyright Igor Pavlov and wrapper author Alexandru Ciuca. The generated files and provenance hashes are in `vendor/7z/`.

License notices distributed with the site:

- [7-Zip license](public/7z-License.txt)
- [LGPL 2.1](public/LGPL-2.1.txt)
- [unRAR restriction](public/unRarLicense.txt)

The current 7-Zip source archive and both original/adapted compatibility patches are included in `public/third_party/`. See the [source and replacement guide](public/third_party/README.md). `npm run build` regenerates the worker from the replaceable vendor files; no signing key, hosted service, or remote download is needed.
