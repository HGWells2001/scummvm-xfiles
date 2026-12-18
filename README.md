# The X-Files Game (1998) per ScummVM

Motore sperimentale per le edizioni Windows inglese e italiana. I sorgenti C++
sono in `engines/xfiles/`. Il bridge Rust in `bridge/` collega a ScummVM il
runtime Shiloh, fissato in `bridge/Cargo.lock`. La verifica di una partita
completa rimane da completare.

## Compilazione con Shiloh su Windows

Usa Git, Python 3, Rust 1.100.0 con il target `x86_64-pc-windows-gnu` e
MSYS2 MINGW64 con compilatore C++, Make, SDL2, FreeType e pkgconf. Esegui i
comandi dalla radice di questo repository. Usa un checkout ScummVM dedicato.

```sh
git clone https://github.com/scummvm/scummvm.git upstream
git -C upstream checkout 55c2973c1df5e8790b4248ae36a6b1b37842ce12
python tools/install_engine.py upstream
rustup target add --toolchain 1.100.0 x86_64-pc-windows-gnu
cargo +1.100.0 build --locked --manifest-path bridge/Cargo.toml --release --target x86_64-pc-windows-gnu
cd upstream
./configure --disable-all-engines --enable-engine=xfiles
printf '\n#define USE_XFILES_SHILOH\n' >> config.h
printf '\nLIBS += ../bridge/target/x86_64-pc-windows-gnu/release/libxfiles_shiloh.a -luserenv -lws2_32 -lbcrypt -lntdll -lsynchronization\n' >> config.mk
make -j4
```

Per l'audio QDMC, metti un decoder compatibile accanto a `scummvm.exe` con
il nome `xfiles-audio-decoder.exe`, oppure indica il percorso di un FFmpeg
con supporto QDMC tramite la variabile `XF_FFMPEG`. Per compilare il decoder
minimo in MSYS2 MINGW64, esegui `bash tools/build_audio_decoder.sh` dalla
radice del repository e usa l'eseguibile ottenuto in `decoder-package/`.

Una compilazione senza `USE_XFILES_SHILOH` e senza la libreria Rust espone il
visualizzatore C++ di ricerca.

## Dati e test

Unisci il contenuto dei CD in una cartella mantenendo le sottocartelle
`MININST`, `MEDINST`, `XV`, `XN`, `XS`, `XG`, `XT` e i file
`NAV*.NMV`. In ScummVM premi **Aggiungi gioco** e seleziona quella cartella.

```sh
cargo +1.100.0 test --locked --manifest-path bridge/Cargo.toml --lib
```

Imposta `XFILES_TEST_DATA` alla cartella di un'edizione originale per eseguire
anche i test sulle scene.

Licenze e attribuzioni sono in [LICENSE](LICENSE),
[THIRD_PARTY.md](THIRD_PARTY.md) e [bridge/SHILOH-NOTICES.txt](bridge/SHILOH-NOTICES.txt).
