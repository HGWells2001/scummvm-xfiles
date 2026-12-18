# The X-Files Game (1998) per ScummVM

Motore sperimentale per le edizioni Windows inglese e italiana. La cartella
`engines/xfiles/` contiene i sorgenti C++ e il bridge Rust di Shiloh.
La verifica di una partita completa rimane da completare.

## Compilazione Windows con MinGW64

Installa Rustup e usa un ambiente MSYS2 MINGW64 con le dipendenze di ScummVM.
Se usi ScummVM AutoBuild, aggiungi lo ZIP sorgente di questo repository
come motore esterno. Il Makefile del motore compila Shiloh con il toolchain
fissato in `engines/xfiles/bridge/rust-toolchain.toml` e lo collega alla
build statica di ScummVM.

Per installare il motore nel checkout ScummVM di riferimento, esegui questi
comandi dalla radice di questo repository.

```sh
git clone https://github.com/scummvm/scummvm.git upstream
git -C upstream checkout 55c2973c1df5e8790b4248ae36a6b1b37842ce12
python tools/install_engine.py upstream
cd upstream
./configure --disable-all-engines --enable-engine=xfiles
make -j4
```

Per l'audio QDMC installa FFmpeg nel PATH, indica il suo percorso con
`XF_FFMPEG` oppure metti `xfiles-audio-decoder.exe` accanto a `scummvm.exe`.
La ricetta `bash tools/build_audio_decoder.sh`, eseguita dalla radice del
repository in MSYS2 MINGW64, genera il decoder minimo in `decoder-package/`.

Su Windows MinGW64 la build statica abilita il runtime di gioco di default.
Per compilare esplicitamente il visualizzatore di ricerca usa
`make XFILES_RESEARCH_ONLY=1` in un nuovo checkout o directory di build.
Le altre configurazioni possono integrare il bridge tramite
`USE_XFILES_SHILOH` e la libreria statica Rust, oppure compilare il
visualizzatore C++.

## Dati e test

Unisci il contenuto dei CD in una cartella mantenendo le sottocartelle
`MININST`, `MEDINST`, `XV`, `XN`, `XS`, `XG`, `XT` e i file
`NAV*.NMV`. In ScummVM seleziona la cartella tramite **Aggiungi gioco**.

```sh
cargo +1.100.0 test --locked --manifest-path engines/xfiles/bridge/Cargo.toml --lib
```

Imposta `XFILES_TEST_DATA` alla cartella di un'edizione originale per eseguire
anche i test sulle scene.

Licenze e attribuzioni sono in [LICENSE](LICENSE), [THIRD_PARTY.md](THIRD_PARTY.md)
e [SHILOH-NOTICES.txt](engines/xfiles/bridge/SHILOH-NOTICES.txt).
