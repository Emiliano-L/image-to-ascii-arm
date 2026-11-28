# Image to ASCII art, in ARM assembly

Computer Architecture I (CMPS 2240), CSUB. 32-bit ARM assembly (no C library).

Reads a PPM image one byte per `read()` system call, parses the header by hand (including `#` comments),
converts each pixel to brightness and prints it with the palette ` .:o#@`. Built up in four phases:

| File | Phase |
| --- | --- |
| `myphase1.s` – `myphase3.s` | Reading the file, parsing the header, integer conversion |
| `myphase4.s` | The full converter |
| `atoi.s`, `itoa.s` | String ↔ integer helpers |

The I/O framework was provided by the instructor, Gordon Griesel.

## Build and run

On an ARM machine, or with a cross toolchain and QEMU:

```bash
sudo apt install binutils-arm-linux-gnueabi qemu-user
arm-linux-gnueabi-as myphase4.s -o myphase4.o
arm-linux-gnueabi-as atoi.s -o atoi.o
arm-linux-gnueabi-as itoa.s -o itoa.o
arm-linux-gnueabi-ld myphase4.o atoi.o itoa.o -o phase4
qemu-arm ./phase4 samples/csub.ppm
```

## Browser demo (not the original)

The [`browser-demo/`](browser-demo/) folder holds a **demo version** I wrote afterwards so the project can run
on my portfolio site. It's a port of `myphase4.s` to JavaScript that keeps the same structure and produces the same output as the real binary (checked against it under qemu-arm). It also lets you upload your own image, and it is clearly separate from the original code
above. See [`browser-demo/README.md`](browser-demo/README.md).
