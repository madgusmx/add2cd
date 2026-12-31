# add2cd

Add files to a CD, DVD or BD in multisession mode, from the command line, without
thinking about `-msinfo`, `-M` or `-C`: add2cd finds out whether the disc is blank or
already has sessions, checks that the data fits, picks the speed, and writes.

Written in Perl from 2003 on (SuSE, cdrecord 1.11), when there was nothing like it for a
console, and kept working since (cdrecord 2.01, then wodim with mkisofs or xorrisofs). The
history of this repository is the real one: each commit is one version of the script, with
the date of its file.

*En español más abajo.*

## What is here

| File | What it does |
|------|--------------|
| `add2cd.pl` | The frontend: `add2cd [options] files dirs` adds them as a new session; `--erase=on` blanks a CD-RW; `--burniso=FILE` writes an ISO image |
| `add2dvd.pl` | The 2004 branch for DVD, with `dvdrecord` (writes a temporary image first) |
| `tools/addtocd` | The first one (2003), in bash: `mkisofs \| cdrecord` in multisession |
| `tools/livebackup` | A copy of a project's folder on the disc every few minutes, as a new folder: an undo for a whole day of work |
| `tools/hardup` | Identical files become hard links |

### add2cd

```
add2cd /home/me/bin                        # a folder's contents onto the disc
add2cd bin/=/home/me/bin notes.html        # under a folder (bin), and one file
add2cd /home/me/bin --cdxtras=-dummy       # simulate the writing
add2cd --V=BACKUP2026 /home/me/docs        # volume name
add2cd --erase=on                          # blank a CD-RW (TOC only)
add2cd --burniso=image.iso                 # write an ISO image
```

Options: `--speed=N`, `--dev=/dev/sr0`, `--fs=30m` (buffer), `--f=on` (follow symlinks),
`--ignoresize=on`, `--cdxtras=...` / `--mkxtras=...` (more options for wodim / mkisofs),
`--debug=on` (shows the command line). The defaults are at the top of the script.

Needs `wodim` and `mkisofs` (or `genisoimage`); the version of 2018 uses `xorrisofs`.

### livebackup

```
livebackup ~/src/myapp /dev/sr0 myapp          # every 6 minutes, if something changed
livebackup ~/src/myapp /dev/sr0 myapp 120      # every 2 minutes
livebackup --growisofs ~/src/myapp /dev/sr0 myapp
```

Made for programming all day: when a commit was not done, or a change has to be undone
and nothing works any more, any earlier state is on the disc, in
`myapp/20190612010337`, `myapp/20190612010937`, ... and every system that reads ISO 9660
reads it. A round is only written when something in the folder changed.

What a round costs, measured with a project of 3 MB:

| How | Each new folder |
|-----|-----------------|
| xorriso (the default): a clone of the folder before, updated with what changed | **about 64 KB**: the files that did not change point to the same data |
| `--growisofs` (the way it was written in 2019) | **about 3.3 MB**: one whole copy of the project |

With growisofs, the earlier folders are not written again (mkisofs takes them from the
session before), but each new folder is: ISO 9660 cannot point a new session's files at
an earlier session's data, and hard links (rsync `--link-dest`, or `hardup`) only help
inside one session. A DVD±RW or a BD-RE has plenty of room for that: 4.7 GB is more than
1400 rounds of a 3 MB project.

It never starts a disc over by itself: a disc that is not blank and holds no ISO 9660
(UDF, for example) is refused, and when the disc is full it stops and says so. The
version of 2019 started the disc over (`growisofs -Z`) whenever adding a session failed,
for whatever reason, and kept its folders in `/tmp`, which is emptied when the computer
starts; both are fixed.

Needs `xorriso`, or `growisofs` and `rsync` for `--growisofs`. With xorriso the device can
also be an image file.

### hardup

```
hardup -n folder...     # say what would be linked
hardup folder...        # link
```

Files with the same contents (same size, same MD5, and the same bytes) become hard links
of one of them. The 2018 version deleted the file before making the link, and lost it if
the link could not be made (two file systems), and broke on names with quotes or `$`; now
the link is made under a temporary name and then renamed over the file, and files on
another file system are left alone.

## License

GPL-2.0 (see `LICENSE`). Author: Gustavo Guillermo Pérez. Extras (from 2004 on): Ernesto Varela.

---

# add2cd (español)

Agrega archivos a un CD, DVD o BD en modo multisesión desde la consola, sin pensar en
`-msinfo`, `-M` ni `-C`: add2cd averigua si el disco está en blanco o ya tiene sesiones,
revisa que los datos quepan, elige la velocidad y graba.

Escrito en Perl desde 2003 (SuSE, cdrecord 1.11), cuando no había nada así para la
consola, y mantenido desde entonces (cdrecord 2.01, después wodim con mkisofs o
xorrisofs). La historia del repositorio es la real: cada commit es una versión del script,
con la fecha de su archivo.

