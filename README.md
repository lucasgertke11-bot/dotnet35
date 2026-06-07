# .NET Framework 3.5 SP1 Portable Installer for Wine/Proton

Instala o .NET Framework 3.5 SP1 completo (CLR 2.0) em qualquer prefixo Wine/Proton.

Inclui: .NET 2.0 SP2, .NET 3.0 SP2, .NET 3.5 SP1.

## Download

**[install-dotnet35.exe](https://github.com/lucasgertke11-bot/dotnet35/releases/download/v1.0.0/install-dotnet35.exe)** (54 MB)

## Uso

```bash
WINEPREFIX=/caminho/do/prefixo wine install-dotnet35.exe
```

Pode ser instalado antes ou depois do .NET 4.8 (são CLRs independentes). Requer Wine 5.0+.

## Requisitos

- Wine 5.0+ (preferencialmente 7.0+)
- mscoree.dll (Wine built-in ou do .NET 4.8)

## Conteúdo

| Componente | Framework | GAC |
|---|---|---|
| .NET 2.0 SP2 | v2.0.50727 (253 files) | GAC_32, GAC_64, GAC_MSIL (153 files) |
| .NET 3.0 SP2 | v3.0 (58 files) | WPF, WCF, WF assemblies |
| .NET 3.5 SP1 | v3.5 (48 files) | LINQ, Add-ons |

**375 framework files + 153 GAC assemblies = 528 arquivos.**

## Build

```bash
cd installer
wine makensis.exe install.nsi
```

## Licença MIT
