# PES 2010 (iOS) en Android

Parche sobre HyperHLE-Reborn (MPL-2.0), commit 016eae5b338a5a8b5a1ca0c196b906db4324b2df.
No incluye el juego: necesitas tu propio IPA descifrado.

1. Clona https://github.com/KlugKlugTG/HyperHLE-Reborn en ese commit, con submódulos, y aplica `pes2010.patch`.
2. Compila el núcleo con `vps-build.sh` (Linux x86_64) y copia las tres .so a `libs/`.
3. `KS_PASS=tu_contraseña ./build-apk.sh ruta/al/juego.ipa` (firma con `key.jks`; lo crea si no existe)

## Estado

- Compilación del núcleo en VPS Linux x86_64 (`vps-build.sh`): funcionó.
- Compilación en Termux (`build-core.sh`): pendiente, todavía no funciona.

## Créditos y licencia

- [HyperHLE-Reborn](https://github.com/KlugKlugTG/HyperHLE-Reborn), fork de [HyperHLE](https://github.com/HyperHLE/HyperHLE), basado en [touchHLE](https://github.com/touchHLE/touchHLE). Gracias a sus autores.
- El parche modifica código de esos proyectos y se distribuye bajo MPL-2.0 (ver `LICENSE`). Las dependencias conservan sus propias licencias.
- PES 2010 es propiedad de Konami. Este repositorio no incluye ni distribuye el juego.
