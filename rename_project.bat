@echo off
rem rename_project.bat -NewName my_app -PackageId com.company.myapp -AppLabel "My App"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0rename_project.ps1" %*
pause
