:: Header:
:: dev: Herzz09
:: date: 29/11/2026
:: name: remove_schedule.bat

::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::@echo off 
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0update_schedule.ps1" -Remove
exit