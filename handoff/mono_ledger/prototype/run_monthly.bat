@echo off
rem タスク スケジューラから月1回呼ぶ
cd /d %~dp0
if not exist data mkdir data
call .venv\Scripts\activate.bat
python -m mono_ledger fetch >> data\run.log 2>&1