## Qué hay

| Archivo | Qué hace |
|---------|----------|
| `add2cd.pl` | La interfaz: `add2cd [opciones] archivos carpetas` los agrega en una sesión nueva; `--erase=on` borra un CD-RW; `--burniso=ARCHIVO` graba una imagen ISO |
| `add2dvd.pl` | La rama de 2004 para DVD, con `dvdrecord` (primero arma una imagen temporal) |
| `tools/addtocd` | El primero (2003), en bash: `mkisofs \| cdrecord` en multisesión |
| `tools/livebackup` | Una copia de la carpeta del proyecto al disco cada pocos minutos, como carpeta nueva: un "deshacer" de todo un día de trabajo |
| `tools/hardup` | Los archivos idénticos se vuelven enlaces duros |

### livebackup

```
livebackup ~/src/miapp /dev/sr0 miapp          # cada 6 minutos, si algo cambió
livebackup ~/src/miapp /dev/sr0 miapp 120      # cada 2 minutos
livebackup --growisofs ~/src/miapp /dev/sr0 miapp
```

Hecho para programar todo el día: si no se hizo commit, o hay que volver atrás y ya nada
funciona, cualquier estado anterior está en el disco, en `miapp/20190612010337`,
`miapp/20190612010937`, ..., y lo lee cualquier sistema que lea ISO 9660. Sólo se graba
una ronda cuando algo cambió en la carpeta.

Lo que cuesta cada ronda, medido con un proyecto de 3 MB:

| Cómo | Cada carpeta nueva |
|------|--------------------|
| xorriso (por defecto): un clon de la carpeta anterior, puesto al día con lo que cambió | **unos 64 KB**: los archivos que no cambiaron apuntan a los mismos datos |
| `--growisofs` (como se escribió en 2019) | **unos 3.3 MB**: una copia completa del proyecto |

Con growisofs las carpetas anteriores no se vuelven a grabar (mkisofs las toma de la
sesión anterior), pero cada carpeta nueva sí: ISO 9660 no puede apuntar los archivos de
una sesión nueva a datos de una anterior, y los enlaces duros (rsync `--link-dest`, o
`hardup`) sólo ayudan dentro de una misma sesión. En un DVD±RW o un BD-RE sobra espacio:
4.7 GB son más de 1400 rondas de un proyecto de 3 MB.

Nunca empieza un disco de nuevo por su cuenta: rechaza un disco que no esté en blanco y no
tenga ISO 9660 (UDF, por ejemplo), y cuando el disco se llena se detiene y lo avisa. La
versión de 2019 empezaba el disco de nuevo (`growisofs -Z`) cada vez que fallaba agregar
una sesión, por la razón que fuera, y guardaba sus carpetas en `/tmp`, que se vacía al
arrancar; las dos cosas están corregidas.

Necesita `xorriso`, o `growisofs` y `rsync` para `--growisofs`. Con xorriso el dispositivo
también puede ser un archivo de imagen.

### hardup

```
hardup -n carpeta...    # dice qué enlazaría
hardup carpeta...       # enlaza
```

Los archivos con el mismo contenido (mismo tamaño, mismo MD5 y los mismos bytes) se vuelven
enlaces duros de uno de ellos. La versión de 2018 borraba el archivo antes de hacer el
enlace, y lo perdía si el enlace no se podía hacer (dos sistemas de archivos), y fallaba
con nombres con comillas o `$`; ahora el enlace se hace con un nombre temporal y luego
reemplaza al archivo, y los archivos de otro sistema de archivos se dejan como están.

## Licencia

GPL-2.0 (ver `LICENSE`). Autor: Gustavo Guillermo Pérez. Extras (desde 2004): Ernesto Varela.

---

## About Claude's part / Sobre la participación de Claude

Every script up to 2023 (add2cd 1.3 to the wodim version, add2dvd, addtocd, and the first
hardup and livebackup) was written by hand by Gustavo Guillermo Pérez, years before AI
assistants existed; the commits dated 2003 to 2023 are those files as they were, only
converted to UTF-8. On 31 December 2026, Claude (an AI assistant by Anthropic) helped put
them on GitHub: it arranged that history from the dates of the files, fixed hardup and
livebackup (the commits of that day, marked "Co-Authored-By: Claude"), and wrote this
README.

Todos los scripts hasta 2023 (de add2cd 1.3 a la versión con wodim, add2dvd, addtocd, y los
primeros hardup y livebackup) los escribió a mano Gustavo Guillermo Pérez, años antes de que
existieran los asistentes de IA; los commits fechados de 2003 a 2023 son esos archivos tal
como estaban, sólo pasados a UTF-8. El 31 de diciembre de 2026, Claude (un asistente de IA de
Anthropic) ayudó a subirlos a GitHub: armó esa historia con las fechas de los archivos,
corrigió hardup y livebackup (los commits de ese día, marcados "Co-Authored-By: Claude") y
escribió este README.
