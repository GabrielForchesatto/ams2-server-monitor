@echo off
rem Inicia o monitor em segundo plano (sem janela). Ele espera o servidor abrir e para sozinho quando o servidor fecha.
start "" powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0monitor.ps1"
