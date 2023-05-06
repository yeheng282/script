@echo off
for /r %%a in (*.chm) do (hh.exe -decompile dst %%a)
echo 提取完成...
pause