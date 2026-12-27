; The installer for Windows, for the user alone: it never asks for an administrator. scripts/windows-setup.sh
; builds it from a finished zip and passes VERSION, CPU, FILES (the unpacked zip), ICON, SIDE (the last
; page's picture), SIZE (KB) and OUT.
; Silent: bfazai-…-setup.exe /S [/D=C:\folder], and uninstall.exe /S, which keeps settings and conversations.
Unicode true
ManifestDPIAware true
ManifestSupportedOS Win10
RequestExecutionLevel user
SetCompressor /SOLID lzma

!include MUI2.nsh
!include LogicLib.nsh
!include Sections.nsh
!include WinVer.nsh
!include x64.nsh
!include WordFunc.nsh

!define RUN "Software\Microsoft\Windows\CurrentVersion\Run"
!define SWITCHES "Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run"
!define UNINSTALL "Software\Microsoft\Windows\CurrentVersion\Uninstall\bfazai"
!define HOST "com.bfazai.browser"

Name "bfazai"
BrandingText "bfazai ${VERSION}"
OutFile "${OUT}"
InstallDir "$LOCALAPPDATA\Programs\bfazai"
InstallDirRegKey HKCU "${UNINSTALL}" "InstallLocation"

VIProductVersion "${VERSION}.0"
VIAddVersionKey "ProductName" "bfazai"
VIAddVersionKey "FileDescription" "bfazai setup"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "ProductVersion" "${VERSION}"
VIAddVersionKey "LegalCopyright" "MIT"

!define MUI_ICON "${ICON}"
!define MUI_UNICON "${ICON}"
!define MUI_WELCOMEFINISHPAGE_BITMAP "${SIDE}"
!define MUI_ABORTWARNING
!define MUI_COMPONENTSPAGE_SMALLDESC
!define MUI_FINISHPAGE_RUN "$INSTDIR\bfazaiw.exe"

!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_COMPONENTS
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"
!insertmacro MUI_LANGUAGE "PortugueseBR"

LangString LOGIN ${LANG_ENGLISH} "Start at login"
LangString LOGIN ${LANG_PORTUGUESEBR} "Iniciar com o Windows"
LangString DATA ${LANG_ENGLISH} "Settings, conversations and plugins"
LangString DATA ${LANG_PORTUGUESEBR} "Configurações, conversas e plugins"
LangString ABOUT_PROGRAM ${LANG_ENGLISH} "The program, its browser extension and the Start menu."
LangString ABOUT_PROGRAM ${LANG_PORTUGUESEBR} "O programa, a extensão do navegador e o menu Iniciar."
LangString ABOUT_LOGIN ${LANG_ENGLISH} "bfazai waits in the notification area. You can change this later in its settings."
LangString ABOUT_LOGIN ${LANG_PORTUGUESEBR} "O bfazai fica na área de notificação. Dá para mudar depois nas configurações."
LangString ABOUT_REMOVED ${LANG_ENGLISH} "The program and everything the installer added."
LangString ABOUT_REMOVED ${LANG_PORTUGUESEBR} "O programa e tudo o que o instalador adicionou."
LangString ABOUT_DATA ${LANG_ENGLISH} "Deletes them for good. Leave it off to keep them for another time."
LangString ABOUT_DATA ${LANG_PORTUGUESEBR} "Apaga de vez. Deixe desmarcado para guardar para outra hora."
LangString RUNNING ${LANG_ENGLISH} "bfazai is running, and has to be closed to go on. What it is doing now stops.$\r$\n$\r$\nClose it?"
LangString RUNNING ${LANG_PORTUGUESEBR} "O bfazai está aberto e precisa ser fechado para continuar. O que ele está fazendo agora para.$\r$\n$\r$\nFechar?"
LangString STUCK ${LANG_ENGLISH} "bfazai's files in $INSTDIR are in use. Close it and try again."
LangString STUCK ${LANG_PORTUGUESEBR} "Os arquivos do bfazai em $INSTDIR estão em uso. Feche o programa e tente de novo."
LangString TOO_OLD ${LANG_ENGLISH} "bfazai needs Windows 10 or later."
LangString TOO_OLD ${LANG_PORTUGUESEBR} "O bfazai precisa do Windows 10 ou mais novo."
LangString OTHER_CPU ${LANG_ENGLISH} "This installer is for another processor (${CPU}). Download the other one."
LangString OTHER_CPU ${LANG_PORTUGUESEBR} "Este instalador é para outro processador (${CPU}). Baixe o outro."

Var AtLogin ; whether this copy already started at login

; ---- for both the installer and the uninstaller ----

!macro SHARED un
; Takes 0 to count or 1 to end the processes of this folder's programs, and answers how many there were.
; Other copies of bfazai are left alone.
Function ${un}Ours
  Exch $0
  Push $1
  Push $2
  Push $3
  Push $4
  Push $5
  Push $6
  Push $7
  StrCpy $7 0
  System::Alloc 16384
  Pop $1
  System::Call 'kernel32::K32EnumProcesses(p r1, i 16384, *i .r2) i .r3'
  ${If} $3 = 0
    StrCpy $2 0
  ${EndIf}
  IntOp $2 $2 / 4
  ${While} $2 > 0
    IntOp $2 $2 - 1
    IntOp $3 $2 * 4
    IntOp $3 $1 + $3
    System::Call '*$3(i .r3)'
    ; To ask for its name, end it and wait for that.
    System::Call 'kernel32::OpenProcess(i 0x101001, i 0, i r3) p .r4'
    ${If} $4 <> 0
      StrCpy $5 ""
      System::Call 'kernel32::QueryFullProcessImageNameW(p r4, i 0, w .r5, *i ${NSIS_MAX_STRLEN}) i .r6'
      ${If} $6 <> 0
        ${If} $5 == "$INSTDIR\bfazai.exe"
        ${OrIf} $5 == "$INSTDIR\bfazaiw.exe"
          IntOp $7 $7 + 1
          ${If} $0 = 1
            System::Call 'kernel32::TerminateProcess(p r4, i 1)'
            System::Call 'kernel32::WaitForSingleObject(p r4, i 3000)'
          ${EndIf}
        ${EndIf}
      ${EndIf}
      System::Call 'kernel32::CloseHandle(p r4)'
    ${EndIf}
  ${EndWhile}
  System::Free $1
  StrCpy $0 $7
  Pop $7
  Pop $6
  Pop $5
  Pop $4
  Pop $3
  Pop $2
  Pop $1
  Exch $0
FunctionEnd

; Closes bfazai and removes its programs, or gives up. A browser starts its end of the extension again at
; once, so this goes on until the files are gone.
Function ${un}Clear
  Push 0
  Call ${un}Ours
  Pop $0
  ${If} $0 > 0
    MessageBox MB_OKCANCEL|MB_ICONQUESTION "$(RUNNING)" /SD IDOK IDOK +2
    Abort
  ${EndIf}
  ${For} $1 1 20
    Push 1
    Call ${un}Ours
    Pop $0
    Delete "$INSTDIR\bfazaiw.exe"
    Delete "$INSTDIR\bfazai.exe"
    ${IfNot} ${FileExists} "$INSTDIR\bfazai.exe"
    ${AndIfNot} ${FileExists} "$INSTDIR\bfazaiw.exe"
      Return
    ${EndIf}
    Sleep 250
  ${Next}
  SetErrorLevel 2
  MessageBox MB_OK|MB_ICONSTOP "$(STUCK)" /SD IDOK
  Abort "$(STUCK)"
FunctionEnd

; Answers 1 when the Run key starts a program of this folder, as autostart/runkey.blood writes it.
Function ${un}StartsAtLogin
  Push $0
  ReadRegStr $0 HKCU "${RUN}" "bfazai"
  ${If} $0 == '"$INSTDIR\bfazaiw.exe" daemon'
  ${OrIf} $0 == '"$INSTDIR\bfazai.exe" daemon'
    StrCpy $0 1
  ${Else}
    StrCpy $0 0
  ${EndIf}
  Exch $0
FunctionEnd
!macroend
!insertmacro SHARED ""
!insertmacro SHARED "un."

; ---- installing ----

Section "bfazai" Program
  SectionIn RO
  Call Clear
  SetOutPath "$INSTDIR\extension"
  Delete "$INSTDIR\extension\*.js"
  File "${FILES}/extension/*.*"
  SetOutPath "$INSTDIR"
  File "${FILES}/bfazai.exe"
  File "${FILES}/bfazaiw.exe"
  File "${FILES}/LICENSE"
  File "${FILES}/README.md"
  WriteUninstaller "$INSTDIR\uninstall.exe"
  CreateShortcut "$SMPROGRAMS\bfazai.lnk" "$INSTDIR\bfazaiw.exe"

  WriteRegStr HKCU "${UNINSTALL}" "DisplayName" "bfazai"
  WriteRegStr HKCU "${UNINSTALL}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${UNINSTALL}" "DisplayIcon" "$INSTDIR\bfazaiw.exe"
  WriteRegStr HKCU "${UNINSTALL}" "Publisher" "bfazai"
  WriteRegStr HKCU "${UNINSTALL}" "URLInfoAbout" "https://github.com/nathabonfim59/bfazai"
  WriteRegStr HKCU "${UNINSTALL}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTALL}" "UninstallString" '"$INSTDIR\uninstall.exe"'
  WriteRegStr HKCU "${UNINSTALL}" "QuietUninstallString" '"$INSTDIR\uninstall.exe" /S'
  WriteRegDWORD HKCU "${UNINSTALL}" "EstimatedSize" ${SIZE}
  WriteRegDWORD HKCU "${UNINSTALL}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINSTALL}" "NoRepair" 1
SectionEnd

Section /o "$(LOGIN)" Login
SectionEnd

; Only a change is passed on: Task Manager may have turned the entry off, and an update leaves that alone.
Section "-login"
  ${If} ${SectionIsSelected} ${Login}
    ${If} $AtLogin = 0
      ExecWait '"$INSTDIR\bfazaiw.exe" autostart on'
    ${EndIf}
  ${ElseIf} $AtLogin = 1
    ExecWait '"$INSTDIR\bfazaiw.exe" autostart off'
  ${EndIf}
SectionEnd

!insertmacro MUI_FUNCTION_DESCRIPTION_BEGIN
  !insertmacro MUI_DESCRIPTION_TEXT ${Program} "$(ABOUT_PROGRAM)"
  !insertmacro MUI_DESCRIPTION_TEXT ${Login} "$(ABOUT_LOGIN)"
!insertmacro MUI_FUNCTION_DESCRIPTION_END

Function .onInit
  ${IfNot} ${AtLeastWin10}
    MessageBox MB_OK|MB_ICONSTOP "$(TOO_OLD)" /SD IDOK
    SetErrorLevel 3
    Quit
  ${EndIf}
!if "${CPU}" == "arm64"
  ${IfNot} ${IsNativeARM64}
!else
  ; Windows on ARM runs these too, though the other installer is the better one there.
  ${IfNot} ${RunningX64}
!endif
    MessageBox MB_OK|MB_ICONSTOP "$(OTHER_CPU)" /SD IDOK
    SetErrorLevel 3
    Quit
  ${EndIf}
  Call StartsAtLogin
  Pop $AtLogin
  ${If} $AtLogin = 1
    !insertmacro SelectSection ${Login}
  ${EndIf}
FunctionEnd

; ---- removing ----

; Browsers are told where bfazai is by a file (browser.blood). Takes that away if it names this folder, and
; not when another copy wrote it. The file is UTF-8, which FileRead would take for the system's code page.
Function un.Browsers
  StrCpy $0 "$LOCALAPPDATA\bfazai\browser\${HOST}.json"
  System::Call 'kernel32::CreateFileW(w r0, i 0x80000000, i 7, p 0, i 3, i 0, p 0) p .r1'
  ${If} $1 = -1
    Return
  ${EndIf}
  System::Alloc 4096
  Pop $2
  System::Call 'kernel32::ReadFile(p r1, p r2, i 4000, *i .r3, p 0)'
  System::Call 'kernel32::CloseHandle(p r1)'
  StrCpy $4 ""
  System::Call 'kernel32::MultiByteToWideChar(i 65001, i 0, p r2, i r3, w .r4, i ${NSIS_MAX_STRLEN}) i .r5'
  System::Free $2
  ${WordReplace} "$INSTDIR\bfazai" "\" "\\" "+" $6
  System::Call 'shlwapi::StrStrIW(w r4, w r6) p .r5'
  ${If} $5 <> 0
    DeleteRegKey HKCU "Software\Google\Chrome\NativeMessagingHosts\${HOST}"
    DeleteRegKey HKCU "Software\Microsoft\Edge\NativeMessagingHosts\${HOST}"
    DeleteRegKey HKCU "Software\Chromium\NativeMessagingHosts\${HOST}"
    Delete "$0"
    RMDir "$LOCALAPPDATA\bfazai\browser"
  ${EndIf}
FunctionEnd

Section "un.bfazai" un.Program
  SectionIn RO
  Call un.Clear
  Call un.StartsAtLogin
  Pop $0
  ${If} $0 = 1
    DeleteRegValue HKCU "${RUN}" "bfazai"
    DeleteRegValue HKCU "${SWITCHES}" "bfazai"
  ${EndIf}
  Call un.Browsers
  Delete "$SMPROGRAMS\bfazai.lnk"
  ; Only what was installed, as /D may have named a folder with other things in it.
  Delete "$INSTDIR\extension\*.js"
  Delete "$INSTDIR\extension\manifest.json"
  RMDir "$INSTDIR\extension"
  Delete "$INSTDIR\LICENSE"
  Delete "$INSTDIR\README.md"
  Delete "$INSTDIR\uninstall.exe"
  RMDir "$INSTDIR"
  DeleteRegKey HKCU "${UNINSTALL}"
SectionEnd

Section /o "un.$(DATA)" un.Data
  RMDir /r "$APPDATA\bfazai"
  RMDir /r "$LOCALAPPDATA\bfazai"
SectionEnd

!insertmacro MUI_UNFUNCTION_DESCRIPTION_BEGIN
  !insertmacro MUI_DESCRIPTION_TEXT ${un.Program} "$(ABOUT_REMOVED)"
  !insertmacro MUI_DESCRIPTION_TEXT ${un.Data} "$(ABOUT_DATA)"
!insertmacro MUI_UNFUNCTION_DESCRIPTION_END
