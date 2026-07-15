# Instruction for Claude Code

## User Interaction
- **Language**: Japanese

## Folder Structure
```
root
 ├─ output      Generate installer here.
 ├─ payload     Distribution files.
 ├─ scripts     Development utilities.
 └─ src
     ├─ eula    End user license agreement message files.
     ├─ images  Additional image files.
     ├─ iss     Installer source codes.
     └─ lang    Additional language files.

Note: Hidden directries like `.git` are not described.
```

## Technology

- **[Inno Setup](https://jrsoftware.org/isinfo.php)**: A installer framework. Inno Setup v7 is used in this POC. The technical reference is [here](https://jrsoftware.org/ishelp/).

- **[Wine](https://www.winehq.org/)**: A compatibility layer to run a Windows application on Linux. The installation guide is [here](https://gitlab.winehq.org/wine/wine/-/wikis/Wine-Installation-and-Configuration).

- **[Inno Setup on Linux and macOS](https://gist.github.com/amake/3e7194e5e61d0e1850bba144797fd797)**: An article how to run Inno Setup on Docker.



