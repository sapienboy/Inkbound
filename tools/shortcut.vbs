' Packaged as UTF-16. Run after extracting the Windows ZIP.
' This writes one ordinary per-user shortcut. No elevation or startup entries.
Option Explicit
Dim shell, fs, folder, target, icon, desktop, label, link, shortcut, n, silent
Set shell = CreateObject("WScript.Shell")
Set fs = CreateObject("Scripting.FileSystemObject")
folder = fs.GetParentFolderName(WScript.ScriptFullName)
target = fs.BuildPath(folder, "Inkbound.exe")
icon = fs.BuildPath(folder, "Inkbound.ico")
desktop = shell.SpecialFolders("Desktop")
label = "一念斩万妖"
silent = WScript.Arguments.Named.Exists("quiet")
If Not fs.FileExists(target) Or Not fs.FileExists(icon) Then
    If Not silent Then MsgBox "请先完整解压游戏，再从游戏文件夹创建快捷方式。", 48, label
    WScript.Quit 1
End If
link = fs.BuildPath(desktop, label & ".lnk")
n = 1
Do While fs.FileExists(link)
    Set shortcut = shell.CreateShortcut(link)
    If StrComp(shortcut.TargetPath, target, 1) = 0 Then Exit Do
    n = n + 1
    link = fs.BuildPath(desktop, label & " (" & n & ").lnk")
Loop
Set shortcut = shell.CreateShortcut(link)
shortcut.TargetPath = target
shortcut.Arguments = ""
shortcut.WorkingDirectory = folder
shortcut.IconLocation = icon & ",0"
shortcut.WindowStyle = 1
shortcut.Description = "一念斩万妖 · Inkbound"
shortcut.Save
If Not fs.FileExists(link) Then WScript.Quit 2
If Not silent Then MsgBox "桌面快捷方式已创建。请保留游戏文件夹。", 64, label
WScript.Quit 0
