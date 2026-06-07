; .NET Framework 3.5 SP1 Portable Installer for Wine/Proton prefixes
; Includes CLR 2.0 (v2.0.50727, v3.0, v3.5) + old-style GAC
; Compile: wine makensis.exe install.nsi

Unicode true
SetCompressor /SOLID lzma
Name ".NET Framework 3.5 SP1 Portable"
OutFile "install-dotnet35.exe"
RequestExecutionLevel admin
ShowInstDetails show

!include LogicLib.nsh

Var /GLOBAL hasErrors

Section "-PreInstall"
  DetailPrint "Removing blocking registry keys (GE-Proton workaround)..."
  nsExec::ExecToLog '"$WINDIR\system32\reg.exe" delete "HKLM\Software\Wow6432Node\Microsoft\NET Framework Setup\NDP\v2.0.50727" /f'
  nsExec::ExecToLog '"$WINDIR\system32\reg.exe" delete "HKLM\Software\Wow6432Node\Microsoft\NET Framework Setup\NDP\v3.0" /f'
  nsExec::ExecToLog '"$WINDIR\system32\reg.exe" delete "HKLM\Software\Wow6432Node\Microsoft\NET Framework Setup\NDP\v3.5" /f'
  nsExec::ExecToLog '"$WINDIR\system32\reg.exe" delete "HKLM\Software\Microsoft\NET Framework Setup\NDP\v2.0.50727" /f'
  nsExec::ExecToLog '"$WINDIR\system32\reg.exe" delete "HKLM\Software\Microsoft\NET Framework Setup\NDP\v3.0" /f'
  nsExec::ExecToLog '"$WINDIR\system32\reg.exe" delete "HKLM\Software\Microsoft\NET Framework Setup\NDP\v3.5" /f'
SectionEnd

Section "Extract .NET Framework 3.5 SP1"
  SetOutPath "$TEMP\dotnet35-installer"

  DetailPrint "Extracting tools..."
  File "7za.exe"
  File "dotnet35-package.7z"
  File "dotnet35-full.reg"

  DetailPrint "Extracting to: $WINDIR"
  ExecWait '"$TEMP\dotnet35-installer\7za.exe" x "$TEMP\dotnet35-installer\dotnet35-package.7z" -o"$WINDIR" -y' $0

  ${If} $0 != 0
    DetailPrint "ERROR: Extraction failed with code $0"
    MessageBox MB_ICONSTOP "Failed to extract. Error code: $0"
    Abort
  ${EndIf}

  DetailPrint "Extraction complete!"
SectionEnd

Section "Import Registry"
  DetailPrint "Importing registry..."
  ExecWait '"$WINDIR\regedit.exe" /S "$TEMP\dotnet35-installer\dotnet35-full.reg"' $0
  ${If} $0 != 0
    DetailPrint "WARNING: regedit returned code $0"
  ${Else}
    DetailPrint "Registry imported!"
  ${EndIf}
SectionEnd

Section "Verify and Repair"
  StrCpy $hasErrors "0"

  DetailPrint ""
  DetailPrint "Verifying installation..."

  ; Critical framework files
  ${If} ${FileExists} "$WINDIR\Microsoft.NET\Framework\v2.0.50727\mscorlib.dll"
    DetailPrint "  [OK] Framework 2.0 mscorlib.dll"
  ${Else}
    DetailPrint "  [FAIL] Framework 2.0 mscorlib.dll missing"
    StrCpy $hasErrors "1"
  ${EndIf}

  ${If} ${FileExists} "$WINDIR\Microsoft.NET\Framework64\v2.0.50727\mscorlib.dll"
    DetailPrint "  [OK] Framework64 2.0 mscorlib.dll"
  ${Else}
    DetailPrint "  [FAIL] Framework64 2.0 mscorlib.dll missing"
    StrCpy $hasErrors "1"
  ${EndIf}

  ${If} ${FileExists} "$WINDIR\Microsoft.NET\Framework\v2.0.50727\System.dll"
    DetailPrint "  [OK] System.dll (2.0)"
  ${Else}
    DetailPrint "  [FAIL] System.dll missing"
    StrCpy $hasErrors "1"
  ${EndIf}

  ${If} ${FileExists} "$WINDIR\Microsoft.NET\Framework\v2.0.50727\System.Windows.Forms.dll"
    DetailPrint "  [OK] System.Windows.Forms.dll (2.0)"
  ${Else}
    DetailPrint "  [FAIL] System.Windows.Forms.dll missing"
    StrCpy $hasErrors "1"
  ${EndIf}

  ; Check 3.0/3.5 exist
  ${If} ${FileExists} "$WINDIR\Microsoft.NET\Framework\v3.0\PresentationCore.dll"
    DetailPrint "  [OK] WPF PresentationCore.dll (3.0)"
  ${Else}
    DetailPrint "  [FAIL] WPF PresentationCore.dll missing"
    StrCpy $hasErrors "1"
  ${EndIf}

  ${If} ${FileExists} "$WINDIR\Microsoft.NET\Framework\v3.5\System.Core.dll"
    DetailPrint "  [OK] System.Core.dll (3.5)"
  ${Else}
    DetailPrint "  [FAIL] System.Core.dll missing"
    StrCpy $hasErrors "1"
  ${EndIf}

  ; GAC check
  ${If} ${FileExists} "$WINDIR\assembly\GAC_MSIL\System.Windows.Forms"
    DetailPrint "  [OK] GAC System.Windows.Forms (old-style)"
  ${Else}
    DetailPrint "  [FAIL] GAC System.Windows.Forms missing"
    StrCpy $hasErrors "1"
  ${EndIf}

  ; Registry verification
  DetailPrint "Verifying registry..."
  ExecWait '"$WINDIR\regedit.exe" /E "$TEMP\dotnet35-installer\regcheck.reg" "HKLM\Software\Microsoft\NET Framework Setup\NDP\v2.0.50727"' $0
  ${If} $0 == 0
    ${If} ${FileExists} "$TEMP\dotnet35-installer\regcheck.reg"
      DetailPrint "  [OK] NDP v2.0.50727 registry key present"
    ${Else}
      DetailPrint "  [FAIL] NDP v2.0.50727 registry key missing"
      StrCpy $hasErrors "1"
    ${EndIf}
  ${Else}
    DetailPrint "  [WARN] Could not verify registry"
  ${EndIf}

  ; Final result
  DetailPrint ""
  ${If} $hasErrors == "0"
    DetailPrint "========================================"
    DetailPrint " All files verified. Installation OK!"
    DetailPrint "========================================"
    MessageBox MB_OK ".NET Framework 3.5 SP1 installed and verified successfully!"
  ${Else}
    DetailPrint "========================================"
    DetailPrint " Some files could not be installed."
    DetailPrint "========================================"
    MessageBox MB_OK "Some .NET 3.5 files could not be installed. Check details."
  ${EndIf}
SectionEnd
